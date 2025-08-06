import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/state_management/calendar_provider.dart';
import 'package:task_manager_with_calendar/state_management/task_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

class CalendarMonthView extends ConsumerWidget {
  const CalendarMonthView({super.key});

  String _getMonthName(int month) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);
    final tasks = ref.watch(tasksProvider);

    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Month navigation header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: Color(0xFF3B82F6)),
                onPressed: () {
                  final newMonth = DateTime(
                    calendarState.visibleMonth.year,
                    calendarState.visibleMonth.month - 1,
                    1,
                  );
                  ref.read(calendarProvider.notifier).updateVisibleMonth(newMonth);
                },
              ),
              Text(
                '${_getMonthName(calendarState.visibleMonth.month)} ${calendarState.visibleMonth.year}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: Color(0xFF3B82F6)),
                onPressed: () {
                  final newMonth = DateTime(
                    calendarState.visibleMonth.year,
                    calendarState.visibleMonth.month + 1,
                    1,
                  );
                  ref.read(calendarProvider.notifier).updateVisibleMonth(newMonth);
                },
              ),
            ],
          ),
          SizedBox(height: 20),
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
                  // Calculate first day of the month and total days
                  final firstDayOfMonth =
                      DateTime(calendarState.visibleMonth.year, calendarState.visibleMonth.month, 1);
                  final daysInMonth =
                      DateTime(calendarState.visibleMonth.year, calendarState.visibleMonth.month + 1, 0).day;

                  // Calculate day offset (0 = Sunday, 1 = Monday, etc.)
                  final firstWeekdayOfMonth = firstDayOfMonth.weekday % 7;

                  // Calculate the day number for the current grid position
                  final day = weekIndex * 7 + dayIndex - firstWeekdayOfMonth;

                  // Show empty space for days outside current month
                  if (day < 1 || day > daysInMonth) return SizedBox(width: 35, height: 35);

                  DateTime currentDay =
                      DateTime(calendarState.visibleMonth.year, calendarState.visibleMonth.month, day);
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
