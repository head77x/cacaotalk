'use strict';

const { GetCommand, DeleteCommand } = require('@aws-sdk/lib-dynamodb');
const { dynamo, ok, notFound, forbidden, serverError } = require('/opt/nodejs/utils');

const CHAT_ROOMS_TABLE = process.env.CHAT_ROOMS_TABLE;

/**
 * DELETE /rooms/{roomId}
 * Removes the user from the room (soft delete per user).
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const { roomId } = event.pathParameters;

    const result = await dynamo.send(
      new GetCommand({ TableName: CHAT_ROOMS_TABLE, Key: { id: roomId } })
    );
    if (!result.Item) return notFound('채팅방을 찾을 수 없습니다');
    if (!result.Item.participantIds?.includes(userId)) {
      return forbidden('채팅방에 접근할 수 없습니다');
    }

    // For the requesting user, delete their personal room entry
    await dynamo.send(
      new DeleteCommand({
        TableName: CHAT_ROOMS_TABLE,
        Key: { id: `${roomId}#${userId}` },
      })
    );

    return ok({ message: '채팅방에서 나갔습니다' });
  } catch (err) {
    console.error('[deleteRoom] error:', err);
    return serverError();
  }
};
