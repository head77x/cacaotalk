'use strict';

const { UpdateCommand } = require('@aws-sdk/lib-dynamodb');
const { dynamo, ok, serverError } = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;

/**
 * POST /auth/logout
 * Sets user isOnline = false and records lastSeen.
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const now = new Date().toISOString();

    await dynamo.send(
      new UpdateCommand({
        TableName: USERS_TABLE,
        Key: { id: userId },
        UpdateExpression: 'SET isOnline = :offline, lastSeen = :now, updatedAt = :now',
        ExpressionAttributeValues: {
          ':offline': false,
          ':now': now,
        },
      })
    );

    return ok({ message: '로그아웃 되었습니다' });
  } catch (err) {
    console.error('[logout] error:', err);
    return serverError();
  }
};
