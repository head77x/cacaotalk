'use strict';

const { PutCommand, GetCommand } = require('@aws-sdk/lib-dynamodb');
const { v4: uuidv4 } = require('uuid');
const {
  dynamo,
  created,
  badRequest,
  notFound,
  serverError,
} = require('/opt/nodejs/utils');

const POSTS_TABLE = process.env.POSTS_TABLE;
const USERS_TABLE = process.env.USERS_TABLE;

const ALLOWED_TYPES = ['text', 'image', 'video'];

/**
 * POST /posts
 * Body: { type, content?, mediaUrls?: string[] }
 */
module.exports.handler = async (event) => {
  try {
    const authorId = event.requestContext.authorizer.userId;
    const body = JSON.parse(event.body || '{}');
    const { type = 'text', content, mediaUrls = [] } = body;

    if (!ALLOWED_TYPES.includes(type)) {
      return badRequest('유효하지 않은 포스트 타입입니다');
    }
    if (!content && mediaUrls.length === 0) {
      return badRequest('내용 또는 미디어가 필요합니다');
    }

    // Fetch author info
    const authorResult = await dynamo.send(
      new GetCommand({ TableName: USERS_TABLE, Key: { id: authorId } })
    );
    if (!authorResult.Item) return notFound('사용자를 찾을 수 없습니다');

    const author = authorResult.Item;
    const now = new Date().toISOString();
    const postId = uuidv4();

    const post = {
      id: postId,
      authorId,
      authorName: author.displayName,
      authorProfileUrl: author.profileImageUrl || null,
      type,
      content: content?.trim() || null,
      mediaUrls: Array.isArray(mediaUrls) ? mediaUrls : [],
      likeCount: 0,
      commentCount: 0,
      likedBy: [],
      createdAt: now,
      updatedAt: now,
    };

    await dynamo.send(new PutCommand({ TableName: POSTS_TABLE, Item: post }));

    return created({ post });
  } catch (err) {
    console.error('[createPost] error:', err);
    return serverError();
  }
};
