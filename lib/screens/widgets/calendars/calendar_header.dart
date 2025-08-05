import 'package:flutter/material.dart';
import 'package:task_manager_with_calendar/state_management/calendar_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

class CalendarHeader extends StatelessWidget {
  const CalendarHeader({super.key, required this.calendarState, required this.onToggleView});

  final CalendarState calendarState;
  final VoidCallback onToggleView;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                HelperFunction.getMonthName(calendarState.visibleMonth.month),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              Text(
                calendarState.selectedDate.year.toString(),
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: onToggleView,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Color(0xFF3B82F6).withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    calendarState.isMonthView ? Icons.view_week : Icons.calendar_month,
                    color: Color(0xFF3B82F6),
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    calendarState.isMonthView ? 'Week' : 'Month',
                    style: TextStyle(
                      color: Color(0xFF3B82F6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
