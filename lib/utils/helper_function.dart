import 'package:flutter/material.dart';
import 'package:task_manager_with_calendar/models/task_model.dart';
import 'package:task_manager_with_calendar/utils/const.dart';

class HelperFunction {
  const HelperFunction._();

  static String getMonthName(int month) {
    return AppConstants.months[month];
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  static bool isSameMonth(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month;
  }

  static List<Task> getTasksForDate(DateTime date, List<Task> tasks) {
    return tasks.where((task) => HelperFunction.isSameDay(task.date, date)).toList();
  }

  static Color getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Color(0xFFEF4444);
      case TaskPriority.medium:
        return Color(0xFFF59E0B);
      case TaskPriority.low:
        return Color(0xFF10B981);
    }
  }

  static String getPriorityText(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  static IconData getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.priority_high_rounded;
      case TaskPriority.medium:
        return Icons.remove_rounded;
      case TaskPriority.low:
        return Icons.keyboard_arrow_down_rounded;
    }
  }
}
