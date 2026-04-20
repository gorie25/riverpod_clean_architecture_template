import 'package:flutter/material.dart';
import 'package:todo_app/modules/todo/app/todo_list_page.dart';
import 'package:todo_app/modules/todo/app/todo_detail_page.dart';

class AppRouter {
  static const String todoList = '/';
  static const String todoDetail = '/todo-detail';

  static Map<String, WidgetBuilder> get routes => {
        todoList: (_) => const TodoListPage(),
        todoDetail: (_) => const TodoDetailPage(),
      };
}
