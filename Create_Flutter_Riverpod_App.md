---
name: create-flutter-riverpod-app
description: Create a new Flutter base app or module from scratch with Clean Architecture, Riverpod, retrofit, local storage, optional OAuth2 login, and a runnable example feature. Use when scaffolding a Flutter project or integrating a Riverpod module, generating a production-ready base structure with Riverpod for DI and state management.
---

# Create Flutter Riverpod App / Module

Create a runnable Flutter base app or module using Riverpod and Clean Architecture. No code generation is used — all providers are declared manually.

## Workflow

1. Ask for the app/module name.
Ask: `What would you like to name the application/module?`

2. Ask for the Flutter version.
Ask which Flutter version to use. Prefer `fvm` when it is available.

3. Verify `fvm`.
If `fvm` is available, use it.

If `fvm` is unavailable, continue with the locally available `flutter` command instead.
If the user explicitly asks to skip `fvm`, continue with the locally available `flutter` command instead even when `fvm` is installed.
If both `fvm` and `flutter` are unavailable, scaffold the project structure and source files manually, then clearly report that dependency installation could not be run in the current environment.

4. Create the project.
Run the matching commands for the available tool:

If using `fvm`:

```bash
fvm install <flutter_version>
fvm use <flutter_version>
fvm flutter create <app_name>
```

If using plain `flutter`:

```bash
flutter create <app_name>
```

5. Run the app setup commands.

After the project is created, run:

```bash
cd <app_name>
flutter pub get
flutter run
```

6. Ask whether the app requires login.
Ask: `Does the application require login?`

7. Add dependencies.
Update `pubspec.yaml` with these placeholders and keep versions as `x.x.x` so they can be chosen to match the selected Flutter version:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: x.x.x
  dio: x.x.x
  flutter_riverpod: x.x.x
  equatable: x.x.x
  shared_preferences: x.x.x
  retrofit: x.x.x

dev_dependencies:
  custom_lint: x.x.x
  riverpod_lint: ^x.x.x
  flutter_lints: ^x.x.x
```

8. Read the local reference app before writing feature code.
Wait to verify if `example/` or other standard folders exist locally. Read every file under `example/` (when applicable), especially:

- `example/main.dart`
- `example/shared/app_theme.dart`
- `example/retrofit/`
- `example/modules/`

Infer and follow the reference app's styling and general structure conventions, mapping them to Riverpod standards where they diverge.

9. Scaffold the base structure.
Create these folders under `lib/`:

```text
lib/
├── config/
│   ├── routes/
├── core/
│   ├── base/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   └── services/
├── extensions/
├── firebase/
├── helpers/
├── modules/
│   └── example/
│       ├── app/
│       │   ├── widgets/
│       │   ├── example_page.dart
│       │   └── example_provider.dart
│       ├── data/
│       │   ├── datasources/
│       │   └── repositories/
│       ├── domain/
│       │   ├── models/
│       │   ├── repositories/
│       │   └── usecases/
│       └── providers/
│           ├── usecase_providers.dart
│           ├── repository_providers.dart
│           └── datasource_providers.dart
├── retrofit/
├── shared/
│   ├── constants/
│   ├── theme/
│   ├── widgets/
│   └── utils/
└── storage/
```

If login is required, also create:

```text
lib/oauth2/
```

Use lowercase directory names.

## Architecture Rules

Use feature-first Clean Architecture.

For each feature:

- keep Flutter UI code in `app/`
- keep page widgets and their companion providers/notifiers in the same `app/` folder
- keep feature-specific reusable widgets in `app/widgets/`
- keep repository contracts in `domain/repositories/`
- keep repository implementations in `data/repositories/`
- keep datasources in `data/datasources/`
- keep use cases in `domain/usecases/`
- keep models in `domain/models/`
- keep dependency injection providers inside `providers/` under the feature module

Do not let `domain` depend on Flutter widgets, Riverpod providers, or implementation details.

## State Management & Dependency Injection Rules

Use **Riverpod** for both state management and dependency injection. Your app's root (`MyApp` or inside `main()`) MUST be wrapped with `ProviderScope`.

Create, at minimum, for each screen:

- one page file
- one provider/notifier file

Find and read the page and provider files under `example/modules/app` (if it exists), then follow that pattern for file placement, responsibilities, and naming.

Name UI files using:

- `<feature_or_screen_name>_page.dart`
- `<feature_or_screen_name>_provider.dart`

Put async logic, state initialization, and actions in the Notifier (`AsyncNotifier` or `Notifier`).
Keep widget rendering and layout logic in the page.
Use `ConsumerWidget` or `ConsumerStatefulWidget` in the UI to reactively rebuild.
**Do NOT use code generation** — declare all providers manually.

Example file layout:

- `lib/modules/<feature>/app/<name>_page.dart`
- `lib/modules/<feature>/app/<name>_provider.dart`
- `lib/modules/<feature>/app/widgets/`

Base page template:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:<app_name>/modules/<feature>/app/<name>_provider.dart';
import 'package:<app_name>/shared/app_theme.dart';

class <Name>Page extends ConsumerStatefulWidget {
  const <Name>Page({super.key});

  @override
  ConsumerState<<Name>Page> createState() => _<Name>PageState();
}

class _<Name>PageState extends ConsumerState<<Name>Page> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(<name>Provider.notifier).fetchData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(<name>Provider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        title: Text(
          '<Screen Title>',
          style: AppTheme.blackDark_16w600,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(<name>Provider.notifier).fetchData(),
        child: state.when(
          data: (items) {
            if (items.isEmpty) {
              return const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 400,
                  child: Center(child: Text('No data')),
                ),
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(
                    item.title,
                    style: AppTheme.blackDark_14w400,
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
```

Base provider/notifier template:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:<app_name>/modules/<feature>/domain/models/<entity>.dart';
import 'package:<app_name>/modules/<feature>/providers/usecase_providers.dart';

class <Name>Notifier extends AsyncNotifier<List<<Entity>>> {
  @override
  Future<List<<Entity>>> build() async {
    return [];
  }

  Future<void> fetchData() async {
    state = const AsyncValue.loading();
    try {
      final usecase = ref.read(get<Entities>UsecaseProvider);
      final result = await usecase.run();
      state = AsyncValue.data(result);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final <name>Provider =
    AsyncNotifierProvider<<Name>Notifier, List<<Entity>>>(
  <Name>Notifier.new,
);
```

Rules for adapting this template:

- keep data fetching and mutations inside the notifier class.
- keep formatting helpers and small UI-only methods in the page widget.
- use `ref.read` for one-time method calls in life cycles or interaction callbacks (e.g., buttons).
- use `ref.watch` for rebuilding the UI when state changes.
- add feature widgets under `app/widgets/` instead of expanding the page file too much.

## Dependency Injection Rules (Riverpod)

For Clean Architecture, use Riverpod providers to inject services, datasources, repositories, and usecases. Create Riverpod providers for each layer in `lib/modules/<feature>/providers/`.

All providers are declared manually — **no code generation**.

Example `datasource_providers.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:<app_name>/modules/<feature>/data/datasources/<name>_remote_datasource.dart';
import 'package:<app_name>/core/network/dio_provider.dart';

final <name>RemoteDataSourceProvider = Provider<<Name>RemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return <Name>RemoteDataSourceImpl(dio);
});
```

Example `repository_providers.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:<app_name>/modules/<feature>/data/repositories/<name>_repository_impl.dart';
import 'package:<app_name>/modules/<feature>/domain/repositories/<name>_repository.dart';
import 'package:<app_name>/modules/<feature>/providers/datasource_providers.dart';

final <name>RepositoryProvider = Provider<<Name>Repository>((ref) {
  final dataSource = ref.watch(<name>RemoteDataSourceProvider);
  return <Name>RepositoryImpl(dataSource);
});
```

Example `usecase_providers.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:<app_name>/modules/<feature>/domain/usecases/get_<entities>_usecase.dart';
import 'package:<app_name>/modules/<feature>/providers/repository_providers.dart';

final get<Entities>UsecaseProvider = Provider<Get<Entities>Usecase>((ref) {
  final repository = ref.watch(<name>RepositoryProvider);
  return Get<Entities>Usecase(repository);
});
```

Resolve dependencies through the `ref` argument, and let Riverpod wire them up efficiently. Do not use global service locators like `get_it` or `locator` in a Riverpod app unless interfacing with strict legacy code requirements.

## Networking Rules

Use `dio` with `retrofit`.

Create starter networking code for:

- dio client setup (Provide the Dio instance via a global Riverpod provider like `dioProvider`)
- retrofit service declaration
- interceptor placeholder
- exception or failure mapping

Follow the structure and naming from `example/retrofit/` when present.

Example `dio_provider.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.example.com',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  // Add interceptors here
  return dio;
});
```

## Theme Rules

Read `example/shared/app_theme.dart` before creating the app theme.

Follow these rules for theme structure:

- define app colors as static tokens inside `AppTheme`
- define reusable text styles as named static `TextStyle` tokens inside `AppTheme`
- prefer semantic token names that combine color, size, and weight when the reference app does that
- maintain standard Riverpod theming (e.g., exposing Theme mode via a provider if dynamic theming is required)
- keep page code consuming shared `AppTheme` tokens instead of ad hoc inline text styles whenever possible

## Storage Rules

Use `shared_preferences` for lightweight local storage.
With Riverpod, initialize `SharedPreferences` in `main.dart` and override a `sharedPreferencesProvider` to be synchronous.

`lib/storage/share_pref_provider.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Override this in main.dart ProviderScope.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize this in main.dart ProviderScope overrides');
});

final sharePrefProvider = Provider<SharePref>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SharePref(prefs);
});

class SharePref {
  SharePref(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  Future<bool> setAccessToken(String value) =>
      _sharedPreferences.setString(_accessTokenKey, value);

  String? getAccessToken() => _sharedPreferences.getString(_accessTokenKey);

  Future<bool> setRefreshToken(String value) =>
      _sharedPreferences.setString(_refreshTokenKey, value);

  String? getRefreshToken() => _sharedPreferences.getString(_refreshTokenKey);
}
```

*In `main.dart`:*
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();
  
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const MyApp(),
    ),
  );
}
```

## Authentication Rules

If login is enabled, scaffold `lib/oauth2/` with starter files for:

- token model or auth model
- auth service or repository contract
- token persistence helper
- auth interceptor placeholder

When login is enabled, expose `sharePrefProvider` for token management and listen to an authentication state provider to route properly (e.g., in a router configuration).

If login is disabled, do not create `lib/oauth2/`.

## Required Starter Files

Generate starter files, not only folders.

At minimum, create:

- `lib/main.dart` (Must include `ProviderScope`)
- `lib/app.dart`
- route setup
- theme setup
- networking setup (`dioProvider`)
- base error or failure classes
- local storage setup
- one complete example module wired end-to-end via Riverpod

The example feature should include equivalents of:

- page
- notifier class (`AsyncNotifier` or `Notifier`)
- model
- repository contract
- repository implementation
- datasource
- use case
- Riverpod providers connecting them (`usecase_providers.dart`, etc.)

## Naming Rules

Use:

- `snake_case` for files
- `PascalCase` for classes
- lowercase directory names

When a naming or organization rule is visible in `example/`, follow `example/`.

For UI files, prefer:

- `lib/modules/<feature>/app/<name>_page.dart`
- `lib/modules/<feature>/app/<name>_provider.dart`
- `lib/modules/<feature>/app/widgets/`

## Finish Steps

After scaffolding:

```bash
fvm flutter pub get
```

Verify the app compiles and runs:

```bash
fvm flutter run
```

## Acceptance Criteria

Do not consider the task complete until all of these are true:

- the Flutter project or module is created with the requested name
- the basic architecture handles both UI state and DI entirely via Riverpod
- the base folder structure exists
- required starter files exist
- dependencies are added to `pubspec.yaml`
- `fvm flutter pub get` succeeds
- the generated app compiles
- the example feature is wired end-to-end
- auth starter files exist when login is enabled
- the generated project follows Clean Architecture conventions mapping over to Riverpod DI
- **no code generation is used** — all providers are declared manually

## Self-Update Rule

Improve this skill while implementing.

If you discover a missing or better rule from:

- the `example/` reference app (if testing)
- repeated implementation friction
- Riverpod best practices evolution

then update this skill file before continuing.
Persist new rules into the skill document instead of keeping them only in memory. Keep updates concise and structured.
