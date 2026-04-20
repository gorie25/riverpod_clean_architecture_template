import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/modules/todo/app/todo_list_provider.dart';
import 'package:todo_app/modules/todo/app/widgets/todo_item_widget.dart';
import 'package:todo_app/modules/todo/app/widgets/add_todo_bottom_sheet.dart';
import 'package:todo_app/shared/theme/app_theme.dart';

class TodoListPage extends ConsumerStatefulWidget {
  const TodoListPage({super.key});

  @override
  ConsumerState<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends ConsumerState<TodoListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(todoListProvider.notifier).fetchData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddTodoSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTodoBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(todoListProvider);

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        title: const Text('My Todos', style: AppTheme.blackDark_18w600),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.greyText,
          indicatorColor: AppTheme.primary,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: state.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppTheme.error, size: 48),
              const SizedBox(height: 12),
              Text('Error: $e', style: AppTheme.blackDark_14w400),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () =>
                    ref.read(todoListProvider.notifier).fetchData(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (todos) {
          final pending =
              todos.where((t) => !t.isCompleted).toList();
          final completed =
              todos.where((t) => t.isCompleted).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _TodoTab(todos: pending, emptyMessage: 'No pending todos 🎉'),
              _TodoTab(
                  todos: completed, emptyMessage: 'Nothing completed yet'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTodoSheet,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: AppTheme.white),
        label: const Text('Add Todo', style: AppTheme.white_16w600),
      ),
    );
  }
}

class _TodoTab extends ConsumerWidget {
  const _TodoTab({required this.todos, required this.emptyMessage});

  final List todos;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (todos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined,
                size: 64, color: AppTheme.greyText.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text(emptyMessage, style: AppTheme.grey_12w400),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: () => ref.read(todoListProvider.notifier).fetchData(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: todos.length,
        itemBuilder: (context, index) =>
            TodoItemWidget(todo: todos[index]),
      ),
    );
  }
}
