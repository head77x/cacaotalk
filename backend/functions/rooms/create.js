'use strict';

const { PutCommand, GetCommand } = require('@aws-sdk/lib-dynamodb');
const { v4: uuidv4 } = require('uuid');
const {
  dynamo,
  created,
  badRequest,
  serverError,
} = require('/opt/nodejs/utils');

const CHAT_ROOMS_TABLE = process.env.CHAT_ROOMS_TABLE;
const USERS_TABLE = process.env.USERS_TABLE;

/**
 * POST /rooms
 * Body: { type: 'direct'|'group'|'openChat', participantIds: string[], name?: string }
 */
module.exports.handler = async (event) => {
  try {
    const creatorId = event.requestContext.authorizer.userId;
    const body = JSON.parse(event.body || '{}');
    const { type = 'direct', participantIds = [], name } = body;

    if (!['direct', 'group', 'openChat'].includes(type)) {
      return badRequest('유효하지 않은 채팅방 타입입니다');
    }
    if (!Array.isArray(participantIds) || participantIds.length === 0) {
      return badRequest('참여자를 1명 이상 선택해주세요');
    }

    // Include creator in participants
    const allParticipantIds = [...new Set([creatorId, ...participantIds])];

    if (type === 'direct' && allParticipantIds.length !== 2) {
      return badRequest('1:1 채팅은 참여자가 2명이어야 합니다');
    }

    // Fetch participant profiles
    const participantPromises = allParticipantIds.map((id) =>
      dynamo.send(new GetCommand({ TableName: USERS_TABLE, Key: { id } }))
    );
    const participantResults = await Promise.all(participantPromises);
    const participants = participantResults
      .filter((r) => r.Item)
      .map(({ Item: { passwordHash, phone, ...u } }) => u);

    if (participants.length !== allParticipantIds.length) {
      return badRequest('일부 사용자를 찾을 수 없습니다');
    }

    const now = new Date().toISOString();
    const roomId = uuidv4();
    const encryptionKeyId = uuidv4(); // Key ID for room encryption key lookup

    const room = {
      id: roomId,
      name: name?.trim() || '',
      type,
      participantIds: allParticipantIds,
      participants,
      creatorId,
      encryptionKeyId,
      createdAt: now,
      updatedAt: now,
      lastMessage: null,
      // Create per-user index entry for listing rooms
      userId: creatorId, // GSI partition key
    };

    await dynamo.send(
      new PutCommand({ TableName: CHAT_ROOMS_TABLE, Item: room })
    );

    // For each non-creator participant, create their own room record
    for (const pid of participantIds) {
      const memberRoom = { ...room, userId: pid };
      await dynamo.send(
        new PutCommand({
          TableName: CHAT_ROOMS_TABLE,
          Item: { ...memberRoom, id: `${roomId}#${pid}`, roomId },
        })
      );
    }

    return created({ room });
  } catch (err) {
    console.error('[createRoom] error:', err);
    return serverError();
  }
};
