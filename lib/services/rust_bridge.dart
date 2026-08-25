import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:sakulink/models/app_models.dart';

typedef _FreeStringNative = Void Function(Pointer<Utf8>);
typedef _FreeStringDart = void Function(Pointer<Utf8>);

typedef _DirTimeTzNative = Pointer<Utf8> Function(Pointer<Utf8>, Int64, Int64);
typedef _DirTimeTzDart = Pointer<Utf8> Function(Pointer<Utf8>, int, int);

typedef _DirJsonTimeNative = Pointer<Utf8> Function(
    Pointer<Utf8>, Pointer<Utf8>, Int64);
typedef _DirJsonTimeDart = Pointer<Utf8> Function(
    Pointer<Utf8>, Pointer<Utf8>, int);

typedef _DirTimeNative = Pointer<Utf8> Function(Pointer<Utf8>, Int64);
typedef _DirTimeDart = Pointer<Utf8> Function(Pointer<Utf8>, int);

typedef _DirSeedTimeNative = Pointer<Utf8> Function(
    Pointer<Utf8>, Uint64, Int64);
typedef _DirSeedTimeDart = Pointer<Utf8> Function(Pointer<Utf8>, int, int);

typedef _ZeroArgNative = Pointer<Utf8> Function();
typedef _ZeroArgDart = Pointer<Utf8> Function();

typedef _OneStrNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _OneStrDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef _TwoStrNative = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _TwoStrDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);

class RustBridge {
  static DynamicLibrary _openLibrary() {
    if (Platform.isAndroid) {
      return DynamicLibrary.open('libsakulink_core.so');
    }
    if (Platform.isWindows) {
      final candidates = [
        'rust_core/target/release/sakulink_core.dll',
        'rust_core/target/debug/sakulink_core.dll',
        'sakulink_core.dll',
      ];
      for (final path in candidates) {
        if (File(path).existsSync()) {
          return DynamicLibrary.open(path);
        }
      }
      return DynamicLibrary.open('sakulink_core.dll');
    }
    return DynamicLibrary.process();
  }

  final DynamicLibrary _lib;
  late final _FreeStringDart _freeString;
  late final _DirTimeTzDart _getState;
  late final _DirJsonTimeDart _queryBookmarks;
  late final _DirJsonTimeDart _addBookmark;
  late final _DirJsonTimeDart _updateBookmark;
  late final _DirJsonTimeDart _batchBookmarks;
  late final _DirTimeDart _emptyTrash;
  late final _DirJsonTimeDart _createCollection;
  late final _DirJsonTimeDart _deleteCollection;
  late final _DirJsonTimeDart _updateSettings;
  late final _DirJsonTimeDart _updateCompanion;
  late final _DirSeedTimeDart _randomizeCompanion;
  late final _DirTimeDart _undoCompanion;
  late final _ZeroArgDart _getPresets;
  late final _TwoStrDart _extractMetadata;
  late final _OneStrDart _normalizeUrl;
  late final _DirTimeDart _exportBackup;
  late final _OneStrDart _previewBackup;
  late final _DirJsonTimeDart _restoreBackup;
  late final _DirTimeDart _clearPreviewCacheMeta;
  late final _DirTimeDart _restoreLegacy;

  RustBridge() : _lib = _openLibrary() {
    _freeString = _lib
        .lookup<NativeFunction<_FreeStringNative>>('sakulink_free_string')
        .asFunction();
    _getState = _lib
        .lookup<NativeFunction<_DirTimeTzNative>>('sakulink_get_state')
        .asFunction();
    _queryBookmarks = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>('sakulink_query_bookmarks')
        .asFunction();
    _addBookmark = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>('sakulink_add_bookmark')
        .asFunction();
    _updateBookmark = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>('sakulink_update_bookmark')
        .asFunction();
    _batchBookmarks = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>('sakulink_batch_bookmarks')
        .asFunction();
    _emptyTrash = _lib
        .lookup<NativeFunction<_DirTimeNative>>('sakulink_empty_trash')
        .asFunction();
    _createCollection = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>(
            'sakulink_create_collection')
        .asFunction();
    _deleteCollection = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>(
            'sakulink_delete_collection')
        .asFunction();
    _updateSettings = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>('sakulink_update_settings')
        .asFunction();
    _updateCompanion = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>(
            'sakulink_update_companion')
        .asFunction();
    _randomizeCompanion = _lib
        .lookup<NativeFunction<_DirSeedTimeNative>>(
            'sakulink_randomize_companion')
        .asFunction();
    _undoCompanion = _lib
        .lookup<NativeFunction<_DirTimeNative>>('sakulink_undo_companion')
        .asFunction();
    _getPresets = _lib
        .lookup<NativeFunction<_ZeroArgNative>>('sakulink_get_presets')
        .asFunction();
    _extractMetadata = _lib
        .lookup<NativeFunction<_TwoStrNative>>('sakulink_extract_metadata')
        .asFunction();
    _normalizeUrl = _lib
        .lookup<NativeFunction<_OneStrNative>>('sakulink_normalize_url')
        .asFunction();
    _exportBackup = _lib
        .lookup<NativeFunction<_DirTimeNative>>('sakulink_export_backup')
        .asFunction();
    _previewBackup = _lib
        .lookup<NativeFunction<_OneStrNative>>('sakulink_preview_backup')
        .asFunction();
    _restoreBackup = _lib
        .lookup<NativeFunction<_DirJsonTimeNative>>('sakulink_restore_backup')
        .asFunction();
    _clearPreviewCacheMeta = _lib
        .lookup<NativeFunction<_DirTimeNative>>(
            'sakulink_clear_preview_cache_meta')
        .asFunction();
    _restoreLegacy = _lib
        .lookup<NativeFunction<_DirTimeNative>>('sakulink_restore_legacy')
        .asFunction();
  }

  dynamic _consumeResponse(Pointer<Utf8> ptr) {
    try {
      final text = ptr.toDartString();
      final decoded = jsonDecode(text) as Map<String, dynamic>;
      if (decoded['ok'] != true) {
        throw StateError((decoded['error'] as String?) ?? 'Terjadi kesalahan');
      }
      return decoded['data'];
    } finally {
      _freeString(ptr);
    }
  }

  int get _nowMs => DateTime.now().millisecondsSinceEpoch;
  int get _tzOffsetMinutes => DateTime.now().timeZoneOffset.inMinutes;

  AppStateData getState(String dataDir) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      final data =
          _consumeResponse(_getState(dirPtr, _nowMs, _tzOffsetMinutes));
      return AppStateData.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
    }
  }

  List<Bookmark> queryBookmarks(String dataDir, BookmarkQuery query) {
    final dirPtr = dataDir.toNativeUtf8();
    final q = query.copyWith(tzOffsetMinutes: _tzOffsetMinutes);
    final qPtr = jsonEncode(q.toJson()).toNativeUtf8();
    try {
      final data = _consumeResponse(_queryBookmarks(dirPtr, qPtr, _nowMs));
      return (data as List<dynamic>)
          .map((e) => Bookmark.fromJson(e as Map<String, dynamic>))
          .toList();
    } finally {
      malloc.free(dirPtr);
      malloc.free(qPtr);
    }
  }

  SaveBookmarkResult addBookmark(
    String dataDir, {
    required String url,
    String? title,
    String? description,
    String? imageUrl,
    String? cachedImagePath,
    String? collectionId,
    String? note,
  }) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode({
      'url': url,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'cached_image_path': cachedImagePath,
      'collection_id': collectionId,
      'note': note,
    }).toNativeUtf8();
    try {
      final data =
          _consumeResponse(_addBookmark(dirPtr, reqPtr, _nowMs))
              as Map<String, dynamic>;
      return SaveBookmarkResult(
        duplicate: (data['duplicate'] as bool?) ?? false,
        bookmark:
            Bookmark.fromJson(data['bookmark'] as Map<String, dynamic>),
      );
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  Bookmark updateBookmark(String dataDir, Map<String, dynamic> payload) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode(payload).toNativeUtf8();
    try {
      final data = _consumeResponse(_updateBookmark(dirPtr, reqPtr, _nowMs));
      return Bookmark.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  void deleteBookmarkForever(String dataDir, String id) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode({'id': id, 'delete_forever': true}).toNativeUtf8();
    try {
      _consumeResponse(_updateBookmark(dirPtr, reqPtr, _nowMs));
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  void batchBookmarks(
    String dataDir, {
    required List<String> ids,
    required String action,
    String? collectionId,
  }) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode({
      'ids': ids,
      'action': action,
      'collection_id': collectionId,
    }).toNativeUtf8();
    try {
      _consumeResponse(_batchBookmarks(dirPtr, reqPtr, _nowMs));
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  int emptyTrash(String dataDir) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      final data = _consumeResponse(_emptyTrash(dirPtr, _nowMs));
      return (data['removed'] as num?)?.toInt() ?? 0;
    } finally {
      malloc.free(dirPtr);
    }
  }

  CollectionFolder createCollection(
    String dataDir, {
    required String name,
    String? parentId,
    CompanionConfig? guardian,
  }) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode({
      'name': name,
      'parent_id': parentId,
      'guardian': guardian?.toJson(),
    }).toNativeUtf8();
    try {
      final data = _consumeResponse(_createCollection(dirPtr, reqPtr, _nowMs));
      return CollectionFolder.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  void deleteCollection(String dataDir, String collectionId) {
    final dirPtr = dataDir.toNativeUtf8();
    final idPtr = collectionId.toNativeUtf8();
    try {
      _consumeResponse(_deleteCollection(dirPtr, idPtr, _nowMs));
    } finally {
      malloc.free(dirPtr);
      malloc.free(idPtr);
    }
  }

  AppSettings updateSettings(
    String dataDir, {
    String? themeMode,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool updateActiveDestination = false,
    String? activeDestinationId,
    String? roomScene,
    String? language,
  }) {
    final dirPtr = dataDir.toNativeUtf8();
    final map = <String, dynamic>{};
    if (themeMode != null) map['theme_mode'] = themeMode;
    if (soundEnabled != null) map['sound_enabled'] = soundEnabled;
    if (hapticsEnabled != null) map['haptics_enabled'] = hapticsEnabled;
    if (updateActiveDestination) {
      map['active_destination_id'] = activeDestinationId;
    }
    if (roomScene != null) map['room_scene'] = roomScene;
    if (language != null) map['language'] = language;
    final reqPtr = jsonEncode(map).toNativeUtf8();
    try {
      final data = _consumeResponse(_updateSettings(dirPtr, reqPtr, _nowMs));
      return AppSettings.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  CompanionHistory updateCompanion(
    String dataDir, {
    required String target,
    String? collectionId,
    required CompanionConfig companion,
  }) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode({
      'target': target,
      'collection_id': collectionId,
      'companion': companion.toJson(),
    }).toNativeUtf8();
    try {
      final data = _consumeResponse(_updateCompanion(dirPtr, reqPtr, _nowMs));
      return CompanionHistory.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  CompanionHistory randomizeCompanion(String dataDir, int seed) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      final data =
          _consumeResponse(_randomizeCompanion(dirPtr, seed, _nowMs));
      return CompanionHistory.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
    }
  }

  CompanionHistory undoCompanion(String dataDir) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      final data = _consumeResponse(_undoCompanion(dirPtr, _nowMs));
      return CompanionHistory.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(dirPtr);
    }
  }

  List<CompanionConfig> getPresets() {
    final data = _consumeResponse(_getPresets());
    return (data as List<dynamic>)
        .map((e) => CompanionConfig.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  LinkMetadata extractMetadata(String html, String url) {
    final htmlPtr = html.toNativeUtf8();
    final urlPtr = url.toNativeUtf8();
    try {
      final data = _consumeResponse(_extractMetadata(htmlPtr, urlPtr));
      return LinkMetadata.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(htmlPtr);
      malloc.free(urlPtr);
    }
  }

  Map<String, String> normalizeUrl(String rawUrl) {
    final urlPtr = rawUrl.toNativeUtf8();
    try {
      final data = _consumeResponse(_normalizeUrl(urlPtr)) as Map<String, dynamic>;
      return {
        'url': (data['url'] as String?) ?? rawUrl,
        'domain': (data['domain'] as String?) ?? '',
      };
    } finally {
      malloc.free(urlPtr);
    }
  }

  String exportBackup(String dataDir) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      final data = _consumeResponse(_exportBackup(dirPtr, _nowMs));
      return (data['json'] as String?) ?? '';
    } finally {
      malloc.free(dirPtr);
    }
  }

  BackupPreview previewBackup(String backupJson) {
    final ptr = backupJson.toNativeUtf8();
    try {
      final data = _consumeResponse(_previewBackup(ptr));
      return BackupPreview.fromJson(data as Map<String, dynamic>);
    } finally {
      malloc.free(ptr);
    }
  }

  Map<String, int> restoreBackup(
    String dataDir, {
    required String backupJson,
    required String mode,
  }) {
    final dirPtr = dataDir.toNativeUtf8();
    final reqPtr = jsonEncode({
      'backup_json': backupJson,
      'mode': mode,
    }).toNativeUtf8();
    try {
      final data = _consumeResponse(_restoreBackup(dirPtr, reqPtr, _nowMs));
      return {
        'bookmarks': (data['bookmarks'] as num?)?.toInt() ?? 0,
        'collections': (data['collections'] as num?)?.toInt() ?? 0,
      };
    } finally {
      malloc.free(dirPtr);
      malloc.free(reqPtr);
    }
  }

  void clearPreviewCacheMeta(String dataDir) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      _consumeResponse(_clearPreviewCacheMeta(dirPtr, _nowMs));
    } finally {
      malloc.free(dirPtr);
    }
  }

  Map<String, int> restoreLegacy(String dataDir) {
    final dirPtr = dataDir.toNativeUtf8();
    try {
      final data = _consumeResponse(_restoreLegacy(dirPtr, _nowMs));
      return {
        'bookmarks': (data['bookmarks'] as num?)?.toInt() ?? 0,
        'collections': (data['collections'] as num?)?.toInt() ?? 0,
      };
    } finally {
      malloc.free(dirPtr);
    }
  }
}
