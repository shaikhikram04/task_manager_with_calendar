import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_with_calendar/models/task_model.dart';
import 'package:task_manager_with_calendar/screens/add_task_screen.dart';
import 'package:task_manager_with_calendar/state_management/task_provider.dart';
import 'package:task_manager_with_calendar/utils/helper_function.dart';
import 'package:task_manager_with_calendar/utils/notification_helper.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final Task task;

  const TaskDetailScreen({required this.task, super.key});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> with SingleTickerProviderStateMixin {
  late Task currentTask;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    currentTask = widget.task;
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Task Details', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF3B82F6),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: Colors.white),
            onPressed: () => _showEditDialog(),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.white),
            onPressed: () => _showDeleteDialog(),
          ),
        ],
      ),
      backgroundColor: Color(0xFFF8FAFC),
      body: SlideTransition(
        position: _slideAnimation,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'task-${currentTask.id}',
                  child: _buildTaskCard(),
                ),
                SizedBox(height: 20),
                _buildTaskDetails(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF3B82F6).withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getPriorityColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentTask.priority.toString().split('.').last,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(currentTask.isCompleted ? Icons.check_circle : Icons.circle_outlined),
                color: currentTask.isCompleted ? Colors.green : Colors.grey,
                onPressed: () => _toggleTaskCompletion(),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            currentTask.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskDetails() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF3B82F6).withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(Icons.calendar_today, 'Date',
              '${currentTask.date.day} ${HelperFunction.getMonthName(currentTask.date.month)} ${currentTask.date.year}'),
          SizedBox(height: 16),
          _buildDetailRow(Icons.access_time, 'Time',
              '${currentTask.time.hour.toString().padLeft(2, '0')}:${currentTask.time.minute.toString().padLeft(2, '0')}'),
          if (currentTask.description.isNotEmpty) ...[
            SizedBox(height: 16),
            _buildDetailRow(Icons.description, 'Description', currentTask.description),
          ],
          SizedBox(height: 16),
          _buildDetailRow(
              Icons.notifications, 'Reminder', currentTask.hasReminder ? 'Enabled (15 minutes before)' : 'Disabled'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Color(0xFF3B82F6), size: 20),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _toggleTaskCompletion() async {
    // Create a new task with toggled completion status
    final updatedTask = currentTask.copyWith(isCompleted: !currentTask.isCompleted);

    // Start with visual feedback
    setState(() {
      currentTask = updatedTask;
    });

    // Add haptic feedback
    await HapticFeedback.mediumImpact();

    // Show snackbar with undo option
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          currentTask.isCompleted ? 'Task marked as completed' : 'Task marked as incomplete',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: currentTask.isCompleted ? Colors.green : Colors.grey[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            final revertedTask = currentTask.copyWith(isCompleted: !currentTask.isCompleted);
            ref.read(tasksProvider.notifier).updateTask(revertedTask);
            setState(() {
              currentTask = revertedTask;
            });
          },
        ),
      ),
    );

    // Update the task in the provider
    ref.read(tasksProvider.notifier).updateTask(updatedTask);
  }

  Color _getPriorityColor() {
    switch (currentTask.priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Task?'),
        content: Text('Would you like to edit this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _editTask(context);
            },
            child: Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task?'),
        content: Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(tasksProvider.notifier).removeTask(currentTask);
              // Cancel notification if it exists
              await NotificationHelper.cancelTaskReminder(currentTask);
              if (!context.mounted) return;
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail screen
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _editTask(BuildContext context) async {
    // Navigate to EditTaskScreen with the current task
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(
          selectedDate: currentTask.date, // Use task's date, not widget.selectedDate
          taskToEdit: currentTask,
        ),
      ),
    );

    // If task was updated, refresh the current task
    if (result != null && result is Task) {
      setState(() {
        currentTask = result;
      });
    }
  }
}
