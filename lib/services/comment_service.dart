import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/comment.dart';

class CommentService {
  Future<List<CommentModel>> getCommentsByPostId(
    int postId,
  ) async {
    final Uri uri = Uri.parse(
      '$host/comments/post/$postId',
    );

    final http.Response response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final List<dynamic> commentsJson =
          data['comments'] ?? [];

      return commentsJson
          .map(
            (comment) => CommentModel.fromJson(
              comment as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    throw Exception(
      'Failed to load comments: ${response.statusCode}',
    );
  }

  Future<CommentModel> addComment({
    required String body,
    required int postId,
    required int userId,
  }) async {
    final Uri uri = Uri.parse(
      '$host/comments/add',
    );

    final http.Response response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'body': body,
        'postId': postId,
        'userId': userId,
      }),
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      return CommentModel.fromJson(data);
    }

    throw Exception(
      'Failed to add comment: ${response.statusCode}',
    );
  }
}