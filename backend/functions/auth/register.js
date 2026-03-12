'use strict';

const { PutCommand, QueryCommand } = require('@aws-sdk/lib-dynamodb');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const {
  dynamo,
  ok,
  created,
  badRequest,
  serverError,
  signToken,
  signRefreshToken,
  isValidPhone,
  isValidPassword,
  isValidDisplayName,
} = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;
const SALT_ROUNDS = parseInt(process.env.SALT_ROUNDS || '12', 10);

/**
 * POST /auth/register
 *
 * Body: { phone, password, displayName }
 * Returns: { token, refreshToken, user }
 */
module.exports.handler = async (event) => {
  try {
    const body = JSON.parse(event.body || '{}');
    const { phone, password, displayName } = body;

    // Validate input
    if (!phone || !isValidPhone(phone)) {
      return badRequest('유효한 전화번호를 입력해주세요');
    }
    if (!password || !isValidPassword(password)) {
      return badRequest('비밀번호는 8자 이상이어야 합니다');
    }
    if (!displayName || !isValidDisplayName(displayName)) {
      return badRequest('표시 이름은 1~50자여야 합니다');
    }

    // Check phone uniqueness
    const existingResult = await dynamo.send(
      new QueryCommand({
        TableName: USERS_TABLE,
        IndexName: 'phone-index',
        KeyConditionExpression: 'phone = :phone',
        ExpressionAttributeValues: { ':phone': phone.trim() },
        Limit: 1,
      })
    );
    if (existingResult.Count > 0) {
      return badRequest('이미 등록된 전화번호입니다');
    }

    // Hash password
    const passwordHash = await bcrypt.hash(password, SALT_ROUNDS);

    const now = new Date().toISOString();
    const userId = uuidv4();
    const username = `user_${userId.slice(0, 8)}`;

    const user = {
      id: userId,
      username,
      displayName: displayName.trim(),
      phone: phone.trim(),
      passwordHash,
      profileImageUrl: null,
      statusMessage: '',
      backgroundImageUrl: null,
      isOnline: false,
      createdAt: now,
      updatedAt: now,
    };

    await dynamo.send(
      new PutCommand({
        TableName: USERS_TABLE,
        Item: user,
        ConditionExpression: 'attribute_not_exists(id)',
      })
    );

    // Generate tokens
    const tokenPayload = { userId: user.id, username: user.username };
    const token = signToken(tokenPayload);
    const refreshToken = signRefreshToken({ userId: user.id });

    // Return user without sensitive fields
    const { passwordHash: _, ...safeUser } = user;

    return created({ token, refreshToken, user: safeUser });
  } catch (err) {
    console.error('[register] error:', err);
    return serverError();
  }
};
