import 'package:todo_app/modules/todo/domain/models/todo.dart';
import 'package:todo_app/modules/todo/domain/repositories/todo_repository.dart';

class GetTodosUsecase {
  GetTodosUsecase(this._repository);

  final TodoRepository _repository;

  Future<List<Todo>> run() => _repository.getTodos();
}
