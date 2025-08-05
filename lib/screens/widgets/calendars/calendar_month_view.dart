import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/state_management/calendar_provider.dart';
import 'package:task_manager_with_calendar/state_management/task_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

class CalendarMonthView extends ConsumerWidget {
  const CalendarMonthView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);
    final tasks = ref.watch(tasksProvider);

    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Days of week header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map((day) => Container(
                      width: 35,
                      height: 35,
                      alignment: Alignment.center,
                      child: Text(
                        day,
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          ),
          SizedBox(height: 10),
          // Calendar grid
          ...List.generate(6, (weekIndex) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (dayIndex) {
                  int day = weekIndex * 7 + dayIndex - 5; // Adjust for month start
                  if (day < 1 || day > 31) return SizedBox(width: 35, height: 35);

                  DateTime currentDay =
                      DateTime(calendarState.selectedDate.year, calendarState.selectedDate.month, day);
                  bool isToday = HelperFunction.isSameDay(currentDay, DateTime.now());
                  bool isSelected = HelperFunction.isSameDay(currentDay, calendarState.selectedDate);

                  return GestureDetector(
                    onTap: () => ref.read(calendarProvider.notifier).selectDate(currentDay),
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Color(0xFF3B82F6)
                            : isToday
                                ? Color(0xFF3B82F6).withValues(alpha: 0.1)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            day.toString(),
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : isToday
                                      ? Color(0xFF3B82F6)
                                      : Color(0xFF1E293B),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (HelperFunction.getTasksForDate(currentDay, tasks).isNotEmpty)
                            Container(
                              width: 4,
                              height: 4,
                              margin: EdgeInsets.only(top: 1),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : Color(0xFF3B82F6),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}
