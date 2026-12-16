// Platform-safe Isar facade.
//
// - On native platforms (Windows, macOS, Linux, iOS, Android — where
//   `dart.library.io` is available), re-exports the real `package:isar/isar.dart`
//   unchanged.
// - On Web (`dart2js` / `dart2wasm`), exports the pure-Dart in-memory stub so
//   `package:isar` and `dart:ffi` are never pulled into the web bundle.
export 'isar_web_stub.dart'
    if (dart.library.io) 'package:isar/isar.dart';
