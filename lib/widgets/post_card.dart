import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../models/comment.dart';
import '../models/user.dart';
import '../services/comment_service.dart';
import '../services/user_service.dart';
import 'custom_font.dart';

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: color,
      ),
      label: CustomFont(
        text: label,
        fontSize: 12.sp,
        color: color,
        maxLines: 1,
      ),
    );
  }
}

class PostCard extends StatefulWidget {
  final int postId;
  final String userName;
  final String postContent;
  final String date;
  final int numOfLikes;
  final bool hasImage;
  final String profileImagePath;

  const PostCard({
    super.key,
    required this.postId,
    required this.userName,
    required this.postContent,
    required this.date,
    required this.profileImagePath,
    this.numOfLikes = 0,
    this.hasImage = false,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final CommentService _commentService =
      CommentService();

  final UserService _userService =
      UserService();

  final TextEditingController _commentController =
      TextEditingController();

  final FocusNode _commentFocusNode =
      FocusNode();

  final List<CommentModel> _comments = [];

  late int _currentLikes;

  bool _isLiked = false;
  bool _showComments = false;
  bool _commentsLoaded = false;
  bool _isLoadingComments = false;
  bool _isSendingComment = false;

  @override
  void initState() {
    super.initState();

    _currentLikes = widget.numOfLikes;
  }

  void _toggleLike() {
    setState(() {
      if (_isLiked) {
        _isLiked = false;

        if (_currentLikes > 0) {
          _currentLikes--;
        }
      } else {
        _isLiked = true;
        _currentLikes++;
      }
    });
  }

  Future<void> _loadComments() async {
    if (_commentsLoaded) {
      return;
    }

    setState(() {
      _isLoadingComments = true;
    });

    try {
      final List<CommentModel> comments =
          await _commentService.getCommentsByPostId(
        widget.postId,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _comments
          ..clear()
          ..addAll(comments);

        _commentsLoaded = true;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to load comments: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingComments = false;
        });
      }
    }
  }

  Future<void> _toggleComments() async {
    if (!_showComments) {
      setState(() {
        _showComments = true;
      });

      await _loadComments();
    } else {
      setState(() {
        _showComments = false;
      });
    }
  }

  Future<void> _focusCommentField() async {
    if (!_showComments) {
      setState(() {
        _showComments = true;
      });

      await _loadComments();
    }

    if (!mounted) {
      return;
    }

    _commentFocusNode.requestFocus();
  }

  Future<void> _addComment() async {
    final String body =
        _commentController.text.trim();

    if (body.isEmpty) {
      return;
    }

    final User? user =
        await _userService.getSavedUser();

    if (!mounted) {
      return;
    }

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please log in before adding a comment.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isSendingComment = true;
    });

    try {
      final CommentModel addedComment =
          await _commentService.addComment(
        body: body,
        postId: widget.postId,
        userId: user.id,
      );

      final String fullName =
          '${user.firstName} ${user.lastName}'
              .trim();

      final CommentModel visibleComment =
          CommentModel(
        id: addedComment.id,
        body: addedComment.body,
        postId: widget.postId,
        likes: addedComment.likes,
        userId: user.id,
        username: user.username,
        fullName: fullName.isNotEmpty
            ? fullName
            : user.username,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _comments.add(visibleComment);
        _commentsLoaded = true;
        _showComments = true;
      });

      _commentController.clear();
      _commentFocusNode.unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Comment added successfully.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to add comment: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingComment = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    final Color textColor =
        Theme.of(context)
            .colorScheme
            .onSurface;

    final Color actionColor = darkMode
        ? Theme.of(context)
            .colorScheme
            .primary
        : FB_DARK_PRIMARY;

    final Color likedColor =
        Theme.of(context).colorScheme.primary;

    return Card(
      margin: EdgeInsets.all(10.w),
      child: Padding(
        padding: EdgeInsets.all(10.w),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15.sp,
                  backgroundImage: AssetImage(
                    widget.profileImagePath,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      CustomFont(
                        text: widget.userName,
                        fontSize: 15.sp,
                        color: textColor,
                        fontWeight:
                            FontWeight.bold,
                        maxLines: 1,
                      ),
                      Row(
                        children: [
                          CustomFont(
                            text: widget.date,
                            fontSize: 12.sp,
                            color: Colors.grey,
                            maxLines: 1,
                          ),
                          SizedBox(width: 3.w),
                          Icon(
                            Icons.public,
                            size: 15.sp,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.more_horiz,
                ),
              ],
            ),
            SizedBox(height: 8.h),
            CustomFont(
              text: widget.postContent,
              fontSize: 12.sp,
              color: textColor,
              maxLines: 5,
            ),
            if (widget.hasImage) ...[
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(8.r),
                child: Image.asset(
                  'assets/images/dem.jpg',
                  width: double.infinity,
                  height: 200.h,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            SizedBox(height: 5.h),
            Divider(
              color: Colors.grey.shade400,
            ),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround,
              children: [
                ActionButton(
                  icon: _isLiked
                      ? Icons.thumb_up
                      : Icons.thumb_up_outlined,
                  label: '$_currentLikes',
                  color: _isLiked
                      ? likedColor
                      : actionColor,
                  onPressed: _toggleLike,
                ),
                ActionButton(
                  icon: Icons.comment_outlined,
                  label: 'Comment',
                  color: actionColor,
                  onPressed:
                      _focusCommentField,
                ),
                ActionButton(
                  icon: Icons.redo,
                  label: 'Share',
                  color: actionColor,
                  onPressed: () {},
                ),
              ],
            ),
            Divider(
              color: Colors.grey.shade400,
            ),
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 12.sp,
                  backgroundImage: AssetImage(
                    widget.profileImagePath,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: TextField(
                    controller:
                        _commentController,
                    focusNode:
                        _commentFocusNode,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction:
                        TextInputAction.send,
                    onSubmitted: (_) {
                      if (!_isSendingComment) {
                        _addComment();
                      }
                    },
                    decoration: InputDecoration(
                      hintText:
                          'Write a comment...',
                      isDense: true,
                      filled: true,
                      fillColor: darkMode
                          ? Colors.grey.shade800
                          : Colors.grey.shade200,
                      contentPadding:
                          EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 9.h,
                      ),
                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          20.r,
                        ),
                        borderSide:
                            BorderSide.none,
                      ),
                      suffixIcon:
                          _isSendingComment
                              ? Padding(
                                  padding:
                                      EdgeInsets.all(
                                    10.r,
                                  ),
                                  child:
                                      SizedBox(
                                    width: 15.r,
                                    height: 15.r,
                                    child:
                                        const CircularProgressIndicator(
                                      strokeWidth:
                                          2,
                                    ),
                                  ),
                                )
                              : IconButton(
                                  onPressed:
                                      _addComment,
                                  icon:
                                      const Icon(
                                    Icons.send,
                                  ),
                                  tooltip:
                                      'Add comment',
                                ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            InkWell(
              onTap: _toggleComments,
              child: Padding(
                padding:
                    EdgeInsets.symmetric(
                  vertical: 4.h,
                ),
                child: Text(
                  _showComments
                      ? 'Hide comments'
                      : _commentsLoaded
                          ? 'View comments (${_comments.length})'
                          : 'View comments',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight:
                        FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ),
            if (_showComments)
              _buildCommentsSection(
                textColor,
                darkMode,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsSection(
    Color textColor,
    bool darkMode,
  ) {
    if (_isLoadingComments) {
      return Padding(
        padding:
            EdgeInsets.symmetric(
          vertical: 15.h,
        ),
        child: const Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (_comments.isEmpty) {
      return Padding(
        padding:
            EdgeInsets.symmetric(
          vertical: 10.h,
        ),
        child: Text(
          'No comments yet.',
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey,
          ),
        ),
      );
    }

    return Padding(
      padding:
          EdgeInsets.only(top: 5.h),
      child: Column(
        children: _comments
            .map(
              (comment) =>
                  _buildCommentItem(
                comment,
                textColor,
                darkMode,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildCommentItem(
    CommentModel comment,
    Color textColor,
    bool darkMode,
  ) {
    final String displayName =
        comment.fullName.isNotEmpty
            ? comment.fullName
            : comment.username;

    final String firstLetter =
        displayName.isNotEmpty
            ? displayName[0].toUpperCase()
            : 'U';

    return Padding(
      padding:
          EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15.r,
            child: Text(
              firstLetter,
              style: TextStyle(
                fontSize: 12.sp,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: darkMode
                    ? Colors.grey.shade800
                    : Colors.grey.shade200,
                borderRadius:
                    BorderRadius.circular(
                  12.r,
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight:
                          FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    comment.body,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: textColor,
                    ),
                  ),
                  if (comment.likes > 0) ...[
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.thumb_up,
                          size: 12.sp,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          '${comment.likes}',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();

    super.dispose();
  }
}