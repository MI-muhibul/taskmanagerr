// file: LoginProvider.dart

import 'package:flutter/foundation.dart';
import 'package:taskmanager/data/model/user_model.dart';
import 'package:taskmanager/data/services/api_caller.dart';
import 'package:taskmanager/ui/controller/auth_controller.dart';
import 'package:taskmanager/ui/utils/urls.dart';

class LoginProvider extends ChangeNotifier {
  bool _loginInProgress = false;

  String? _errorMessage;

  bool get loginInProgress => _loginInProgress;

  String? get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    bool isSuccess = false;

    _loginInProgress = true;
    notifyListeners();

    Map<String, dynamic> requestBody = {"email": email, "password": password};

    final ApiResponse response = await ApiCaller.postRequest(
      url: Urls.loginUrl,
      body: requestBody,
    );

    // Check for both HTTP success (from ApiCaller) AND application-level success (from response body)
    if (response.isSuccess && response.responseData['status'] == 'success') {
      UserModel model = UserModel.fromJson(response.responseData['data']);
      String token = response.responseData['token'];

      // Persist data locally
      await AuthController.saveUserData(model, token);

      _errorMessage = null;
      isSuccess = true;
    } else {
      // Capture the error message provided by the ApiCaller
      _errorMessage = response.errorMessage;
    }

    _loginInProgress = false;
    notifyListeners();

    return isSuccess;
  }
}
