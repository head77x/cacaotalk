'use strict';

const { GetCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  unauthorized,
  serverError,
  verifyToken,
  signToken,
  signRefreshToken,
} = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;

/**
 * POST /auth/refresh
 * Body: { refreshToken }
 * Returns: { token, refreshToken }
 */
module.exports.handler = async (event) => {
  try {
    const { refreshToken } = JSON.parse(event.body || '{}');
    if (!refreshToken) return unauthorized('리프레시 토큰이 필요합니다');

    const decoded = verifyToken(refreshToken);
    if (!decoded?.userId) return unauthorized('유효하지 않은 리프레시 토큰입니다');

    const result = await dynamo.send(
      new GetCommand({
        TableName: USERS_TABLE,
        Key: { id: decoded.userId },
      })
    );
    if (!result.Item) return unauthorized('사용자를 찾을 수 없습니다');

    const user = result.Item;
    const token = signToken({ userId: user.id, username: user.username });
    const newRefreshToken = signRefreshToken({ userId: user.id });

    return ok({ token, refreshToken: newRefreshToken });
  } catch (err) {
    console.error('[refresh] error:', err);
    return serverError();
  }
};
