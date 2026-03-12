'use strict';

const { verifyToken } = require('/opt/nodejs/utils');

/**
 * Lambda token authorizer for API Gateway.
 * Validates Bearer JWT and returns an IAM policy.
 */
module.exports.handler = async (event) => {
  const token = extractBearerToken(event.authorizationToken);

  if (!token) {
    throw new Error('Unauthorized');
  }

  const decoded = verifyToken(token);
  if (!decoded || !decoded.userId) {
    throw new Error('Unauthorized');
  }

  return buildPolicy(decoded.userId, 'Allow', event.methodArn, {
    userId: decoded.userId,
    username: decoded.username || '',
  });
};

function extractBearerToken(header) {
  if (!header) return null;
  if (header.startsWith('Bearer ')) return header.slice(7);
  return header; // Lambda test console passes token directly
}

function buildPolicy(principalId, effect, resource, context = {}) {
  return {
    principalId,
    policyDocument: {
      Version: '2012-10-17',
      Statement: [
        {
          Action: 'execute-api:Invoke',
          Effect: effect,
          Resource: resource,
        },
      ],
    },
    context,
  };
}
