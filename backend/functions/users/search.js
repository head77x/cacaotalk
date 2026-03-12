'use strict';

const { QueryCommand, ScanCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  badRequest,
  serverError,
} = require('/opt/nodejs/utils');

const USERS_TABLE = process.env.USERS_TABLE;

/**
 * GET /users/search?q=<query>
 * Searches users by phone or username.
 */
module.exports.handler = async (event) => {
  try {
    const q = event.queryStringParameters?.q?.trim();
    if (!q || q.length < 2) {
      return badRequest('검색어는 2자 이상이어야 합니다');
    }

    let users = [];

    // Try phone lookup
    if (/^\+?[\d\s\-().]{7,}$/.test(q)) {
      const result = await dynamo.send(
        new QueryCommand({
          TableName: USERS_TABLE,
          IndexName: 'phone-index',
          KeyConditionExpression: 'phone = :phone',
          ExpressionAttributeValues: { ':phone': q },
          Limit: 10,
        })
      );
      users = result.Items || [];
    }

    // Try username lookup
    if (users.length === 0) {
      const result = await dynamo.send(
        new QueryCommand({
          TableName: USERS_TABLE,
          IndexName: 'username-index',
          KeyConditionExpression: 'username = :username',
          ExpressionAttributeValues: { ':username': q.toLowerCase() },
          Limit: 10,
        })
      );
      users = result.Items || [];
    }

    const safeUsers = users.map(({ passwordHash, ...u }) => u);
    return ok({ users: safeUsers });
  } catch (err) {
    console.error('[searchUsers] error:', err);
    return serverError();
  }
};
