// Conditional IsarService export:
// - Native (Windows, macOS, Linux, iOS, Android): uses real Isar + path_provider.
// - Web: uses pure-Dart in-memory store without importing `package:isar` or `dart:ffi`.
export 'isar_service_web.dart'
    if (dart.library.io) 'isar_service_native.dart';
