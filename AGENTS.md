# Agent Guidelines for shader_speedo_test

## Build/Test/Lint Commands
- `flutter test` - Run all tests
- `flutter test test/specific_test.dart` - Run single test file
- `flutter analyze` - Static analysis and linting  
- `dart run build_runner build` - Generate code (freezed, json_serializable)
- `flutter build apk` or `flutter build ios` - Build release versions
- `flutter run` - Run in debug mode

## Code Style & Architecture
- **Framework**: Flutter with Riverpod state management
- **Architecture**: Feature-based with domain/data/view layers
- **State Management**: Use `NotifierProvider` and `Provider` from hooks_riverpod
- **Models**: Use `@freezed` for immutable data classes with JSON serialization
- **Imports**: Group by dart/flutter, packages, then local imports with blank lines
- **Naming**: PascalCase for classes, camelCase for variables/methods, snake_case for files
- **File Structure**: `lib/features/{feature}/domain/models/`, `domain/providers/`, `view/widgets/`
- **Error Handling**: Use Result types or proper exception handling
- **Types**: Always specify return types and parameter types explicitly
- **Constants**: Use `static const` for class constants, prefix with underscore for private
- **Widgets**: Prefer `ConsumerWidget` or `ConsumerStatefulWidget` for Riverpod integration
- **Code Generation**: Run build_runner after modifying @freezed or @JsonSerializable classes