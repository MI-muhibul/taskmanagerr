import 'dart:collection';

import 'package:flutter/cupertino.dart';
import 'package:taskmanager/data/model/task_model.dart';
import 'package:taskmanager/data/services/api_caller.dart';
import 'package:taskmanager/ui/utils/urls.dart';

class CompleteTaskListProvider extends ChangeNotifier {
  bool _getTasksInProgress = false;
  String? _errorMessage;
  List<TaskModel> _completeTaskList = [];

  bool get getTasksInProgress => _getTasksInProgress;
  String? get errorMessage => _errorMessage;
  List<TaskModel> get completeTaskList =>
      UnmodifiableListView(_completeTaskList);

  Future<bool> getCompleteTasks() async {
    bool isSuccess = false;
    _getTasksInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // --- IMPORTANT ---
      // Make sure this URL is correct for completed tasks
      final ApiResponse response = await ApiCaller.getRequest(
        url: Urls.completeTaskListUrl, // e.g., 'getListTaskByStatus/Completed'
      );

      if (response.isSuccess) {
        final List<dynamic> jsonDataList = response.responseData['data'];
        _completeTaskList = jsonDataList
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
