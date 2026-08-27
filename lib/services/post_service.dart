import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/post.dart';

class PostService {
  Future<List<Post>> getPosts({
    int limit = 30,
    int skip = 0,
  }) async {
    final Uri uri = Uri.parse(
      '$host/posts?limit=$limit&skip=$skip',
    );

    return _fetchPosts(uri);
  }

  Future<List<Post>> getPostsByUserId(
    int userId,
  ) async {
    final Uri uri = Uri.parse(
      '$host/posts/user/$userId',
    );

    return _fetchPosts(uri);
  }

  Future<List<Post>> _fetchPosts(
    Uri uri,
  ) async {
    final http.Response response =
        await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final List<dynamic> postsJson =
          data['posts'] ?? [];

      return postsJson
          .map(
            (post) => Post.fromJson(
              post as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    throw Exception(
      'Failed to load posts: ${response.statusCode}',
    );
  }
}