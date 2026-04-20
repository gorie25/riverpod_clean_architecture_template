import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/modules/todo/data/datasources/todo_local_datasource.dart';
import 'package:todo_app/modules/todo/data/datasources/todo_local_datasource_impl.dart';
import 'package:todo_app/storage/share_pref_provider.dart';

final todoLocalDataSourceProvider = Provider<TodoLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return TodoLocalDataSourceImpl(prefs);
});
