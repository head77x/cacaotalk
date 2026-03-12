'use strict';

const { UpdateCommand, GetCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  badRequest,
  notFound,
  serverError,
  isValidDisplayName,
} = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;

const ALLOWED_FIELDS = ['displayName', 'statusMessage', 'profileImageUrl', 'backgroundImageUrl'];

/**
 * PUT /users/me
 * Body: { displayName?, statusMessage?, profileImageUrl?, backgroundImageUrl? }
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const body = JSON.parse(event.body || '{}');

    // Validate displayName if provided
    if (body.displayName !== undefined && !isValidDisplayName(body.displayName)) {
      return badRequest('표시 이름은 1~50자여야 합니다');
    }

    const updates = Object.entries(body)
      .filter(([key]) => ALLOWED_FIELDS.includes(key))
      .reduce((acc, [k, v]) => ({ ...acc, [k]: v }), {});

    if (Object.keys(updates).length === 0) {
      return badRequest('변경할 필드가 없습니다');
    }

    const now = new Date().toISOString();
    updates.updatedAt = now;

    const setExpression = Object.keys(updates)
      .map((k, i) => `#f${i} = :v${i}`)
      .join(', ');
    const expressionNames = Object.fromEntries(
      Object.keys(updates).map((k, i) => [`#f${i}`, k])
    );
    const expressionValues = Object.fromEntries(
      Object.values(updates).map((v, i) => [`:v${i}`, v])
    );

    const result = await dynamo.send(
      new UpdateCommand({
        TableName: USERS_TABLE,
        Key: { id: userId },
        UpdateExpression: `SET ${setExpression}`,
        ExpressionAttributeNames: expressionNames,
        ExpressionAttributeValues: expressionValues,
        ConditionExpression: 'attribute_exists(id)',
        ReturnValues: 'ALL_NEW',
      })
    );

    const { passwordHash, ...safeUser } = result.Attributes;
    return ok({ user: safeUser });
  } catch (err) {
    if (err.name === 'ConditionalCheckFailedException') {
      return notFound('사용자를 찾을 수 없습니다');
    }
    console.error('[updateMe] error:', err);
    return serverError();
  }
};
