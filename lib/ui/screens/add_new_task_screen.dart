import 'package:flutter/material.dart';
import 'package:taskmanager/data/services/api_caller.dart';
import 'package:taskmanager/ui/utils/urls.dart';
import 'package:taskmanager/ui/widget/background.dart';
import 'package:taskmanager/ui/widget/indicator.dart';
import 'package:taskmanager/ui/widget/snack_bar_msg.dart';
import 'package:taskmanager/ui/widget/tm_appbar.dart';

class AddNewTaskScreen extends StatefulWidget {
  const AddNewTaskScreen({super.key});

  @override
  State<AddNewTaskScreen> createState() => _AddNewTaskScreenState();
}

class _AddNewTaskScreenState extends State<AddNewTaskScreen> {
  final TextEditingController _titleTEController = TextEditingController();
  final TextEditingController _descriptionTEController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _addNewTaskInProgress = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TMAppBar(),
      body: ScreenBackground(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  Text(
                    'Add new task',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleTEController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(hintText: 'Title'),
                    validator: (String? value) {
                      if (value?.trim().isEmpty ?? true) {
                        return 'Enter your title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionTEController,
                    maxLines: 6,
                    decoration: InputDecoration(hintText: 'Description'),
                    validator: (String? value) {
                      if (value?.trim().isEmpty ?? true) {
                        return 'Enter your description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  // Change: Added SizedBox for a full-width button
                  SizedBox(
                    width: double.infinity,
                    child: Visibility(
                      visible: _addNewTaskInProgress == false,
                      replacement: CenteredProgressIndicator(),
                      child: FilledButton(
                        onPressed: _onTapAddButton,
                        child: Text('Add'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTapAddButton() {
    if (_formKey.currentState!.validate()) {
      _addNewTask();
    }
  }

  Future<void> _addNewTask() async {
    _addNewTaskInProgress = true;
    setState(() {});

    Map<String, dynamic> requestBody = {
      "title": _titleTEController.text.trim(),
      "description": _descriptionTEController.text.trim(),
      "status": "New", // Consider making "New" a constant
    };

    String? errorMessage;
    bool isSuccess = false;

    try {
      final ApiResponse response = await ApiCaller.postRequest(
        url: Urls.createTaskUrl,
        body: requestBody,
      );

      if (response.isSuccess) {
        isSuccess = true;
      } else {
        errorMessage = response.errorMessage;
      }
    } catch (e) {
      errorMessage = "An unexpected error occurred: ${e.toString()}";
    } finally {
      _addNewTaskInProgress = false;
      if (mounted) {
        setState(() {});
      }
    }
    if (!mounted) return;

    if (isSuccess) {
      _clearTextFields();
      showSnackBarMessage(context, 'New task has been added');
    } else {
      showSnackBarMessage(context, errorMessage ?? 'Failed to add task');
    }
    setState(() {});
  }

  void _clearTextFields() {
    _titleTEController.clear();
    _descriptionTEController.clear();
  }

  @override
  void dispose() {
    _titleTEController.dispose();
    _descriptionTEController.dispose();
    super.dispose();
  }
}
