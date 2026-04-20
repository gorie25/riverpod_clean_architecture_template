import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/config/routes/app_router.dart';
import 'package:todo_app/modules/todo/app/todo_list_provider.dart';
import 'package:todo_app/modules/todo/domain/models/todo.dart';
import 'package:todo_app/shared/theme/app_theme.dart';

class TodoItemWidget extends ConsumerWidget {
  const TodoItemWidget({super.key, required this.todo});

  final Todo todo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(
            context,
            AppRouter.todoDetail,
            arguments: todo,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Checkbox
                GestureDetector(
                  onTap: () =>
                      ref.read(todoListProvider.notifier).toggleTodo(todo),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: todo.isCompleted
                          ? AppTheme.success
                          : Colors.transparent,
                      border: Border.all(
                        color: todo.isCompleted
                            ? AppTheme.success
                            : AppTheme.borderColor,
                        width: 2,
                      ),
                    ),
                    child: todo.isCompleted
                        ? const Icon(Icons.check,
                            size: 14, color: AppTheme.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 14),

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: todo.isCompleted
                            ? AppTheme.blackDark_14w500.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: AppTheme.greyText,
                              )
                            : AppTheme.blackDark_14w500,
                      ),
                      if (todo.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          todo.description,
                          style: AppTheme.grey_12w400,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                // Arrow
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.greyText,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
