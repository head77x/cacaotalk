'use strict';

const { UpdateCommand, GetCommand } = require('@aws-sdk/lib-dynamodb');
const {
  dynamo,
  ok,
  notFound,
  serverError,
} = require('/opt/nodejs/utils');

const POSTS_TABLE = process.env.POSTS_TABLE;

/**
 * POST /posts/{postId}/like
 * Toggles like on a post.
 */
module.exports.handler = async (event) => {
  try {
    const userId = event.requestContext.authorizer.userId;
    const { postId } = event.pathParameters;

    const result = await dynamo.send(
      new GetCommand({ TableName: POSTS_TABLE, Key: { id: postId } })
    );
    if (!result.Item) return notFound('포스트를 찾을 수 없습니다');

    const post = result.Item;
    const likedBy = post.likedBy || [];
    const isLiked = likedBy.includes(userId);

    let updateExpression;
    let expressionValues;

    if (isLiked) {
      // Unlike
      updateExpression = 'SET likeCount = likeCount - :one, likedBy = :newList, updatedAt = :now';
      expressionValues = {
        ':one': 1,
        ':newList': likedBy.filter((id) => id !== userId),
        ':now': new Date().toISOString(),
      };
    } else {
      // Like
      updateExpression = 'SET likeCount = likeCount + :one, likedBy = list_append(likedBy, :user), updatedAt = :now';
      expressionValues = {
        ':one': 1,
        ':user': [userId],
        ':now': new Date().toISOString(),
      };
    }

    await dynamo.send(
      new UpdateCommand({
        TableName: POSTS_TABLE,
        Key: { id: postId },
        UpdateExpression: updateExpression,
        ExpressionAttributeValues: expressionValues,
      })
    );

    return ok({ liked: !isLiked });
  } catch (err) {
    console.error('[likePost] error:', err);
    return serverError();
  }
};
