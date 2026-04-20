import 'package:todo_app/modules/todo/domain/models/todo.dart';
import 'package:todo_app/modules/todo/domain/repositories/todo_repository.dart';

class UpdateTodoUsecase {
  UpdateTodoUsecase(this._repository);

  final TodoRepository _repository;

  Future<void> run(Todo todo) => _repository.updateTodo(todo);
}
