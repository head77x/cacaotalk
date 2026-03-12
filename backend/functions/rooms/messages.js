'use strict';

const { QueryCommand, GetCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  forbidden,
  notFound,
  serverError,
  parsePagination,
  encodeNextToken,
} = require('/opt/nodejs/utils');

const CHAT_ROOMS_TABLE = process.env.CHAT_ROOMS_TABLE;
const MESSAGES_TABLE = process.env.MESSAGES_TABLE;

/**
 * GET /rooms/{roomId}/messages
 * Returns paginated message history for a room.
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const { roomId } = event.pathParameters;
    const { limit, nextToken } = parsePagination(event.queryStringParameters);
    const before = event.queryStringParameters?.before; // ISO timestamp cursor

    // Verify room membership
    const roomResult = await dynamo.send(
      new GetCommand({ TableName: CHAT_ROOMS_TABLE, Key: { id: roomId } })
    );
    if (!roomResult.Item) return notFound('채팅방을 찾을 수 없습니다');
    if (!roomResult.Item.participantIds?.includes(userId)) {
      return forbidden('채팅방에 접근할 수 없습니다');
    }

    const queryParams = {
      TableName: MESSAGES_TABLE,
      IndexName: 'roomId-createdAt-index',
      KeyConditionExpression: before
        ? 'roomId = :roomId AND createdAt < :before'
        : 'roomId = :roomId',
      ExpressionAttributeValues: {
        ':roomId': roomId,
        ...(before ? { ':before': before } : {}),
      },
      ScanIndexForward: false, // newest first
      Limit: limit,
      ExclusiveStartKey: nextToken,
    };

    const result = await dynamo.send(new QueryCommand(queryParams));

    return ok({
      messages: (result.Items || []).reverse(), // oldest first for display
      nextToken: encodeNextToken(result.LastEvaluatedKey),
    });
  } catch (err) {
    console.error('[getMessages] error:', err);
    return serverError();
  }
};
