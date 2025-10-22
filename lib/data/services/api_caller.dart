// file: ApiCaller.dart

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart';
import 'package:logger/logger.dart';
import 'package:taskmanager/app.dart';
import 'package:taskmanager/ui/controller/auth_controller.dart';
import 'package:taskmanager/ui/screens/loginpage.dart';

class ApiCaller {
  static final Logger _logger = Logger();

  static Future<ApiResponse> getRequest({required String url}) async {
    try {
      Uri uri = Uri.parse(url);

      _logRequest(url);
      Response response = await get(
        uri,
        headers: {'token': AuthController.accessToken ?? ''},
      );
      _logResponse(url, response);

      final int statusCode = response.statusCode;

      if (statusCode == 200) {
        // SUCCESS
        final decodedData = jsonDecode(response.body);
        return ApiResponse(
          isSuccess: true,
          responseCode: statusCode,
          responseData: decodedData,
        );
      } else if (statusCode == 401) {
        await _moveToLogin();
        return ApiResponse(
          isSuccess: false,
          responseCode: statusCode,
          errorMessage: 'Un-authorize',
          responseData: null,
        );
      } else {
        // FIX: Implement safe JSON decoding for failure paths
        dynamic decodedData = response.body.isNotEmpty ? response.body : null;
        String? errorMsg = 'An API error occurred.';

        try {
          if (response.body.isNotEmpty) {
            decodedData = jsonDecode(response.body);
            // FIX: Safely extract 'data' or 'message' from decoded JSON
            errorMsg =
                decodedData['data'] ?? decodedData['message'] ?? 'API Error.';
          }
        } on FormatException {
          // If parsing fails, use the raw body string as the error
          errorMsg = response.body.isNotEmpty
              ? response.body
              : 'Server returned an invalid response.';
        } catch (e) {
          // Catch any other exceptions during extraction
          errorMsg = e.toString();
        }

        return ApiResponse(
          isSuccess: false,
          responseCode: statusCode,
          responseData: decodedData,
          errorMessage: errorMsg,
        );
      }
    } on Exception catch (e) {
      return ApiResponse(
        isSuccess: false,
        responseCode: -1,
        responseData: null,
        errorMessage: e.toString(),
      );
    }
  }

  static Future<ApiResponse> postRequest({
    required String url,
    Map<String, dynamic>? body,
  }) async {
    try {
      Uri uri = Uri.parse(url);

      _logRequest(url, body: body);
      Response response = await post(
        uri,
        headers: {
          'content-type': 'application/json',
          'token': AuthController.accessToken ?? '',
        },
        body: jsonEncode(body),
      );
      _logResponse(url, response);

      final int statusCode = response.statusCode;

      if (statusCode == 200 || statusCode == 201) {
        // SUCCESS
        final decodedData = jsonDecode(response.body);
        return ApiResponse(
          isSuccess: true,
          responseCode: statusCode,
          responseData: decodedData,
        );
      } else if (statusCode == 401) {
        await _moveToLogin();
        return ApiResponse(
          isSuccess: false,
          responseCode: statusCode,
          errorMessage: 'Un-authorize',
          responseData: null,
        );
      } else {
        // FIX: Implement safe JSON decoding for failure paths
        dynamic decodedData = response.body.isNotEmpty ? response.body : null;
        String? errorMsg = 'An API error occurred.';

        try {
          if (response.body.isNotEmpty) {
            decodedData = jsonDecode(response.body);
            // FIX: Safely extract 'data' or 'message' from decoded JSON
            errorMsg =
                decodedData['data'] ?? decodedData['message'] ?? 'API Error.';
          }
        } on FormatException {
          // If parsing fails, use the raw body string as the error
          errorMsg = response.body.isNotEmpty
              ? response.body
              : 'Server returned an invalid response.';
        } catch (e) {
          // Catch any other exceptions during extraction
          errorMsg = e.toString();
        }

        return ApiResponse(
          isSuccess: false,
          responseCode: statusCode,
          responseData: decodedData,
          errorMessage: errorMsg,
        );
      }
    } on Exception catch (e) {
      return ApiResponse(
        isSuccess: false,
        responseCode: -1,
        responseData: null,
        errorMessage: e.toString(),
      );
    }
  }

  static void _logRequest(String url, {Map<String, dynamic>? body}) {
    // FIX: Ensure body is serialized or explicitly 'null' string
    final String bodyString = body == null ? 'null' : jsonEncode(body);

    _logger.i(
      'URL => $url\n'
      'Request Body: $bodyString',
    );
  }

  static void _logResponse(String url, Response response) {
    _logger.i(
      'URL => $url\n'
      'Status Code: ${response.statusCode}\n'
      'Body: ${response.body}',
    );
  }

  static Future<void> _moveToLogin() async {
    await AuthController.clearUserData();
    // Assuming 'TaskManagerApp.navigator' is a GlobalKey<NavigatorState> instance,
    // and LoginScreen has a static 'name' route.
    Navigator.pushNamedAndRemoveUntil(
      TaskManagerApp.navigator.currentContext!,
      LoginScreen.name,
      (predicate) => false,
    );
  }
}

class ApiResponse {
  final bool isSuccess;
  final int responseCode;
  final dynamic responseData;
  final String? errorMessage;

  ApiResponse({
    required this.isSuccess,
    required this.responseCode,
    required this.responseData,
    this.errorMessage = 'Something went wrong',
  });
}
