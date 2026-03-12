'use strict';

const { QueryCommand, UpdateCommand } = require('@aws-sdk/lib-dynamodb');
const bcrypt = require('bcryptjs');
const {
  dynamo,
  ok,
  badRequest,
  unauthorized,
  serverError,
  signToken,
  signRefreshToken,
  isValidPhone,
} = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;

/**
 * POST /auth/login
 *
 * Body: { phone, password }
 * Returns: { token, refreshToken, user }
 */
module.exports.handler = async (event) => {
  try {
    const body = JSON.parse(event.body || '{}');
    const { phone, password } = body;

    if (!phone || !password) {
      return badRequest('전화번호와 비밀번호를 입력해주세요');
    }

    // Find user by phone
    const result = await dynamo.send(
      new QueryCommand({
        TableName: USERS_TABLE,
        IndexName: 'phone-index',
        KeyConditionExpression: 'phone = :phone',
        ExpressionAttributeValues: { ':phone': phone.trim() },
        Limit: 1,
      })
    );

    if (!result.Count || result.Items.length === 0) {
      return unauthorized('전화번호 또는 비밀번호가 올바르지 않습니다');
    }

    const user = result.Items[0];

    // Verify password
    const passwordMatch = await bcrypt.compare(password, user.passwordHash);
    if (!passwordMatch) {
      return unauthorized('전화번호 또는 비밀번호가 올바르지 않습니다');
    }

    // Update online status and last seen
    const now = new Date().toISOString();
    await dynamo.send(
      new UpdateCommand({
        TableName: USERS_TABLE,
        Key: { id: user.id },
        UpdateExpression: 'SET isOnline = :online, lastSeen = :now, updatedAt = :now',
        ExpressionAttributeValues: {
          ':online': true,
          ':now': now,
        },
      })
    );

    // Generate tokens
    const tokenPayload = { userId: user.id, username: user.username };
    const token = signToken(tokenPayload);
    const refreshToken = signRefreshToken({ userId: user.id });

    // Return user without sensitive fields
    const { passwordHash, ...safeUser } = user;
    safeUser.isOnline = true;
    safeUser.lastSeen = now;

    return ok({ token, refreshToken, user: safeUser });
  } catch (err) {
    console.error('[login] error:', err);
    return serverError();
  }
};
