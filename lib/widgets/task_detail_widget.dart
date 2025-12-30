import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todomobileapp/models/todo_model.dart';
import 'package:todomobileapp/providers/todo_provider.dart';

class TaskDetailWidget extends StatefulWidget {
  final TodoModel todo;
  final bool isFirst;
  final bool isLast;

  const TaskDetailWidget({
    required this.todo,
    required this.isFirst,
    required this.isLast,
    super.key,
  });

  @override
  State<TaskDetailWidget> createState() => _TaskDetailWidgetState();
}

class _TaskDetailWidgetState extends State<TaskDetailWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final todoProvider = Provider.of<TodoProvider>(context, listen: false);

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: widget.isFirst ? const Radius.circular(16) : Radius.zero,
            topRight: widget.isFirst ? const Radius.circular(16) : Radius.zero,
            bottomLeft: widget.isLast ? const Radius.circular(16) : Radius.zero,
            bottomRight: widget.isLast
                ? const Radius.circular(16)
                : Radius.zero,
          ),
          border: Border.all(color: Colors.grey[300]!, width: 0.5),
          boxShadow: _isExpanded
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Main content row
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: _getCategoryColor(widget.todo.category),
                    child: Icon(
                      _getCategoryIcon(widget.todo.category),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.todo.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          decoration: widget.todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: widget.todo.isCompleted
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.todo.time,
                        style: TextStyle(
                          fontSize: 14,
                          color: widget.todo.isCompleted
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(
                            widget.todo.category,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getCategoryIcon(widget.todo.category),
                              size: 14,
                              color: _getCategoryColor(widget.todo.category),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _getCategoryDisplayName(widget.todo.category),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getCategoryColor(widget.todo.category),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  children: [
                    IconButton(
                      icon: Icon(
                        widget.todo.isCompleted
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: Theme.of(context).primaryColor,
                        size: 30,
                      ),
                      onPressed: () async {
                        try {
                          await todoProvider.toggleTodoStatus(widget.todo.id);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error updating task: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    ),
                    // Expand/collapse indicator
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),

            // Expanded details section
            if (_isExpanded) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.grey, height: 1),
              const SizedBox(height: 16),

              // Task Notes
              if (widget.todo.notes.isNotEmpty) ...[
                _buildDetailRow(
                  icon: Icons.notes,
                  title: 'Notes',
                  content: widget.todo.notes,
                ),
                const SizedBox(height: 12),
              ],

              // Task Status
              _buildDetailRow(
                icon: Icons.info,
                title: 'Status',
                content: widget.todo.isCompleted ? 'Completed' : 'Pending',
                statusColor: widget.todo.isCompleted
                    ? Colors.green
                    : Colors.orange,
              ),
              const SizedBox(height: 12),

              // Task ID (for reference)
              _buildDetailRow(
                icon: Icons.fingerprint,
                title: 'Task ID',
                content:
                    widget.todo.id.substring(0, 8) +
                    '...', // Show first 8 chars
              ),
              const SizedBox(height: 8),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit'),
                      onPressed: () {
                        // TODO: Implement edit functionality
                        _showEditDialog(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _getCategoryColor(
                          widget.todo.category,
                        ),
                        side: BorderSide(
                          color: _getCategoryColor(widget.todo.category),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Delete'),
                      onPressed: () {
                        _showDeleteDialog(context, todoProvider);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String content,
    Color? statusColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: TextStyle(
                  fontSize: 14,
                  color: statusColor ?? Colors.black87,
                  fontWeight: statusColor != null
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context, TodoProvider todoProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${widget.todo.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await todoProvider.deleteTodo(widget.todo.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${widget.todo.title}" deleted'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error deleting task: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    // TODO: Implement edit dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit functionality coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'study':
        return const Color.fromARGB(255, 103, 178, 240);
      case 'achievement':
        return const Color.fromARGB(255, 90, 236, 94);
      case 'event':
        return const Color.fromARGB(255, 230, 172, 86);
      case 'work':
        return const Color.fromARGB(255, 211, 90, 233);
      case 'notes':
        return const Color.fromARGB(255, 90, 235, 220);
      default:
        return const Color.fromARGB(255, 126, 88, 231);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'study':
        return Icons.lightbulb;
      case 'achievement':
        return Icons.flag;
      case 'event':
        return Icons.calendar_today;
      case 'work':
        return Icons.computer;
      case 'notes':
        return Icons.description;
      default:
        return Icons.task_alt;
    }
  }

  String _getCategoryDisplayName(String category) {
    switch (category.toLowerCase()) {
      case 'study':
        return 'Study';
      case 'achievement':
        return 'Achievement';
      case 'event':
        return 'Event';
      case 'work':
        return 'Work';
      case 'notes':
        return 'Notes';
      default:
        return category;
    }
  }
}
