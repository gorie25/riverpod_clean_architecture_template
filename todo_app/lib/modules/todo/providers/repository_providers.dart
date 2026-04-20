import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/modules/todo/data/repositories/todo_repository_impl.dart';
import 'package:todo_app/modules/todo/domain/repositories/todo_repository.dart';
import 'package:todo_app/modules/todo/providers/datasource_providers.dart';

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final dataSource = ref.watch(todoLocalDataSourceProvider);
  return TodoRepositoryImpl(dataSource);
});
