import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/models/task_model.dart';
import 'package:task_manager_with_calendar/state_management/task_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

class CalendarState {
  final DateTime selectedDate;
  final bool isMonthView;
  final DateTime visibleMonth;

  CalendarState({
    required this.selectedDate,
    required this.isMonthView,
    required this.visibleMonth,
  });

  CalendarState copyWith({
    DateTime? selectedDate,
    bool? isMonthView,
    DateTime? visibleMonth,
  }) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      isMonthView: isMonthView ?? this.isMonthView,
      visibleMonth: visibleMonth ?? this.visibleMonth,
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  CalendarNotifier(this.ref)
      : super(CalendarState(
          selectedDate: DateTime.now(),
          isMonthView: false,
          visibleMonth: DateTime.now(),
        ));

  final Ref ref;

  final PageController weekController = PageController(initialPage: 52);

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date, visibleMonth: date);
    ref.read(tasksProvider.notifier).getTasksForDate(date);
  }

  void toggleView() {
    state = state.copyWith(isMonthView: !state.isMonthView);
  }

  void updateVisibleMonth(DateTime month) {
    state = state.copyWith(visibleMonth: DateTime(month.year, month.month, 1));
  }

  void setMonthView(bool isMonth) {
    state = state.copyWith(isMonthView: isMonth);
  }

  void updateWeek(DateTime weekStart) {
    // Update the selected date to be in the new week
    if (!HelperFunction.isSameDay(state.selectedDate, weekStart)) {
      state = state.copyWith(visibleMonth: weekStart);
    }
  }

  @override
  void dispose() {
    weekController.dispose();
    super.dispose();
  }
}

final calendarProvider = StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier(ref);
});

final selectedDateTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider);
  final selectedDate = ref.watch(calendarProvider).selectedDate;

  return tasks.where((task) {
    return task.date.year == selectedDate.year &&
        task.date.month == selectedDate.month &&
        task.date.day == selectedDate.day;
  }).toList();
});

final pendingTasksCountProvider = Provider<int>((ref) {
  final selectedTasks = ref.watch(selectedDateTasksProvider);
  return selectedTasks.where((task) => !task.isCompleted).length;
});
