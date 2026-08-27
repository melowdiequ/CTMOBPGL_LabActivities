import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../models/user.dart';

class UserService {
  static const String _loggedInKey = 'loggedIn';
  static const String _userIdKey = 'userId';
  static const String _usernameKey = 'username';
  static const String _emailKey = 'email';
  static const String _firstNameKey = 'firstName';
  static const String _lastNameKey = 'lastName';
  static const String _genderKey = 'gender';
  static const String _imageKey = 'image';
  static const String _accessTokenKey =
      'accessToken';
  static const String _refreshTokenKey =
      'refreshToken';

  Future<User> login({
    required String username,
    required String password,
  }) async {
    final Uri uri =
        Uri.parse('$host/auth/login');

    final http.Response response =
        await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username.trim(),
        'password': password,
        'expiresInMins': 30,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final User user =
          User.fromJson(data);

      await _saveUser(user);

      return user;
    }

    String errorMessage =
        'Login failed. Please check your credentials.';

    try {
      final Map<String, dynamic> errorData =
          jsonDecode(response.body);

      if (errorData['message'] != null) {
        errorMessage =
            errorData['message'].toString();
      }
    } catch (_) {}

    throw Exception(errorMessage);
  }

  Future<void> _saveUser(User user) async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      _loggedInKey,
      true,
    );
    await preferences.setInt(
      _userIdKey,
      user.id,
    );
    await preferences.setString(
      _usernameKey,
      user.username,
    );
    await preferences.setString(
      _emailKey,
      user.email,
    );
    await preferences.setString(
      _firstNameKey,
      user.firstName,
    );
    await preferences.setString(
      _lastNameKey,
      user.lastName,
    );
    await preferences.setString(
      _genderKey,
      user.gender,
    );
    await preferences.setString(
      _imageKey,
      user.image,
    );
    await preferences.setString(
      _accessTokenKey,
      user.accessToken,
    );
    await preferences.setString(
      _refreshTokenKey,
      user.refreshToken,
    );
  }

  Future<bool> isLoggedIn() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    return preferences.getBool(
          _loggedInKey,
        ) ??
        false;
  }

  Future<User?> getSavedUser() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    final bool loggedIn =
        preferences.getBool(
              _loggedInKey,
            ) ??
            false;

    if (!loggedIn) {
      return null;
    }

    return User(
      id: preferences.getInt(
            _userIdKey,
          ) ??
          0,
      username:
          preferences.getString(
                _usernameKey,
              ) ??
              '',
      email:
          preferences.getString(
                _emailKey,
              ) ??
              '',
      firstName:
          preferences.getString(
                _firstNameKey,
              ) ??
              '',
      lastName:
          preferences.getString(
                _lastNameKey,
              ) ??
              '',
      gender:
          preferences.getString(
                _genderKey,
              ) ??
              '',
      image:
          preferences.getString(
                _imageKey,
              ) ??
              '',
      accessToken:
          preferences.getString(
                _accessTokenKey,
              ) ??
              '',
      refreshToken:
          preferences.getString(
                _refreshTokenKey,
              ) ??
              '',
    );
  }

  Future<void> logout() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.remove(_loggedInKey);
    await preferences.remove(_userIdKey);
    await preferences.remove(_usernameKey);
    await preferences.remove(_emailKey);
    await preferences.remove(_firstNameKey);
    await preferences.remove(_lastNameKey);
    await preferences.remove(_genderKey);
    await preferences.remove(_imageKey);
    await preferences.remove(_accessTokenKey);
    await preferences.remove(_refreshTokenKey);
  }
}