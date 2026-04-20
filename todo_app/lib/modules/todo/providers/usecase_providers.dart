import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/modules/todo/domain/usecases/create_todo_usecase.dart';
import 'package:todo_app/modules/todo/domain/usecases/delete_todo_usecase.dart';
import 'package:todo_app/modules/todo/domain/usecases/get_todos_usecase.dart';
import 'package:todo_app/modules/todo/domain/usecases/update_todo_usecase.dart';
import 'package:todo_app/modules/todo/providers/repository_providers.dart';

final getTodosUsecaseProvider = Provider<GetTodosUsecase>((ref) {
  return GetTodosUsecase(ref.watch(todoRepositoryProvider));
});

final createTodoUsecaseProvider = Provider<CreateTodoUsecase>((ref) {
  return CreateTodoUsecase(ref.watch(todoRepositoryProvider));
});

final updateTodoUsecaseProvider = Provider<UpdateTodoUsecase>((ref) {
  return UpdateTodoUsecase(ref.watch(todoRepositoryProvider));
});

final deleteTodoUsecaseProvider = Provider<DeleteTodoUsecase>((ref) {
  return DeleteTodoUsecase(ref.watch(todoRepositoryProvider));
});
