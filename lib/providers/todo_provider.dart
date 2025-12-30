import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todomobileapp/services/notifcation_service.dart';
import '../models/todo_model.dart';

class TodoProvider with ChangeNotifier {
  List<TodoModel> _todos = [];
  static const String _todosKey = 'todos';

  TodoProvider() {
    _loadTodos();
  }

  /// Getters
  List<TodoModel> get todos => [..._todos];

  List<TodoModel> get pendingTodos =>
      _todos.where((todo) => !todo.isCompleted).toList();

  List<TodoModel> get completedTodos =>
      _todos.where((todo) => todo.isCompleted).toList();

  /// Load todos from shared preferences
  Future<void> _loadTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = prefs.getStringList(_todosKey);

      if (todosJson != null && todosJson.isNotEmpty) {
        _todos = todosJson.map((json) => TodoModel.fromJson(json)).toList();

        // Schedule notifications for all existing tasks
        _scheduleNotificationsForExistingTasks();
      } else {
        // Load sample data if no saved todos
        _todos = [
          TodoModel(
            title: 'Study lesson',
            time: '2:00pm',
            category: 'study',
            notes: 'Prepare for tomorrow\'s math test',
            date: DateTime.now(), // Add date for sample task
          ),
        ];
        await _saveTodos();
        _scheduleNotificationsForExistingTasks();
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading todos: $e');
      }
    }
  }

  /// Schedule notifications for all existing tasks
  void _scheduleNotificationsForExistingTasks() {
    for (final todo in _todos) {
      if (!todo.isCompleted) {
        NotificationService.scheduleNotificationForNewTask(
          taskId: todo.id,
          title: todo.title,
          time: todo.time,
          date: todo.date, // Use the task's date
          category: todo.category,
        );
      }
    }
  }

  /// Save todos to shared preferences
  Future<void> _saveTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = _todos.map((todo) => todo.toJson()).toList();
      await prefs.setStringList(_todosKey, todosJson);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving todos: $e');
      }
    }
  }

  /// Add a new todo with date parameter
  Future<void> addTodo({
    required String title,
    required String time,
    required String category,
    String notes = '',
    DateTime? date, // Add date parameter (optional)
  }) async {
    final newTodo = TodoModel(
      title: title,
      time: time,
      category: category,
      notes: notes,
      date: date ?? DateTime.now(), // Use provided date or current date
    );
    _todos.add(newTodo);
    notifyListeners();
    await _saveTodos();

    // Schedule notification for the new task
    await NotificationService.scheduleNotificationForNewTask(
      taskId: newTodo.id,
      title: title,
      time: time,
      date: newTodo.date, // Pass the task's date
      category: category,
    );
  }

  /// Toggle completed/uncompleted
  Future<void> toggleTodoStatus(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index].isCompleted = !_todos[index].isCompleted;
      notifyListeners();
      await _saveTodos();

      // Cancel notification if task is completed
      if (_todos[index].isCompleted) {
        await NotificationService.cancelNotificationForTask(id);
      } else {
        // Reschedule notification if task is uncompleted
        final todo = _todos[index];
        await NotificationService.scheduleNotificationForNewTask(
          taskId: todo.id,
          title: todo.title,
          time: todo.time,
          date: todo.date, // Use the task's date
          category: todo.category,
        );
      }
    }
  }

  /// Delete a todo
  Future<void> deleteTodo(String id) async {
    // Cancel notification before deleting the task
    await NotificationService.cancelNotificationForTask(id);

    _todos.removeWhere((todo) => todo.id == id);
    notifyListeners();
    await _saveTodos();
  }

  /// Edit an existing todo
  Future<void> editTodo(
    String id, {
    String? title,
    String? time,
    String? category,
    String? notes,
    bool? isCompleted,
    DateTime? date, // Add date parameter
  }) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      final oldTodo = _todos[index];

      // Cancel old notification
      await NotificationService.cancelNotificationForTask(id);

      _todos[index] = TodoModel(
        title: title ?? oldTodo.title,
        time: time ?? oldTodo.time,
        category: category ?? oldTodo.category,
        notes: notes ?? oldTodo.notes,
        isCompleted: isCompleted ?? oldTodo.isCompleted,
        date: date ?? oldTodo.date, // Include date
      );
      notifyListeners();
      await _saveTodos();

      // Schedule new notification if task is not completed
      if (!(isCompleted ?? oldTodo.isCompleted)) {
        final updatedTodo = _todos[index];
        await NotificationService.scheduleNotificationForNewTask(
          taskId: updatedTodo.id,
          title: updatedTodo.title,
          time: updatedTodo.time,
          date: updatedTodo.date, // Use updated date
          category: updatedTodo.category,
        );
      }
    }
  }

  /// Remove all completed todos
  Future<void> clearCompleted() async {
    // Cancel notifications for all completed tasks
    for (final todo in _todos.where((todo) => todo.isCompleted)) {
      await NotificationService.cancelNotificationForTask(todo.id);
    }

    _todos.removeWhere((todo) => todo.isCompleted);
    notifyListeners();
    await _saveTodos();
  }

  /// Clear all todos (for testing/reset)
  Future<void> clearAllTodos() async {
    // Cancel all notifications
    for (final todo in _todos) {
      await NotificationService.cancelNotificationForTask(todo.id);
    }

    _todos.clear();
    notifyListeners();
    await _saveTodos();
  }
}