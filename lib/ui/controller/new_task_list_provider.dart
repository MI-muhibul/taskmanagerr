// Add this import for UnmodifiableListView
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:taskmanager/data/model/task_model.dart';
import 'package:taskmanager/data/services/api_caller.dart';
import 'package:taskmanager/ui/utils/urls.dart';

class NewTaskListProvider extends ChangeNotifier {
  bool _getNewTasksInProgress = false;
  String? _errorMessage;
  List<TaskModel> _newTaskList = [];

  bool get getNewTasksProgress => _getNewTasksInProgress;
  String? get errorMessage => _errorMessage;

  // Change: Return an UnmodifiableListView to protect your state
  List<TaskModel> get newTaskList => UnmodifiableListView(_newTaskList);

  Future<bool> getNewTasks() async {
    bool isSuccess = false;
    _getNewTasksInProgress = true;

    // Change: Clear any previous error message on a new attempt
    _errorMessage = null;
    notifyListeners();

    try {
      final ApiResponse response = await ApiCaller.getRequest(
        url: Urls.newTaskListUrl,
      );

      if (response.isSuccess) {
        // Change: Use .map() for more idiomatic Dart parsing
        // Assume response.responseData['data'] is List<dynamic>
        final List<dynamic> jsonDataList = response.responseData['data'];

        _newTaskList = jsonDataList
            .map((json) => TaskModel.fromJson(json as Map<String, dynamic>))
            .toList();

        isSuccess = true;
      } else {
        _errorMessage = response.errorMessage;
      }
    } catch (e) {
      // Change: Catch all exceptions, from network errors to parsing errors
      _errorMessage = "An unexpected error occurred: ${e.toString()}";
      isSuccess = false;
    } finally {
      // Change: Use 'finally' to ensure this always runs
      _getNewTasksInProgress = false;
      notifyListeners();
    }

    return isSuccess;
  }
}
