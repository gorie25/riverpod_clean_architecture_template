import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/modules/todo/data/datasources/todo_local_datasource.dart';
import 'package:todo_app/modules/todo/domain/models/todo.dart';

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  TodoLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;
  static const String _todosKey = 'todos';

  @override
  Future<List<Todo>> getTodos() async {
    final jsonString = _prefs.getString(_todosKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => _todoFromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveTodo(Todo todo) async {
    final todos = await getTodos();
    todos.add(todo);
    await _persist(todos);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final todos = await getTodos();
    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      todos[index] = todo;
      await _persist(todos);
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    final todos = await getTodos();
    todos.removeWhere((t) => t.id == id);
    await _persist(todos);
  }

  Future<void> _persist(List<Todo> todos) async {
    final jsonString = json.encode(todos.map(_todoToJson).toList());
    await _prefs.setString(_todosKey, jsonString);
  }

  Map<String, dynamic> _todoToJson(Todo todo) => {
        'id': todo.id,
        'title': todo.title,
        'description': todo.description,
        'status': todo.status.name,
        'createdAt': todo.createdAt.toIso8601String(),
      };

  Todo _todoFromJson(Map<String, dynamic> json) => Todo(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        status: TodoStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => TodoStatus.pending,
        ),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
