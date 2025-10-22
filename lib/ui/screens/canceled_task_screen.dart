import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:taskmanager/data/model/task_model.dart';
import 'package:taskmanager/data/services/api_caller.dart';
import 'package:taskmanager/ui/utils/urls.dart';

class CanceledTaskListProvider extends ChangeNotifier {
  bool _getTasksInProgress = false;
  String? _errorMessage;
  List<TaskModel> _canceledTaskList = [];

  bool get getTasksInProgress => _getTasksInProgress;
  String? get errorMessage => _errorMessage;
  List<TaskModel> get canceledTaskList =>
      UnmodifiableListView(_canceledTaskList);

  Future<bool> getCanceledTasks() async {
    bool isSuccess = false;
    _getTasksInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ApiResponse response = await ApiCaller.getRequest(
        url: Urls.canceledTaskListUrl, // e.g., 'getListTaskByStatus/Canceled'
      );

      if (response.isSuccess) {
        final List<dynamic> jsonDataList = response.responseData['data'];
        _canceledTaskList = jsonDataList
            .map((json) => TaskModel.fromJson(json as Map<String, dynamic>))
            .toList();
        isSuccess = true;
      } else {
        _errorMessage = response.errorMessage;
      }
    } catch (e) {
      _errorMessage = "An unexpected error occurred: ${e.toString()}";
      isSuccess = false;
    } finally {
      _getTasksInProgress = false;
      notifyListeners();
    }

    return isSuccess;
  }
}
