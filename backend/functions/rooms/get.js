'use strict';

const { GetCommand } = require('@aws-sdk/lib-dynamodb');
const { dynamo, ok, notFound, forbidden, serverError } = require('/opt/nodejs/utils');

const CHAT_ROOMS_TABLE = process.env.CHAT_ROOMS_TABLE;

/**
 * GET /rooms/{roomId}
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const { roomId } = event.pathParameters;

    const result = await dynamo.send(
      new GetCommand({ TableName: CHAT_ROOMS_TABLE, Key: { id: roomId } })
    );

    if (!result.Item) return notFound('채팅방을 찾을 수 없습니다');

    const room = result.Item;
    if (!room.participantIds?.includes(userId)) {
      return forbidden('채팅방에 접근할 수 없습니다');
    }

    return ok({ room });
  } catch (err) {
    console.error('[getRoom] error:', err);
    return serverError();
  }
};
