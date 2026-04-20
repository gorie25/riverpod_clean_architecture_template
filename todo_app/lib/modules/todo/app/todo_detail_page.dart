import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/modules/todo/app/todo_list_provider.dart';
import 'package:todo_app/modules/todo/domain/models/todo.dart';
import 'package:todo_app/shared/theme/app_theme.dart';

class TodoDetailPage extends ConsumerWidget {
  const TodoDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todo = ModalRoute.of(context)?.settings.arguments as Todo?;

    if (todo == null) {
      return const Scaffold(
        body: Center(child: Text('Todo not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        title: const Text('Todo Detail', style: AppTheme.blackDark_18w600),
        backgroundColor: AppTheme.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.error),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Todo'),
                  content: const Text(
                      'Are you sure you want to delete this todo?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete',
                          style: TextStyle(color: AppTheme.error)),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await ref.read(todoListProvider.notifier).deleteTodo(todo.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: todo.isCompleted
                    ? AppTheme.success.withValues(alpha: 0.12)
                    : AppTheme.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                todo.isCompleted ? 'Completed' : 'Pending',
                style: TextStyle(
                  color: todo.isCompleted
                      ? AppTheme.success
                      : AppTheme.warning,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(todo.title, style: AppTheme.blackDark_24w700),
            if (todo.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(todo.description, style: AppTheme.blackDark_14w400),
            ],
            const SizedBox(height: 24),

            // Created at
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: AppTheme.greyText),
                const SizedBox(width: 8),
                Text(
                  'Created: ${_formatDate(todo.createdAt)}',
                  style: AppTheme.grey_12w400,
                ),
              ],
            ),
            const Spacer(),

            // Toggle button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await ref
                      .read(todoListProvider.notifier)
                      .toggleTodo(todo);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: Icon(
                  todo.isCompleted
                      ? Icons.restart_alt
                      : Icons.check_circle_outline,
                  color: AppTheme.white,
                ),
                label: Text(
                  todo.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
                  style: AppTheme.white_16w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
