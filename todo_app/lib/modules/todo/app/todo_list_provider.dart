import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/modules/todo/domain/models/todo.dart';
import 'package:todo_app/modules/todo/providers/usecase_providers.dart';
import 'package:uuid/uuid.dart';

class TodoListNotifier extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() async {
    return _fetchTodos();
  }

  Future<List<Todo>> _fetchTodos() {
    final usecase = ref.read(getTodosUsecaseProvider);
    return usecase.run();
  }

  Future<void> fetchData() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetchTodos);
  }

  Future<void> addTodo({
    required String title,
    String description = '',
  }) async {
    final newTodo = Todo(
      id: const Uuid().v4(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    await ref.read(createTodoUsecaseProvider).run(newTodo);
    await fetchData();
  }

  Future<void> toggleTodo(Todo todo) async {
    final updated = todo.copyWith(
      status: todo.isCompleted ? TodoStatus.pending : TodoStatus.completed,
    );
    await ref.read(updateTodoUsecaseProvider).run(updated);
    await fetchData();
  }

  Future<void> deleteTodo(String id) async {
    await ref.read(deleteTodoUsecaseProvider).run(id);
    await fetchData();
  }
}

final todoListProvider =
    AsyncNotifierProvider<TodoListNotifier, List<Todo>>(TodoListNotifier.new);
