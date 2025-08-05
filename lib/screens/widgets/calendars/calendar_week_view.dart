import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/state_management/calendar_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

import '../../../state_management/task_provider.dart';

class CalendarWeekView extends ConsumerWidget {
  const CalendarWeekView({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);
    final tasks = ref.watch(tasksProvider);

    return SizedBox(
      height: 80,
      child: PageView.builder(
        controller: ref.read(calendarProvider.notifier).weekController,
        onPageChanged: (index) {
          DateTime weekStart = DateTime.now().add(Duration(days: (index - 52) * 7));
          weekStart = weekStart.subtract(Duration(days: weekStart.weekday % 7));
          ref.read(calendarProvider.notifier).updateWeek(weekStart);
        },
        itemBuilder: (context, index) {
          DateTime weekStart = DateTime.now().add(Duration(days: (index - 52) * 7));
          weekStart = weekStart.subtract(Duration(days: weekStart.weekday % 7));

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(7, (dayIndex) {
              DateTime day = weekStart.add(Duration(days: dayIndex));
              bool isSelected = HelperFunction.isSameDay(day, calendarState.selectedDate);
              bool isToday = HelperFunction.isSameDay(day, DateTime.now());

              return GestureDetector(
                onTap: () => ref.read(calendarProvider.notifier).selectDate(day),
                child: Container(
                  width: 45,
                  height: 60,
                  margin: EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Color(0xFF3B82F6)
                        : isToday
                            ? Color(0xFF3B82F6).withValues(alpha: 0.1)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        ['S', 'M', 'T', 'W', 'T', 'F', 'S'][day.weekday % 7],
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        day.day.toString(),
                        style: TextStyle(
                          fontSize: 16,
                          color: isSelected
                              ? Colors.white
                              : isToday
                                  ? Color(0xFF3B82F6)
                                  : Color(0xFF1E293B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (HelperFunction.getTasksForDate(day, tasks).isNotEmpty)
                        Container(
                          width: 6,
                          height: 6,
                          margin: EdgeInsets.only(top: 2),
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
          );
        },
      ),
    );
  }
}
