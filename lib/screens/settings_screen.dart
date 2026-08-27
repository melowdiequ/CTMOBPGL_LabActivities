import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/user.dart';
import '../providers/theme_provider.dart';
import '../services/user_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(
    BuildContext context,
  ) async {
    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text(
            'Are you sure you want to sign out?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                context,
                false,
              ),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                context,
                true,
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await UserService().logout();

    if (!context.mounted) {
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeProvider themeProvider =
        context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          FutureBuilder<User?>(
            future:
                UserService().getSavedUser(),
            builder: (context, snapshot) {
              final User? user =
                  snapshot.data;

              final String name =
                  user == null
                      ? 'User'
                      : '${user.firstName} ${user.lastName}'
                          .trim();

              return Card(
                child: Padding(
                  padding:
                      EdgeInsets.all(16.w),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                        backgroundColor:
                            Colors.grey.shade300,
                        child:
                            user != null &&
                                    user.image
                                        .isNotEmpty
                                ? ClipOval(
                                    child:
                                        Image.network(
                                      user.image,
                                      width: 60.r,
                                      height: 60.r,
                                      fit:
                                          BoxFit.cover,
                                      errorBuilder:
                                          (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return Icon(
                                          Icons
                                              .person,
                                          size: 35.sp,
                                        );
                                      },
                                    ),
                                  )
                                : Icon(
                                    Icons.person,
                                    size: 35.sp,
                                  ),
                      ),
                      SizedBox(width: 15.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Text(
                              name,
                              style:
                                  TextStyle(
                                fontSize:
                                    17.sp,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                            SizedBox(
                              height: 4.h,
                            ),
                            Text(
                              user?.email ??
                                  '',
                              style:
                                  TextStyle(
                                fontSize:
                                    13.sp,
                                color:
                                    Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 20.h),
          Text(
            'Preferences',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                themeProvider.isDarkMode
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ),
              title: const Text(
                'Dark Mode',
              ),
              subtitle: const Text(
                'Change the application appearance',
              ),
              value:
                  themeProvider.isDarkMode,
              onChanged: (value) {
                themeProvider.setDarkMode(
                  value,
                );
              },
            ),
          ),
          SizedBox(height: 30.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              onPressed: () =>
                  _signOut(context),
              icon: const Icon(
                Icons.logout,
              ),
              label:
                  const Text('Sign Out'),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    FB_DARK_PRIMARY,
                foregroundColor:
                    Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}