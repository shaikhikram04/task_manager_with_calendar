import 'package:flutter/material.dart';

enum TaskPriority { low, medium, high }

class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime date;
  final TimeOfDay time;
  final bool isCompleted;
  final TaskPriority priority;
  final bool hasReminder;
  final DateTime createdAt;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.hasReminder,
    required this.createdAt,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'time': '\${time.hour}:\${time.minute}',
      'hasReminder': hasReminder ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'priority': priority.index,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    final timeParts = map['time'].split(':');
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: DateTime.parse(map['date']),
      time: TimeOfDay(hour: int.parse(timeParts[0]), minute: int.parse(timeParts[1])),
      hasReminder: map['hasReminder'] == 1,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? date,
    TimeOfDay? time,
    bool? isCompleted,
    TaskPriority? priority,
    bool? hasReminder,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      hasReminder: hasReminder ?? this.hasReminder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Task setCompletion(bool isCompleted) {
    if (isCompleted != this.isCompleted) {
      return copyWith(isCompleted: isCompleted);
    } else {
      return this;
    }
  }
}
