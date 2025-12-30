import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todomobileapp/models/todo_model.dart';
import 'package:todomobileapp/providers/todo_provider.dart';
import 'package:provider/provider.dart';
import 'package:todomobileapp/widgets/task_detail_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('EEEE, MMMM d, y').format(DateTime.now());
    final todoProvider = Provider.of<TodoProvider>(context);

    final pendingTodos = todoProvider.pendingTodos;
    final completedTodos = todoProvider.completedTodos;

    return Scaffold(
      backgroundColor: Colors.white70,
      body: Stack(
        children: [
          // Background content
          Column(
            children: [
              // Header
              Container(
                height: 220,
                width: double.infinity,
                color: Theme.of(context).primaryColor,
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      formattedDate,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        'My Todo List',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(child: SizedBox()), // Empty space
            ],
          ),

          // Left circle border
          Positioned(
            left: -60,
            top: 40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [
                    Theme.of(context).colorScheme.secondary.withOpacity(0.6),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
              child: Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
          ),

          // Right circle border
          Positioned(
            right: -50,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Theme.of(context).colorScheme.secondary.withOpacity(0.6),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
          ),

          // Main content area - Single ScrollView for entire screen
          Positioned(
            left: 0,
            right: 0,
            top: 120,
            bottom: 0,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Active Tasks Section
                    if (pendingTodos.isNotEmpty) ...[
                      ..._buildTaskList(pendingTodos),
                      const SizedBox(height: 24),
                    ],

                    // Completed Tasks Section
                    if (completedTodos.isNotEmpty) ...[
                      _buildSectionHeader('Completed '),
                      const SizedBox(height: 16),
                      ..._buildTaskList(completedTodos),
                      const SizedBox(height: 24),
                    ],

                    // Empty State
                    if (pendingTodos.isEmpty && completedTodos.isEmpty) ...[
                      const SizedBox(height: 100),
                      _buildEmptyState(),
                    ],
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 05,
            left: 16,
            right: 16,

            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pushNamed(context, '/addNewTask');
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: const Text(
                  "Add New Task",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTaskList(List<TodoModel> todos) {
    return List.generate(todos.length, (index) {
      final todo = todos[index];
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: TaskDetailWidget(
          todo: todo,
          isFirst: index == 0,
          isLast: index == todos.length - 1,
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task, size: 80, color: Colors.grey),
          SizedBox(height: 20),
          Text(
            'No tasks yet!',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Add your first task to get started',
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
