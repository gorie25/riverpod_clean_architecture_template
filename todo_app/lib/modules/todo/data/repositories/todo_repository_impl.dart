import 'package:todo_app/modules/todo/data/datasources/todo_local_datasource.dart';
import 'package:todo_app/modules/todo/domain/models/todo.dart';
import 'package:todo_app/modules/todo/domain/repositories/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  TodoRepositoryImpl(this._dataSource);

  final TodoLocalDataSource _dataSource;

  @override
  Future<List<Todo>> getTodos() => _dataSource.getTodos();

  @override
  Future<Todo> getTodoById(String id) async {
    final todos = await _dataSource.getTodos();
    return todos.firstWhere((t) => t.id == id);
  }

  @override
  Future<void> createTodo(Todo todo) => _dataSource.saveTodo(todo);

  @override
  Future<void> updateTodo(Todo todo) => _dataSource.updateTodo(todo);

  @override
  Future<void> deleteTodo(String id) => _dataSource.deleteTodo(id);
}
