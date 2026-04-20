import 'package:equatable/equatable.dart';

enum TodoStatus { pending, completed }

class Todo extends Equatable {
  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.status = TodoStatus.pending,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final TodoStatus status;
  final DateTime createdAt;

  bool get isCompleted => status == TodoStatus.completed;

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    TodoStatus? status,
    DateTime? createdAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, description, status, createdAt];
}
