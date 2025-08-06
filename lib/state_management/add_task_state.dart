import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/database/task_database.dart';
import 'package:task_manager_with_calendar/models/task_model.dart';
import 'package:task_manager_with_calendar/state_management/task_provider.dart';

// State class for Add Task
class AddTaskState {
  final String title;
  final String description;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final TaskPriority priority;
  final bool hasReminder;
  final bool isValid;

  AddTaskState({
    this.title = '',
    this.description = '',
    required this.selectedDate,
    required this.selectedTime,
    this.priority = TaskPriority.medium,
    this.hasReminder = false,
    this.isValid = false,
  });

  AddTaskState copyWith({
    String? title,
    String? description,
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
    TaskPriority? priority,
    bool? hasReminder,
    bool? isValid,
  }) {
    return AddTaskState(
      title: title ?? this.title,
      description: description ?? this.description,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime: selectedTime ?? this.selectedTime,
      priority: priority ?? this.priority,
      hasReminder: hasReminder ?? this.hasReminder,
      isValid: isValid ?? this.isValid,
    );
  }
}

// Notifier class for Add Task
class AddTaskNotifier extends StateNotifier<AddTaskState> {
  AddTaskNotifier(DateTime initialDate, this.ref)
      : super(AddTaskState(
          selectedDate: initialDate,
          selectedTime: TimeOfDay.now(),
        ));

  // Store the task in the database
  final db = TaskDatabase();
  final Ref ref;

  void updateTitle(String title) {
    state = state.copyWith(
      title: title,
      isValid: _validateForm(title: title),
    );
  }

  void updateDescription(String description) {
    state = state.copyWith(
      description: description,
      isValid: _validateForm(description: description),
    );
  }

  void updateDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void updateTime(TimeOfDay time) {
    state = state.copyWith(selectedTime: time);
  }

  void updatePriority(TaskPriority priority) {
    state = state.copyWith(priority: priority);
  }

  void updateHasReminder(bool hasRemainder) {
    state = state.copyWith(hasReminder: hasRemainder);
  }

  void toggleReminder() {
    state = state.copyWith(hasReminder: !state.hasReminder);
  }

  bool _validateForm({String? title, String? description}) {
    final currentTitle = title ?? state.title;
    final currentDescription = description ?? state.description;
    return currentTitle.trim().isNotEmpty && currentDescription.trim().isNotEmpty;
  }

  Future<Task> createTask() async {
    final task = Task(
      title: state.title,
      description: state.description,
      date: state.selectedDate,
      time: state.selectedTime,
      priority: state.priority,
      hasReminder: state.hasReminder,
      createdAt: DateTime.now(),
    );

    ref.read(tasksProvider.notifier).addTask(task);

    return task;
  }
}

// Providers
final addTaskProvider = StateNotifierProvider.family<AddTaskNotifier, AddTaskState, DateTime>(
  (ref, initialDate) => AddTaskNotifier(initialDate, ref),
);

// Form validation provider
final isFormValidProvider = Provider.family<bool, DateTime>((ref, initialDate) {
  final addTaskState = ref.watch(addTaskProvider(initialDate));
  return addTaskState.isValid;
});
