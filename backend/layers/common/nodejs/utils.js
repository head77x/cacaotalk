'use strict';

const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient } = require('@aws-sdk/lib-dynamodb');
const jwt = require('jsonwebtoken');

// ─── DynamoDB Client ───────────────────────────────────────────────────────────
const ddbClient = new DynamoDBClient({ region: process.env.AWS_REGION || 'ap-northeast-2' });
const dynamo = DynamoDBDocumentClient.from(ddbClient, {
  marshallOptions: { removeUndefinedValues: true },
});

// ─── HTTP Response Helpers ─────────────────────────────────────────────────────
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Credentials': true,
  'Content-Type': 'application/json',
};

/**
 * Returns a 200 JSON response.
 * @param {object} body
 */
const ok = (body) => ({
  statusCode: 200,
  headers: corsHeaders,
  body: JSON.stringify(body),
});

/**
 * Returns a 201 Created JSON response.
 * @param {object} body
 */
const created = (body) => ({
  statusCode: 201,
  headers: corsHeaders,
  body: JSON.stringify(body),
});

/**
 * Returns an error JSON response.
 * @param {number} statusCode
 * @param {string} message
 */
const error = (statusCode, message) => ({
  statusCode,
  headers: corsHeaders,
  body: JSON.stringify({ error: message }),
});

const badRequest = (msg = '잘못된 요청입니다') => error(400, msg);
const unauthorized = (msg = '인증이 필요합니다') => error(401, msg);
const forbidden = (msg = '접근 권한이 없습니다') => error(403, msg);
const notFound = (msg = '리소스를 찾을 수 없습니다') => error(404, msg);
const serverError = (msg = '서버 오류가 발생했습니다') => error(500, msg);

// ─── JWT Helpers ───────────────────────────────────────────────────────────────
const JWT_SECRET = process.env.JWT_SECRET || 'change-this-in-production';
const JWT_EXPIRES_IN = '7d';
const REFRESH_EXPIRES_IN = '30d';

/**
 * Signs a JWT access token.
 * @param {{ userId: string, username: string }} payload
 */
const signToken = (payload) =>
  jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

/**
 * Signs a JWT refresh token.
 * @param {{ userId: string }} payload
 */
const signRefreshToken = (payload) =>
  jwt.sign(payload, JWT_SECRET, { expiresIn: REFRESH_EXPIRES_IN });

/**
 * Verifies and decodes a JWT. Returns null on failure.
 * @param {string} token
 */
const verifyToken = (token) => {
  try {
    return jwt.verify(token, JWT_SECRET);
  } catch {
    return null;
  }
};

/**
 * Extracts Bearer token from Authorization header.
 * @param {object} headers
 */
const extractToken = (headers) => {
  const authHeader = headers?.Authorization || headers?.authorization || '';
  if (!authHeader.startsWith('Bearer ')) return null;
  return authHeader.slice(7);
};

// ─── Pagination Helpers ────────────────────────────────────────────────────────
const DEFAULT_PAGE_SIZE = 30;

/**
 * Parses pagination query parameters.
 * @param {object} queryParams
 */
const parsePagination = (queryParams = {}) => ({
  limit: Math.min(parseInt(queryParams.limit, 10) || DEFAULT_PAGE_SIZE, 100),
  nextToken: queryParams.nextToken
    ? JSON.parse(Buffer.from(queryParams.nextToken, 'base64').toString())
    : undefined,
});

/**
 * Encodes a DynamoDB LastEvaluatedKey as a base64 pagination token.
 * @param {object|undefined} lastKey
 */
const encodeNextToken = (lastKey) =>
  lastKey
    ? Buffer.from(JSON.stringify(lastKey)).toString('base64')
    : undefined;

// ─── Validation Helpers ────────────────────────────────────────────────────────
const isValidPhone = (phone) => /^\+?[\d\s\-().]{7,15}$/.test(phone);
const isValidPassword = (pw) => typeof pw === 'string' && pw.length >= 8;
const isValidDisplayName = (name) =>
  typeof name === 'string' && name.trim().length >= 1 && name.trim().length <= 50;

module.exports = {
  dynamo,
  ok,
  created,
  error,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  serverError,
  signToken,
  signRefreshToken,
  verifyToken,
  extractToken,
  parsePagination,
  encodeNextToken,
  isValidPhone,
  isValidPassword,
  isValidDisplayName,
};
