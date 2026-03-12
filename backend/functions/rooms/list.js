'use strict';

const { QueryCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  serverError,
  parsePagination,
  encodeNextToken,
} = require('/opt/nodejs/utils');

const CHAT_ROOMS_TABLE = process.env.CHAT_ROOMS_TABLE;

/**
 * GET /rooms
 * Returns all chat rooms for the authenticated user.
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const { limit, nextToken } = parsePagination(event.queryStringParameters);

    const result = await dynamo.send(
      new QueryCommand({
        TableName: CHAT_ROOMS_TABLE,
        IndexName: 'userId-index',
        KeyConditionExpression: 'userId = :userId',
        ExpressionAttributeValues: { ':userId': userId },
        ScanIndexForward: false, // newest first
        Limit: limit,
        ExclusiveStartKey: nextToken,
      })
    );

    const rooms = (result.Items || []).filter((r) => !r.id.includes('#'));

    return ok({
      rooms,
      nextToken: encodeNextToken(result.LastEvaluatedKey),
      total: result.Count,
    });
  } catch (err) {
    console.error('[listRooms] error:', err);
    return serverError();
  }
};
