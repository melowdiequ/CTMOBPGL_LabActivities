import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 1));

    final bool loggedIn = await _userService.isLoggedIn();

    if (!mounted) {
      return;
    }

    if (loggedIn) {
      final User? user = await _userService.getSavedUser();

      if (!mounted) {
        return;
      }

      if (user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              userName: user.username,
            ),
          ),
        );

        return;
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LogInScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 40.h,
            color: FB_DARK_PRIMARY,
          ),
          Expanded(
            child: Center(
              child: Image.asset(
                'assets/images/NUCCITLogo_Black.png',
                width: 220.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 30.h),
            child: CircularProgressIndicator(
              color: FB_DARK_PRIMARY,
            ),
          ),
          Container(
            width: double.infinity,
            height: 40.h,
            color: FB_DARK_PRIMARY,
          ),
        ],
      ),
    );
  }
}