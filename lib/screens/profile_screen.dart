import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/post_service.dart';
import '../services/user_service.dart';
import '../widgets/custom_font.dart';
import '../widgets/post_card.dart';

class ProfileScreen
    extends StatefulWidget {
  final String userName;

  const ProfileScreen({
    super.key,
    required this.userName,
  });

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen>
    with TickerProviderStateMixin {
  final UserService _userService =
      UserService();

  final PostService _postService =
      PostService();

  User? _user;
  Future<List<Post>>? _postsFuture;

  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final User? user =
        await _userService.getSavedUser();

    if (!mounted) {
      return;
    }

    setState(() {
      _user = user;

      if (user != null) {
        _postsFuture =
            _postService
                .getPostsByUserId(
          user.id,
        );
      } else {
        _postsFuture =
            Future.value(<Post>[]);
      }

      _isLoadingUser = false;
    });
  }

  String get _displayName {
    if (_user == null) {
      return widget.userName;
    }

    final String fullName =
        '${_user!.firstName} ${_user!.lastName}'
            .trim();

    if (fullName.isNotEmpty) {
      return fullName;
    }

    return _user!.username;
  }

  Widget _profilePicture({
    required double size,
  }) {
    if (_user != null &&
        _user!.image.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _user!.image,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (
            context,
            error,
            stackTrace,
          ) {
            return Image.asset(
              'assets/images/owl.jpg',
              width: size,
              height: size,
              fit: BoxFit.cover,
            );
          },
        ),
      );
    }

    return ClipOval(
      child: Image.asset(
        'assets/images/owl.jpg',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }

  void _openPhoto(
    BuildContext context,
    String imagePath,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            Scaffold(
          backgroundColor:
              Colors.black,
          appBar: AppBar(
            backgroundColor:
                Colors.black,
            iconTheme:
                const IconThemeData(
              color: Colors.white,
            ),
          ),
          body: Center(
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        Theme.of(context)
            .colorScheme
            .onSurface;

    if (_isLoadingUser) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: () =>
                      _openPhoto(
                    context,
                    'assets/images/gege.jpg',
                  ),
                  child: Container(
                    height: 200.h,
                    width: double.infinity,
                    decoration:
                        const BoxDecoration(
                      image:
                          DecorationImage(
                        image: AssetImage(
                          'assets/images/gege.jpg',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -50.h,
                  left: 20.w,
                  child: Stack(
                    children: [
                      Container(
                        width: 100.r,
                        height: 100.r,
                        decoration:
                            BoxDecoration(
                          shape:
                              BoxShape.circle,
                          border:
                              Border.all(
                            color:
                                Theme.of(
                                      context,
                                    )
                                    .scaffoldBackgroundColor,
                            width: 4,
                          ),
                        ),
                        child:
                            _profilePicture(
                          size: 100.r,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child:
                            CircleAvatar(
                          radius: 15.r,
                          backgroundColor:
                              Colors
                                  .grey
                                  .shade300,
                          child: Icon(
                            Icons.camera_alt,
                            size: 16.sp,
                            color:
                                Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 60.h),
            Padding(
              padding:
                  EdgeInsets.symmetric(
                horizontal: 20.w,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  CustomFont(
                    text: _displayName,
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 20.sp,
                    color: textColor,
                    maxLines: 1,
                  ),
                  SizedBox(height: 3.h),
                  if (_user != null)
                    Text(
                      '@${_user!.username}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color:
                            Colors.grey,
                      ),
                    ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      CustomButton(
                        buttonName:
                            'Follow',
                        onPressed: () {},
                      ),
                      SizedBox(
                        width: 10.w,
                      ),
                      CustomButton(
                        buttonName:
                            'Message',
                        buttonType:
                            'outlined',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            TabBar(
              indicatorColor:
                  FB_DARK_PRIMARY,
              tabs: [
                Tab(
                  child: CustomFont(
                    text: 'Posts',
                    fontSize: 15.sp,
                    color: textColor,
                    maxLines: 1,
                  ),
                ),
                Tab(
                  child: CustomFont(
                    text: 'About',
                    fontSize: 15.sp,
                    color: textColor,
                    maxLines: 1,
                  ),
                ),
                Tab(
                  child: CustomFont(
                    text: 'Photos',
                    fontSize: 15.sp,
                    color: textColor,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildPostsTab(),
                  _buildAboutTab(
                    textColor,
                  ),
                  _buildPhotosTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsTab() {
    return FutureBuilder<List<Post>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding:
                  EdgeInsets.all(20.w),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 45,
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  const Text(
                    'Unable to load profile posts.',
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  ElevatedButton(
                    onPressed:
                        _loadProfile,
                    child: const Text(
                      'Retry',
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final List<Post> posts =
            snapshot.data ?? [];

        if (posts.isEmpty) {
          return Center(
            child: Text(
              _user == null
                  ? 'No user data available.'
                  : 'No posts found for User ID ${_user!.id}.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadProfile,
          child: ListView.builder(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                EdgeInsets.symmetric(
              vertical: 5.h,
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
  userName: _displayName,
  postContent: post.body,
  date: 'Post #${post.id}',
  numOfLikes: post.likes,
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

  Widget _buildAboutTab(
    Color textColor,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          CustomFont(
            text: 'About Me',
            fontWeight:
                FontWeight.bold,
            fontSize: 18.sp,
            color: textColor,
            maxLines: 1,
          ),
          SizedBox(height: 15.h),
          _aboutItem(
            Icons.person,
            'Name',
            _displayName,
          ),
          if (_user != null) ...[
            _aboutItem(
              Icons.alternate_email,
              'Username',
              _user!.username,
            ),
            _aboutItem(
              Icons.email_outlined,
              'Email',
              _user!.email,
            ),
            _aboutItem(
              Icons.badge_outlined,
              'User ID',
              '${_user!.id}',
            ),
            _aboutItem(
              Icons.person_outline,
              'Gender',
              _user!.gender,
            ),
          ],
        ],
      ),
    );
  }

  Widget _aboutItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: 15.h),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosTab() {
    return Padding(
      padding: EdgeInsets.all(10.w),
      child: GridView.builder(
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 5,
          crossAxisSpacing: 5,
        ),
        itemCount: 9,
        itemBuilder: (
          context,
          index,
        ) {
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _openPhoto(
                  context,
                  'assets/images/gege.jpg',
                );
              },
              child: Container(
                margin:
                    const EdgeInsets.all(
                  2,
                ),
                decoration:
                    BoxDecoration(
                  borderRadius:
                      BorderRadius
                          .circular(
                    8.r,
                  ),
                  image:
                      const DecorationImage(
                    image: AssetImage(
                      'assets/images/gege.jpg',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CustomButton
    extends StatelessWidget {
  final String buttonType;
  final String buttonName;
  final Color? fontColor;
  final Color? outlineColor;
  final VoidCallback onPressed;

  const CustomButton({
    super.key,
    this.buttonType = 'elevated',
    required this.buttonName,
    this.fontColor,
    this.outlineColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color currentTextColor =
        fontColor ??
            Theme.of(context)
                .colorScheme
                .onSurface;

    final Color currentOutlineColor =
        outlineColor ??
            Theme.of(context)
                .colorScheme
                .outline;

    if (buttonType.toLowerCase() ==
        'outlined') {
      return OutlinedButton(
        onPressed: onPressed,
        style:
            OutlinedButton.styleFrom(
          padding:
              EdgeInsets.symmetric(
            horizontal: 30.w,
            vertical: 10.h,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              10,
            ),
          ),
          side: BorderSide(
            color:
                currentOutlineColor,
          ),
        ),
        child: CustomFont(
          text: buttonName,
          fontSize: 12.sp,
          color: currentTextColor,
          maxLines: 1,
        ),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: 30.w,
          vertical: 10.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            10,
          ),
        ),
      ),
      child: CustomFont(
        text: buttonName,
        fontSize: 12.sp,
        color: currentTextColor,
        maxLines: 1,
      ),
    );
  }
}