import 'package:todo_app/modules/todo/domain/repositories/todo_repository.dart';

class DeleteTodoUsecase {
  DeleteTodoUsecase(this._repository);

  final TodoRepository _repository;

  Future<void> run(String id) => _repository.deleteTodo(id);
}
