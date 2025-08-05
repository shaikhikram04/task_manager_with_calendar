import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/screens/add_task_screen.dart';
import 'package:task_manager_with_calendar/screens/widgets/calendars/calendar_header.dart';
import 'package:task_manager_with_calendar/screens/widgets/calendars/calendar_month_view.dart';
import 'package:task_manager_with_calendar/screens/widgets/calendars/calendar_week_view.dart';
import 'package:task_manager_with_calendar/screens/widgets/tasks/task_empty_state.dart';
import 'package:task_manager_with_calendar/screens/widgets/tasks/task_list.dart';
import 'package:task_manager_with_calendar/state_management/calendar_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime selectedDate = DateTime.now();
  bool isMonthView = false;

  CalendarState get calendarState => ref.watch(calendarProvider);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TaskNest', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Color(0xFF3B82F6),
      ),
      backgroundColor: Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildCalendarSection(),
            _buildTasksSection(),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildHeader() {
    final calendarState = ref.watch(calendarProvider);
    final pendingTasksCount = ref.watch(pendingTasksCountProvider);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 20, 24, 16),
      decoration: BoxDecoration(
        color: Color(0xFF3B82F6),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getGreeting(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "You have $pendingTasksCount tasks for ${_isToday(calendarState.selectedDate) ? 'today' : _formatDate(calendarState.selectedDate)}",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha:0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarSection() {
    return Container(
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF3B82F6).withValues(alpha:0.1),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          CalendarHeader(
            calendarState: calendarState,
            onToggleView: () => ref.read(calendarProvider.notifier).toggleView(),
          ),
          if (!calendarState.isMonthView) CalendarWeekView() else CalendarMonthView(),
        ],
      ),
    );
  }

  Widget _buildTasksSection() {
    final calendarState = ref.watch(calendarProvider);
    final tasksForSelectedDate = ref.watch(selectedDateTasksProvider);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      // Add this height constraint
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isToday(calendarState.selectedDate)
                    ? "Today's Tasks"
                    : "Tasks for ${_formatDate(calendarState.selectedDate)}",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              if (tasksForSelectedDate.isEmpty)
                GestureDetector(
                  onTap: () => _showAddTaskDialog(calendarState.selectedDate),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFF3B82F6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Add Task',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16),
          // Wrap ListView.builder with Expanded
          tasksForSelectedDate.isEmpty ? TaskEmptyState() : TaskList()
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF3B82F6).withValues(alpha:0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showAddTaskDialog(ref.read(calendarProvider).selectedDate),
          child: Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }

  // Helper methods
  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning! ☀️';
    if (hour < 17) return 'Good Afternoon! 🌤️';
    return 'Good Evening! 🌙';
  }

  bool _isToday(DateTime date) {
    DateTime now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${HelperFunction.getMonthName(date.month)}';
  }

  void _showAddTaskDialog(DateTime selectedDate) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(selectedDate: selectedDate),
      ),
    );
  }
}
