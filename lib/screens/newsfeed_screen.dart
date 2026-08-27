import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import '../widgets/post_card.dart';

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() =>
      _NewsFeedScreenState();
}

class _NewsFeedScreenState
    extends State<NewsFeedScreen> {
  final PostService _postService =
      PostService();

  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();

    _postsFuture =
        _postService.getPosts();
  }

  void _retry() {
    setState(() {
      _postsFuture =
          _postService.getPosts();
    });
  }

  Future<void> _refreshPosts() async {
    final Future<List<Post>> refreshedPosts =
        _postService.getPosts();

    setState(() {
      _postsFuture = refreshedPosts;
    });

    await refreshedPosts;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Post>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(
              color: FB_DARK_PRIMARY,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 50.sp,
                    color: FB_DARK_PRIMARY,
                  ),
                  SizedBox(height: 15.h),
                  Text(
                    'Unable to load posts.',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    '${snapshot.error}',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: _retry,
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          FB_DARK_PRIMARY,
                      foregroundColor:
                          Colors.white,
                    ),
                    child:
                        const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final List<Post> posts =
            snapshot.data ?? [];

        if (posts.isEmpty) {
          return const Center(
            child: Text(
              'No posts available.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _refreshPosts,
          color: FB_DARK_PRIMARY,
          child: ListView.builder(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                EdgeInsets.symmetric(
              vertical: 10.h,
            ),
            itemCount: posts.length,
            itemBuilder: (
              context,
              index,
            ) {
              final Post post =
                  posts[index];

              return PostCard(
                postId: post.id,
                userName:
                    'User ${post.userId}',
                postContent:
                    post.body,
                date:
                    'Post #${post.id}',
                numOfLikes:
                    post.likes,
                profileImagePath:
                    'assets/images/owl.jpg',
                hasImage: false,
              );
            },
          ),
        );
      },
    );
  }
}