import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/database/task_database.dart';
import 'package:task_manager_with_calendar/models/task_model.dart';
import 'package:task_manager_with_calendar/utils/notification_helper.dart';

class TasksNotifier extends StateNotifier<List<Task>> {
  final TaskDatabase _database = TaskDatabase();

  TasksNotifier() : super([]) {
    // Initialize tasks from database
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _database.getTasksByDate(DateTime.now());
      state = tasks;
    } catch (e) {
      print('Error loading tasks: $e');
      state = [];
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await _database.insertTask(task);
      // Schedule notification for the new task
      await NotificationHelper.scheduleTaskReminder(task);
      await _loadTasks(); // Reload tasks from database
    } catch (e) {
      print('Error adding task: $e');
    }
  }

  Future<void> updateTask(Task updatedTask) async {
    try {
      await _database.updateTask(updatedTask);
      // Update notification for the task
      await NotificationHelper.updateTaskReminder(updatedTask);
      await _loadTasks(); // Reload tasks from database
    } catch (e) {
      print('Error updating task: $e');
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    final updatedTask = task.setCompletion(!task.isCompleted);
    await updateTask(updatedTask);
  }

  Future<void> removeTask(Task task) async {
    try {
      await _database.deleteTask(task.createdAt);
      // Cancel notification for the removed task
      await NotificationHelper.cancelTaskReminder(task);
      await _loadTasks(); // Reload tasks from database
    } catch (e) {
      print('Error removing task: $e');
    }
  }

  Future<List<Task>> getTasksForDate(DateTime date) async {
    try {
      final tasks = await _database.getTasksByDate(date);
      state = tasks; // Update the state with tasks for the selected date
      return tasks;
    } catch (e) {
      print('Error getting tasks for date: $e');
      return [];
    }
  }
}

// AutoDispose provider to ensure we get fresh data when needed
final tasksProvider = StateNotifierProvider.autoDispose<TasksNotifier, List<Task>>((ref) {
  return TasksNotifier();
});
