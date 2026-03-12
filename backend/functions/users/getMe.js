'use strict';

const { GetCommand } = require('@aws-sdk/lib-dynamodb');
const { dynamo, ok, notFound, serverError } = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;

/**
 * GET /users/me
 * Returns the authenticated user's profile.
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;

    const result = await dynamo.send(
      new GetCommand({ TableName: USERS_TABLE, Key: { id: userId } })
    );

    if (!result.Item) return notFound('사용자를 찾을 수 없습니다');

    const { passwordHash, ...safeUser } = result.Item;
    return ok({ user: safeUser });
  } catch (err) {
    console.error('[getMe] error:', err);
    return serverError();
  }
};
