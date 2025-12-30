import 'dart:convert';

class TodoModel {
  final String id;
  final String title;
  final String time;
  final String category;
  final String notes;
  final DateTime date;
  bool isCompleted;

  TodoModel({
    String? id,
    required this.title,
    required this.time,
    required this.category,
    required this.notes,
    this.isCompleted = false,
    DateTime? date,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
       date = date ?? DateTime.now();

  // Convert TodoModel to JSON string
  String toJson() {
    return '{"id":"$id","title":"$title","time":"$time","category":"$category","notes":"$notes","isCompleted":$isCompleted}';
  }

  // Create TodoModel from JSON string
  factory TodoModel.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return TodoModel(
      id: map['id'] as String,
      title: map['title'] as String,
      time: map['time'] as String,
      category: map['category'] as String,
      notes: map['notes'] as String,
      isCompleted: map['isCompleted'] as bool,
    );
  }

  @override
  String toString() {
    return 'TodoModel(id: $id, title: $title, isCompleted: $isCompleted)';
  }
}
