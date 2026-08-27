import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../services/user_service.dart';
import '../widgets/custom_inkwell_button.dart';
import '../widgets/custom_textformfield.dart';
import 'home_screen.dart';

class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final UserService _userService = UserService();

  bool _isObscure = true;
  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = await _userService.login(
        username: usernameController.text,
        password: passwordController.text,
      );

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            userName: user.username,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      String message = error.toString();

      if (message.startsWith('Exception: ')) {
        message = message.replaceFirst('Exception: ', '');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: FB_DARK_PRIMARY,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          height: ScreenUtil().screenHeight,
          width: ScreenUtil().screenWidth,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: ScreenUtil().screenWidth,
                  height: ScreenUtil().setHeight(40),
                  color: FB_DARK_PRIMARY,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        ScreenUtil().setWidth(25),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/NUCCITLogo_Black.png',
                        height:
                            ScreenUtil().setHeight(200),
                      ),
                      SizedBox(
                        height:
                            ScreenUtil().setHeight(30),
                      ),
                      CustomTextFormField(
                        height:
                            ScreenUtil().setHeight(10),
                        width:
                            ScreenUtil().setWidth(10),
                        controller:
                            usernameController,
                        onSaved: (value) {},
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Enter your Username';
                          }

                          return null;
                        },
                        fontSize:
                            ScreenUtil().setSp(15),
                        fontColor:
                            FB_DARK_PRIMARY,
                        hintTextSize:
                            ScreenUtil().setSp(15),
                        hintText: 'Username',
                      ),
                      SizedBox(
                        height:
                            ScreenUtil().setHeight(10),
                      ),
                      CustomTextFormField(
                        height:
                            ScreenUtil().setHeight(10),
                        width:
                            ScreenUtil().setWidth(10),
                        controller:
                            passwordController,
                        isObscure: _isObscure,
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return 'Enter your password';
                          }

                          return null;
                        },
                        onSaved: (value) {},
                        fontSize:
                            ScreenUtil().setSp(15),
                        fontColor:
                            FB_DARK_PRIMARY,
                        hintTextSize:
                            ScreenUtil().setSp(15),
                        hintText: 'Password',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isObscure
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isObscure =
                                  !_isObscure;
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        height:
                            ScreenUtil().setHeight(50),
                      ),
                      _isLoading
                          ? SizedBox(
                              height: 40.h,
                              child:
                                  const Center(
                                child:
                                    CircularProgressIndicator(
                                  color:
                                      FB_DARK_PRIMARY,
                                ),
                              ),
                            )
                          : CustomInkwellButton(
                              onTap: _login,
                              height:
                                  ScreenUtil()
                                      .setHeight(40),
                              width:
                                  ScreenUtil()
                                      .screenWidth,
                              buttonName: 'Login',
                              fontSize:
                                  ScreenUtil()
                                      .setSp(15),
                            ),
                    ],
                  ),
                ),
                Container(
                  width: ScreenUtil().screenWidth,
                  height:
                      ScreenUtil().setHeight(40),
                  color: FB_DARK_PRIMARY,
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        'You do not have an account?',
                        style: TextStyle(
                          color:
                              Colors.grey.shade200,
                          fontSize:
                              ScreenUtil()
                                  .setSp(15),
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Navigator
                                .popAndPushNamed(
                          context,
                          '/register',
                        ),
                        child: Text(
                          'Register here',
                          style: TextStyle(
                            color:
                                FB_LIGHT_PRIMARY,
                            fontSize:
                                ScreenUtil()
                                    .setSp(15),
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}