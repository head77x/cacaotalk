'use strict';

const { ScanCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  serverError,
  parsePagination,
  encodeNextToken,
} = require('/opt/nodejs/utils');

const POSTS_TABLE = process.env.POSTS_TABLE;

/**
 * GET /posts
 * Returns a feed of recent posts (all friends' posts in production
 * would use a fan-out write pattern; simplified here with scan).
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const { limit, nextToken } = parsePagination(event.queryStringParameters);

    const result = await dynamo.send(
      new ScanCommand({
        TableName: POSTS_TABLE,
        Limit: limit,
        ExclusiveStartKey: nextToken,
      })
    );

    const posts = (result.Items || []).map((post) => ({
      ...post,
      isLiked: (post.likedBy || []).includes(userId),
      likedBy: undefined, // Don't expose full list
    }));

    // Sort by createdAt descending
    posts.sort((a, b) => b.createdAt.localeCompare(a.createdAt));

    return ok({
      posts,
      nextToken: encodeNextToken(result.LastEvaluatedKey),
    });
  } catch (err) {
    console.error('[listPosts] error:', err);
    return serverError();
  }
};
