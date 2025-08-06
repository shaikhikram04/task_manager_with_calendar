import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/models/task_model.dart';
import 'package:task_manager_with_calendar/screens/task_detail_screen.dart';
import 'package:task_manager_with_calendar/state_management/calendar_provider.dart';
import 'package:task_manager_with_calendar/state_management/task_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';

class TaskList extends ConsumerWidget {
  const TaskList({super.key});

  void _showTaskDetails(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksForSelectedDate = ref.watch(selectedDateTasksProvider);

    Widget buildTaskCard(
      Task task,
    ) {
      return GestureDetector(
        onTap: () => _showTaskDetails(context, task),
        child: Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF3B82F6).withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                // Priority indicator
                Container(
                  width: 4,
                  height: 50,
                  decoration: BoxDecoration(
                    color: HelperFunction.getPriorityColor(task.priority),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: 16),
                // Task content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                          decoration: task.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                          SizedBox(width: 4),
                          Text(
                            task.time.format(context),
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          if (task.hasReminder) ...[
                            SizedBox(width: 12),
                            Icon(
                              Icons.notifications_active,
                              size: 14,
                              color: Color(0xFF3B82F6),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Completion checkbox
                GestureDetector(
                  onTap: () {
                    ref.read(tasksProvider.notifier).toggleTaskCompletion(task);
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: task.isCompleted ? Color(0xFF10B981) : Colors.transparent,
                      border: Border.all(
                        color: task.isCompleted ? Color(0xFF10B981) : Color(0xFFD1D5DB),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: task.isCompleted
                        ? Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: tasksForSelectedDate.length,
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) => buildTaskCard(tasksForSelectedDate[index]),
    );
  }
}
