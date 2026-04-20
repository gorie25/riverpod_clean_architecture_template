# Flutter Riverpod — Clean Architecture
> Architecture Documentation & Developer Guide · Version 1.0 · 2025

---

## Mục lục

- [PHẦN I — RIVERPOD](#phần-i--riverpod)
  - [1. Giới Thiệu](#1-giới-thiệu)
    - [1.1 Riverpod là gì?](#11-riverpod-là-gì)
    - [1.2 Cơ chế Data Binding](#12-cơ-chế-data-binding)
  - [2. Cơ Chế Quản Lý State](#2-cơ-chế-quản-lý-state)
    - [2.1 Các loại Provider](#21-các-loại-provider)
    - [2.2 AsyncValue — Quản lý trạng thái bất đồng bộ](#22-asyncvalue--quản-lý-trạng-thái-bất-đồng-bộ)
    - [2.3 Ba cách tương tác với Provider](#23-ba-cách-tương-tác-với-provider)
    - [2.4 select() — Tránh rebuild thừa](#24-select--tránh-rebuild-thừa)
    - [2.5 Nguyên tắc cập nhật state](#25-nguyên-tắc-cập-nhật-state)
- [PHẦN II — CLEAN ARCHITECTURE](#phần-ii--clean-architecture)
  - [3. Giới Thiệu Clean Architecture](#3-giới-thiệu-clean-architecture)
  - [4. Các Thành Phần](#4-các-thành-phần)
    - [4.1 Data Layer — Tầng dữ liệu](#41-data-layer--tầng-dữ-liệu)
    - [4.2 Domain Layer — Tầng nghiệp vụ](#42-domain-layer--tầng-nghiệp-vụ)
    - [4.3 Presentation Layer — Tầng giao diện](#43-presentation-layer--tầng-giao-diện)
  - [5. Cấu Trúc Dự Án](#5-cấu-trúc-dự-án)
    - [5.1 Folder structure theo Feature](#51-folder-structure-theo-feature)
    - [5.2 Provider file — Khai báo dependency](#52-provider-file--khai-báo-dependency)
    - [5.3 Luồng dữ liệu hoàn chỉnh](#53-luồng-dữ-liệu-hoàn-chỉnh)
- [Quick Reference](#quick-reference)

---

# PHẦN I — RIVERPOD

## 1. Giới Thiệu

### 1.1 Riverpod là gì?

Riverpod là thư viện quản lý state cho Flutter, được phát triển bởi Remi Rousseau — tác giả của Provider. Riverpod được thiết kế lại hoàn toàn từ đầu để khắc phục các hạn chế của Provider, cung cấp một giải pháp type-safe, compile-time safe và dễ test hơn.

### 1.2 Cơ chế Data Binding

Riverpod hoạt động theo mô hình **Reactive Data Binding** — widget không chủ động lấy dữ liệu mà đăng ký lắng nghe (subscribe) vào provider. Khi state thay đổi, tất cả widget đang lắng nghe tự động rebuild mà không cần can thiệp thủ công.

> **BINDING:** `ref.watch(provider)` vừa lấy giá trị hiện tại, vừa đăng ký subscription trong cùng 1 lần gọi — widget tự động rebuild khi state thay đổi.

**Luồng Data Binding trong Riverpod:**

```
Provider giữ State
      │
      │  ref.watch(provider)  ← widget đăng ký subscription
      ▼
Widget nhận giá trị  ←────────────────────────┐
      │                                        │
      │  user action                           │  Riverpod tự động
      ▼                                        │  notify tất cả subscribers
ref.read(provider.notifier).method()           │
      │                                        │
      ▼                                        │
State = newValue  ─────────────────────────────┘
```

Khác với **BLoC** (bắn event → xử lý → state mới), Riverpod theo hướng **binding trực tiếp vào biến state** — widget gọi method trên notifier, state được gán mới, widget tự rebuild.

| Tiêu chí | So sánh |
|---|---|
| Cơ chế | Data Binding (reactive variable) |
| Cập nhật state | Gán trực tiếp: `state = newValue` |
| Widget lắng nghe | `ref.watch()` — subscribe tự động |
| Gọi logic | `ref.read(notifier).method()` |
| Compile-time safe | ✅ Có — lỗi phát hiện lúc build |
| Không cần BuildContext | ✅ Có — global provider |
| Auto dispose | ✅ Có — tự dọn memory |

---

## 2. Cơ Chế Quản Lý State

### 2.1 Các loại Provider

| Provider | Khi nào dùng |
|---|---|
| `Provider<T>` | Giá trị bất biến, không thay đổi |
| `StateProvider<T>` | State đơn giản: int, bool, String |
| `NotifierProvider<N,T>` | State phức tạp với business logic |
| `AsyncNotifierProvider<N,T>` | State bất đồng bộ, fetch API |
| `FutureProvider<T>` | Một lần fetch, không cần notifier |
| `StreamProvider<T>` | Dữ liệu realtime dạng stream |

### 2.2 AsyncValue — Quản lý trạng thái bất đồng bộ

Khi dùng `AsyncNotifier`, Riverpod tự động bọc state trong `AsyncValue<T>` — một sealed class với 3 trạng thái:

```
AsyncValue<List<Todo>>
      │
      ├── AsyncLoading   →  build() đang chạy
      ├── AsyncData<T>   →  build() return thành công
      └── AsyncError     →  build() throw exception
```

Widget xử lý 3 trạng thái qua `.when()`:

```dart
state.when(
  loading: () => CircularProgressIndicator(),
  error:   (e, _) => Text('Error: $e'),
  data:    (todos) => ListView(...),
);
```

### 2.3 Ba cách tương tác với Provider

| Method | Mô tả | Dùng ở đâu |
|---|---|---|
| `ref.watch` | Lắng nghe và rebuild khi state thay đổi | Trong `build()` |
| `ref.read` | Đọc một lần hoặc gọi method, không gây rebuild | Trong callback / `onPressed` |
| `ref.listen` | Phản ứng với thay đổi mà không rebuild widget | Show dialog, navigate... |

```dart
class TodoScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // ★ WATCH — lắng nghe, tự rebuild
    final todos = ref.watch(todoProvider.select((s) => s.todos));

    // ★ LISTEN — phản ứng side-effect
    ref.listen(todoProvider.select((s) => s.error), (_, err) {
      if (err != null) ScaffoldMessenger.of(context).showSnackBar(...);
    });

    return FloatingActionButton(
      // ★ READ — gọi method, không rebuild
      onPressed: () => ref.read(todoProvider.notifier).add('New'),
    );
  }
}
```

### 2.4 select() — Tránh rebuild thừa

Mặc định `ref.watch(provider)` sẽ rebuild widget khi bất kỳ field nào trong state thay đổi. Dùng `.select()` để chỉ lắng nghe đúng field cần thiết:

```dart
// ❌ Rebuild khi BẤT KỲ field nào đổi (isLoading, error, todos...)
final state = ref.watch(todoProvider);

// ✅ Chỉ rebuild khi todos thay đổi
final todos = ref.watch(todoProvider.select((s) => s.todos));

// ✅ Chỉ rebuild khi isLoading thay đổi
final isLoading = ref.watch(todoProvider.select((s) => s.isLoading));
```

### 2.5 Nguyên tắc cập nhật state

State trong Riverpod phải luôn được **gán bằng object mới** — không được mutate trực tiếp:

```dart
// ❌ SAI — mutate trực tiếp, Riverpod không phát hiện thay đổi
state.todos.add(newTodo);

// ✅ ĐÚNG — tạo state mới hoàn toàn
state = state.copyWith(
  todos: [...state.todos, newTodo],
);

// Riverpod so sánh tham chiếu (reference equality)
// state cũ != state mới → notify tất cả subscribers → rebuild
```

---

# PHẦN II — CLEAN ARCHITECTURE

## 3. Giới Thiệu Clean Architecture

Clean Architecture là mô hình kiến trúc phần mềm giúp tách biệt rõ ràng các tầng logic, đảm bảo code dễ test, dễ maintain và dễ mở rộng. Mỗi tầng chỉ phụ thuộc vào tầng bên trong — không bao giờ phụ thuộc ngược lại.

```
                 ┌─────────────────────────────┐
                 │         Presentation         │  ← Widget, Provider, Controller
                 │─────────────────────────────│
                 │           Domain             │  ← Entity, UseCase, Repository (abstract)
                 │─────────────────────────────│
                 │            Data              │  ← Repository (impl), DataSource, Model
                 └─────────────────────────────┘

  Dependency rule: Tầng ngoài phụ thuộc tầng trong, KHÔNG bao giờ ngược lại.
```

> **MỤC TIÊU:** Tách biệt business logic khỏi UI và infrastructure — thay đổi database, API hay framework không ảnh hưởng đến business logic.

---

## 4. Các Thành Phần

### 4.1 Data Layer — Tầng dữ liệu

Tầng thấp nhất, chịu trách nhiệm giao tiếp với nguồn dữ liệu (API, database, cache):

- **Model:** Đại diện dữ liệu thô từ API, có `fromJson`/`toJson`
- **DataSource:** Gọi API hoặc truy vấn database trực tiếp
- **Repository (implementation):** Triển khai interface từ Domain, kết hợp DataSource

```dart
// Model — ánh xạ JSON từ API
class TodoModel {
  final String id;
  final String title;
  final bool isCompleted;

  TodoModel.fromJson(Map<String, dynamic> json)
    : id          = json['id'],
      title       = json['title'],
      isCompleted = json['isCompleted'];
}

// DataSource — giao tiếp với API
class TodoRemoteDataSource {
  Future<List<TodoModel>> fetchAll() async {
    final response = await dio.get('/todos');
    return (response.data as List).map(TodoModel.fromJson).toList();
  }
}

// Repository implementation
class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource _remote;
  TodoRepositoryImpl(this._remote);

  @override
  Future<List<Todo>> getTodos() async {
    final models = await _remote.fetchAll();
    return models.map((m) => Todo(id: m.id, title: m.title)).toList();
  }
}
```

### 4.2 Domain Layer — Tầng nghiệp vụ

Trung tâm của toàn bộ hệ thống — không phụ thuộc vào bất kỳ framework hay thư viện nào:

- **Entity:** Object thuần túy đại diện cho khái niệm nghiệp vụ
- **Repository (abstract):** Interface định nghĩa contract, không biết implementation
- **UseCase:** Đóng gói một nghiệp vụ cụ thể, gọi Repository

```dart
// Entity — object thuần túy, không phụ thuộc framework
class Todo {
  final String id;
  final String title;
  final bool isCompleted;
  const Todo({required this.id, required this.title, this.isCompleted = false});

  Todo copyWith({String? title, bool? isCompleted}) => Todo(
    id: id,
    title: title ?? this.title,
    isCompleted: isCompleted ?? this.isCompleted,
  );
}

// Repository abstract — chỉ định nghĩa contract
abstract class TodoRepository {
  Future<List<Todo>> getTodos();
  Future<void> addTodo(String title);
  Future<void> deleteTodo(String id);
}

// UseCase — đóng gói 1 nghiệp vụ
class GetTodosUseCase {
  final TodoRepository _repo;
  GetTodosUseCase(this._repo);

  Future<List<Todo>> call() => _repo.getTodos();
}
```

### 4.3 Presentation Layer — Tầng giao diện

Tầng cao nhất, chứa toàn bộ UI và state management với Riverpod:

- **State:** Object chứa toàn bộ dữ liệu màn hình cần hiển thị
- **Controller (Notifier):** Gọi UseCase, cập nhật state
- **Widget:** `ConsumerWidget` lắng nghe provider, không chứa logic

```dart
// State — chứa toàn bộ dữ liệu của màn hình
class TodoState {
  final List<Todo> todos;
  final bool isLoading;
  final String? error;
  const TodoState({this.todos = const [], this.isLoading = false, this.error});

  TodoState copyWith({List<Todo>? todos, bool? isLoading, String? error}) =>
    TodoState(
      todos:     todos     ?? this.todos,
      isLoading: isLoading ?? this.isLoading,
      error:     error,
    );
}

// Controller — gọi UseCase, cập nhật state
class TodoController extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() async {
    return ref.read(getTodosUseCaseProvider).call();
  }

  Future<void> addTodo(String title) async {
    await ref.read(addTodoUseCaseProvider).call(title);
    ref.invalidateSelf(); // trigger build() lại
  }
}

// Widget — chỉ hiển thị, không chứa logic
class TodoScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todoControllerProvider);
    return state.when(
      loading: () => CircularProgressIndicator(),
      error:   (e, _) => Text('Error: $e'),
      data:    (todos) => TodoList(todos: todos),
    );
  }
}
```

---

## 5. Cấu Trúc Dự Án

### 5.1 Folder structure theo Feature

Tổ chức code theo feature (tính năng) thay vì theo layer — dễ tìm, dễ xóa, dễ tách module:

```
lib/
├── core/                          # Dùng chung toàn app
│   ├── network/                   # Dio, interceptor, base API
│   ├── error/                     # Exception, Failure class
│   ├── theme/                     # AppTheme, colors, text styles
│   └── utils/                     # Helper, extension
│
├── features/
│   └── todo/                      # Feature: Todo
│       ├── data/
│       │   ├── models/
│       │   │   └── todo_model.dart
│       │   ├── datasources/
│       │   │   └── todo_remote_datasource.dart
│       │   └── repositories/
│       │       └── todo_repository_impl.dart
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   └── todo.dart
│       │   ├── repositories/
│       │   │   └── todo_repository.dart  (abstract)
│       │   └── usecases/
│       │       ├── get_todos_usecase.dart
│       │       ├── add_todo_usecase.dart
│       │       └── delete_todo_usecase.dart
│       │
│       └── presentation/
│           ├── providers/
│           │   └── todo_provider.dart     # Provider + Controller
│           ├── screens/
│           │   └── todo_screen.dart
│           └── widgets/
│               ├── todo_item.dart
│               └── add_todo_sheet.dart
│
└── main.dart
```

### 5.2 Provider file — Khai báo dependency

Toàn bộ dependency injection được khai báo trong provider file — không cần service locator riêng:

```dart
// features/todo/presentation/providers/todo_provider.dart

// ── Data layer ──────────────────────────────────────────
final todoRemoteDataSourceProvider = Provider(
  (ref) => TodoRemoteDataSource(ref.read(dioProvider)),
);

final todoRepositoryProvider = Provider<TodoRepository>(
  (ref) => TodoRepositoryImpl(ref.read(todoRemoteDataSourceProvider)),
);

// ── Domain layer ─────────────────────────────────────────
final getTodosUseCaseProvider = Provider(
  (ref) => GetTodosUseCase(ref.read(todoRepositoryProvider)),
);

final addTodoUseCaseProvider = Provider(
  (ref) => AddTodoUseCase(ref.read(todoRepositoryProvider)),
);

// ── Presentation layer ───────────────────────────────────
final todoControllerProvider =
  AsyncNotifierProvider<TodoController, List<Todo>>(
    TodoController.new,
  );
```

### 5.3 Luồng dữ liệu hoàn chỉnh

```
User action (bấm nút Add)
        │
        ▼  ref.read(todoControllerProvider.notifier).addTodo(title)
TodoController.addTodo()
        │
        ▼  ref.read(addTodoUseCaseProvider).call(title)
AddTodoUseCase.call()
        │
        ▼  repository.addTodo(title)
TodoRepositoryImpl.addTodo()
        │
        ▼  dataSource.post('/todos', body)
TodoRemoteDataSource → API
        │
        ▼  ref.invalidateSelf() → build() chạy lại
TodoController.build() → fetch lại danh sách
        │
        ▼  state = AsyncData(newTodos)
Widget tự động rebuild  ✅
```

---

## Quick Reference

| Quy tắc | Mô tả |
|---|---|
| `ref.watch` trong `build()` | Lắng nghe provider, widget tự rebuild |
| `ref.read` trong callback | Gọi method, không gây rebuild |
| `state = newObject` | Luôn gán object mới, không mutate |
| `.select((s) => s.field)` | Chỉ rebuild khi đúng field thay đổi |
| `AsyncNotifier.build()` | Là nguồn sự thật — loading/data/error tự động |
| `ref.invalidate(provider)` | Hủy và khởi tạo lại provider |
| Entity không phụ thuộc gì | Domain layer thuần Dart, không import Flutter |
| Repository là abstract | Domain định nghĩa contract, Data triển khai |
| UseCase = 1 nghiệp vụ | Mỗi UseCase chỉ làm 1 việc duy nhất |
