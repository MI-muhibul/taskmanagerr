// file: AuthController.dart

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskmanager/data/model/user_model.dart';

class AuthController {
  static const String _accessTokenKey = 'token';
  static const String _userModelKey = 'user-data';

  static String? accessToken;
  static UserModel? userModel;

  static Future<void> saveUserData(UserModel model, String token) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(_accessTokenKey, token);
    await sharedPreferences.setString(
      _userModelKey,
      jsonEncode(model.toJson()),
    );
    accessToken = token;
    userModel = model;
  }

  static Future<void> updateUserData(UserModel model) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(
      _userModelKey,
      jsonEncode(model.toJson()),
    );
    userModel = model;
  }

  static Future<void> getUserData() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString(_accessTokenKey);

    if (token != null) {
      String? userData = sharedPreferences.getString(_userModelKey);

      // FIX: Added null check for userData to prevent crash
      if (userData != null) {
        userModel = UserModel.fromJson(jsonDecode(userData));
        accessToken = token;
      } else {
        // If token exists but user data doesn't, clear everything for safety
        await clearUserData();
      }
    } else {
      // Ensure static variables are null if no token is found
      accessToken = null;
      userModel = null;
    }
  }

  static Future<bool> isUserAlreadyLoggedIn() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString(_accessTokenKey);
    return token != null;
  }

  static Future<void> clearUserData() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    // This clears all data and is used for logging out.
    await sharedPreferences.clear();

    // Explicitly reset static variables upon clearing data
    accessToken = null;
    userModel = null;
  }
}
