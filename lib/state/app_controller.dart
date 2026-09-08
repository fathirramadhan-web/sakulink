import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/services/link_preview_service.dart';
import 'package:sakulink/services/platform_service.dart';
import 'package:sakulink/services/rust_bridge.dart';

enum CompanionMood {
  sleeping,
  idle,
  happy,
  eating,
  dancing,
  confused,
  angry,
  dizzy,
}

class AppController extends ChangeNotifier {
  final RustBridge bridge;
  final PlatformService platform;
  late final LinkPreviewService previewService;

  String? _dataDir;
  bool _initialized = false;
  bool _disposed = false;
  bool _isSavingLink = false;
  int _currentTab = 0;

  AppStateData _state = AppStateData(
    settings: const AppSettings(
      themeMode: 'system',
      soundEnabled: false,
      hapticsEnabled: true,
      activeDestinationId: null,
    ),
    companion: CompanionHistory(
      current: const CompanionConfig(
        name: 'Kantong Saku',
        bodyShape: 'kantong',
        eyeStyle: 'berbinar',
        accessory: 'tunas',
        colorId: 'terakota',
        textureId: 'halus',
      ),
      undoStack: const [],
      inboxGuardian: const CompanionConfig(
        name: 'Kendi Masuk',
        bodyShape: 'kendi',
        eyeStyle: 'berbinar',
        accessory: 'embun',
        colorId: 'sage',
        textureId: 'tanah_liat',
      ),
    ),
    collections: const [],
    stats: const SummaryStats(
      totalSaved: 0,
      favorites: 0,
      collections: 0,
      savedToday: 0,
      unread: 0,
      trashCount: 0,
      archivedCount: 0,
      inboxCount: 0,
    ),
    recentBookmarks: const [],
    legacy: const LegacySnapshotInfo(
      hasSnapshot: false,
      capturedAt: null,
      bookmarkCount: 0,
      collectionCount: 0,
    ),
  );

  List<Bookmark> _bookmarks = const [];
  BookmarkQuery _query = const BookmarkQuery();
  bool _isSelecting = false;
  final Set<String> _selectedIds = {};

  CompanionMood _mood = CompanionMood.sleeping;
  String _companionMessage = 'Zzz... istirahat sebentar.';
  Timer? _moodTimer;
  Timer? _sleepTimer;
  Timer? _danceBeatTimer;

  double _companionOffset = 0.0;
  bool _companionFacingRight = true;
  bool _isDancing = false;

  int _eatEventTick = 0;
  String _eatingDomain = '';

  int _duplicateEventTick = 0;
  Bookmark? _duplicateBookmark;

  int _angryEventTick = 0;
  int _dizzyEventTick = 0;
  int _rapidTapCount = 0;
  DateTime? _lastTapAt;

  final Duration sleepTimeout;

  String? _toastMessage;
  Timer? _toastTimer;
  String? _pendingSharedUrl;
  bool _focusHomeInputRequested = false;

  AppController({
    RustBridge? bridge,
    PlatformService? platform,
    LinkPreviewService? previewService,
    String? overrideDataDir,
    this.sleepTimeout = const Duration(seconds: 10),
  })  : bridge = bridge ?? RustBridge(),
        platform = platform ?? PlatformService(),
        _dataDir = overrideDataDir {
    this.previewService = previewService ?? LinkPreviewService(this.bridge);
  }

  bool get initialized => _initialized;
  bool get isSavingLink => _isSavingLink;
  int get currentTab => _currentTab;
  AppStateData get state => _state;
  AppSettings get settings => _state.settings;
  String get language => _state.settings.language;
  AppStrings get tr => AppStrings(language);
  CompanionHistory get companion => _state.companion;
  List<CollectionFolder> get collections => _state.collections;
  SummaryStats get stats => _state.stats;
  List<Bookmark> get recentBookmarks => _state.recentBookmarks;
  LegacySnapshotInfo get legacy => _state.legacy;
  List<Bookmark> get bookmarks => _bookmarks;
  BookmarkQuery get query => _query;
  bool get isSelecting => _isSelecting;
  Set<String> get selectedIds => _selectedIds;
  CompanionMood get mood => _mood;
  String get companionMessage => _companionMessage;
  double get companionOffset => _companionOffset;
  bool get companionFacingRight => _companionFacingRight;
  bool get isDancing => _isDancing;
  int get eatEventTick => _eatEventTick;
  String get eatingDomain => _eatingDomain;
  int get duplicateEventTick => _duplicateEventTick;
  Bookmark? get duplicateBookmark => _duplicateBookmark;
  int get angryEventTick => _angryEventTick;
  int get dizzyEventTick => _dizzyEventTick;
  int get rapidTapCount => _rapidTapCount;
  String? get toastMessage => _toastMessage;
  String? get pendingSharedUrl => _pendingSharedUrl;
  bool get focusHomeInputRequested => _focusHomeInputRequested;

  List<Bookmark> get todayBookmarks {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return _state.recentBookmarks.where((b) {
      final dt = DateTime.fromMillisecondsSinceEpoch(b.createdAt);
      return dt.isAfter(startOfDay) || dt.isAtSameMomentAs(startOfDay);
    }).toList();
  }

  ThemeMode get themeMode {
    switch (_state.settings.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> init() async {
    if (_initialized || _disposed) return;
    if (_dataDir == null) {
      final dir = await getApplicationSupportDirectory();
      if (_disposed) return;
      _dataDir = '${dir.path}/sakulink_data';
    }
    _refreshAll();
    _companionMessage = _defaultMessageForMood(_mood);
    _initialized = true;
    _scheduleSleep();
    platform.listenForSharedIntent(checkSharedIntent);
    notifyListeners();
    await checkSharedIntent();
  }

  String _extractSharedTarget(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(
      r'https?://[^\s<>"]+',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (match == null) return trimmed;
    var url = match.group(0)!;
    while (url.isNotEmpty && '.,;:!?'.contains(url[url.length - 1])) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  Future<void> checkSharedIntent() async {
    if (_disposed) return;
    final text = await platform.consumeSharedText();
    if (_disposed) return;
    if (text != null && text.trim().isNotEmpty) {
      _pendingSharedUrl = _extractSharedTarget(text);
      _currentTab = 0;
      notifyListeners();
    }
  }

  String? takePendingSharedUrl() {
    final val = _pendingSharedUrl;
    _pendingSharedUrl = null;
    return val;
  }

  bool takeFocusHomeInputRequest() {
    final val = _focusHomeInputRequested;
    _focusHomeInputRequested = false;
    return val;
  }

  void _refreshAll() {
    final dir = _dataDir;
    if (dir == null) return;
    _state = bridge.getState(dir);
    if (_query.collectionId != null &&
        !_state.collections.any((c) => c.id == _query.collectionId)) {
      _query = _query.copyWith(collectionId: () => null);
    }
    _bookmarks = bridge.queryBookmarks(dir, _query);
    _selectedIds.removeWhere((id) => !_bookmarks.any((b) => b.id == id));
  }

  void setTab(int index) {
    if (_currentTab == index) return;
    _currentTab = index;
    _isSelecting = false;
    _selectedIds.clear();
    if (index == 1) {
      _refreshAll();
    }
    notifyListeners();
  }

  void jumpToHomeForNewLink() {
    _focusHomeInputRequested = true;
    _currentTab = 0;
    notifyListeners();
  }

  void jumpToSavedFilter({
    String scope = 'all',
    String status = 'all',
    String? collectionId,
  }) {
    _query = _query.copyWith(
      scope: scope,
      status: status,
      collectionId: () => collectionId,
      search: '',
    );
    _isSelecting = false;
    _selectedIds.clear();
    _currentTab = 1;
    _refreshAll();
    notifyListeners();
  }

  void updateQuery({
    String? search,
    String? scope,
    String? status,
    String? sort,
    String? Function()? collectionId,
  }) {
    _query = _query.copyWith(
      search: search,
      scope: scope,
      status: status,
      sort: sort,
      collectionId: collectionId,
    );
    _isSelecting = false;
    _selectedIds.clear();
    _refreshAll();
    notifyListeners();
  }

  void resetFilters() {
    _query = const BookmarkQuery();
    _isSelecting = false;
    _selectedIds.clear();
    _refreshAll();
    notifyListeners();
  }

  int countBookmarksForQuery(BookmarkQuery query) {
    final dir = _dataDir;
    if (dir == null) return 0;
    return bridge.queryBookmarks(dir, query).length;
  }

  /// Looks up the latest bookmark state regardless of active Saved filters.
  Bookmark? bookmarkById(String id, {bool? isArchived}) {
    final inFiltered = _bookmarks.where((b) => b.id == id).firstOrNull;
    if (inFiltered != null) return inFiltered;
    final inRecent = _state.recentBookmarks.where((b) => b.id == id).firstOrNull;
    if (inRecent != null) return inRecent;
    final dir = _dataDir;
    if (dir == null) return null;
    final primaryScope = isArchived == true ? 'archived' : 'all';
    final secondaryScope = isArchived == true ? 'all' : 'archived';
    for (final scope in [primaryScope, secondaryScope, 'trash']) {
      final hit = bridge
          .queryBookmarks(dir, BookmarkQuery(scope: scope))
          .where((b) => b.id == id)
          .firstOrNull;
      if (hit != null) return hit;
    }
    return null;
  }

  void toggleSelectionMode() {
    _isSelecting = !_isSelecting;
    if (!_isSelecting) {
      _selectedIds.clear();
    }
    notifyListeners();
  }

  void toggleBookmarkSelected(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    notifyListeners();
  }

  void showToast(String message) {
    if (_disposed) return;
    _toastTimer?.cancel();
    _toastMessage = message;
    notifyListeners();
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (_disposed) return;
      _toastMessage = null;
      notifyListeners();
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _toastMessage = null;
    notifyListeners();
  }

  void moveCompanionLeft() {
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    platform.playTone('tap', enabled: settings.soundEnabled);
    _companionFacingRight = false;
    _companionOffset = (_companionOffset - 0.34).clamp(-0.85, 0.85);
    if (!_isDancing) {
      _mood = CompanionMood.happy;
      _companionMessage = tr.moodMoveLeft;
      _scheduleIdleReturn();
      _scheduleSleep();
    }
    notifyListeners();
  }

  void moveCompanionRight() {
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    platform.playTone('tap', enabled: settings.soundEnabled);
    _companionFacingRight = true;
    _companionOffset = (_companionOffset + 0.34).clamp(-0.85, 0.85);
    if (!_isDancing) {
      _mood = CompanionMood.happy;
      _companionMessage = tr.moodMoveRight;
      _scheduleIdleReturn();
      _scheduleSleep();
    }
    notifyListeners();
  }

  void toggleDance() {
    _isDancing = !_isDancing;
    _moodTimer?.cancel();
    _sleepTimer?.cancel();
    _danceBeatTimer?.cancel();
    platform.hapticLight(enabled: settings.hapticsEnabled);
    if (_isDancing) {
      _mood = CompanionMood.dancing;
      _companionMessage = tr.moodDanceStart;
      platform.playTone('pet', enabled: settings.soundEnabled);
      _danceBeatTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
        if (_isDancing && settings.soundEnabled) {
          platform.playTone('tap', enabled: true);
        }
      });
    } else {
      _mood = CompanionMood.idle;
      _companionMessage = tr.moodDanceStop;
      _scheduleIdleReturn();
      _scheduleSleep();
    }
    notifyListeners();
  }

  void _stopDancingIfNeeded() {
    if (_isDancing) {
      _isDancing = false;
      _danceBeatTimer?.cancel();
    }
  }

  void _scheduleIdleReturn() {
    _moodTimer?.cancel();
    if (_disposed) return;
    _moodTimer = Timer(const Duration(seconds: 4), () {
      if (_disposed || _isDancing) return;
      _mood = CompanionMood.idle;
      _companionMessage = tr.moodIdleReady;
      notifyListeners();
    });
  }

  void _scheduleSleep() {
    _sleepTimer?.cancel();
    if (_disposed || _isDancing) return;
    _sleepTimer = Timer(sleepTimeout, () {
      if (_disposed || _isDancing || _isSavingLink) return;
      _moodTimer?.cancel();
      _rapidTapCount = 0;
      _mood = CompanionMood.sleeping;
      _companionMessage = tr.moodSleep;
      notifyListeners();
    });
  }

  String _defaultMessageForMood(CompanionMood m) {
    switch (m) {
      case CompanionMood.sleeping:
        return tr.moodSleep;
      case CompanionMood.idle:
        return tr.moodIdleReady;
      case CompanionMood.happy:
        return tr.moodTapHappy;
      case CompanionMood.eating:
        return tr.moodEating;
      case CompanionMood.dancing:
        return tr.moodDanceStart;
      case CompanionMood.confused:
        return tr.moodDuplicate;
      case CompanionMood.angry:
        return tr.moodAngryFirst;
      case CompanionMood.dizzy:
        return tr.moodDizzy;
    }
  }

  void tapCompanion() {
    final now = DateTime.now();
    if (_lastTapAt != null &&
        now.difference(_lastTapAt!) <= const Duration(milliseconds: 900)) {
      _rapidTapCount++;
    } else {
      _rapidTapCount = 1;
    }
    _lastTapAt = now;

    if (_rapidTapCount >= 6) {
      _rapidTapCount = 0;
      _stopDancingIfNeeded();
      _mood = CompanionMood.dizzy;
      _dizzyEventTick++;
      _companionMessage = tr.moodDizzy;
      platform.hapticLight(enabled: settings.hapticsEnabled);
      platform.playTone('save', enabled: settings.soundEnabled);
      notifyListeners();
      _scheduleIdleReturn();
      _scheduleSleep();
      return;
    }

    if (_rapidTapCount >= 3) {
      _stopDancingIfNeeded();
      _mood = CompanionMood.angry;
      _angryEventTick++;
      _companionMessage =
          _rapidTapCount == 3 ? tr.moodAngryFirst : tr.moodAngrySecond;
      platform.hapticLight(enabled: settings.hapticsEnabled);
      platform.playTone('tap', enabled: settings.soundEnabled);
      notifyListeners();
      _scheduleIdleReturn();
      _scheduleSleep();
      return;
    }

    platform.hapticLight(enabled: settings.hapticsEnabled);
    platform.playTone('tap', enabled: settings.soundEnabled);
    if (_isDancing) {
      _companionMessage = tr.moodTapDancing;
      notifyListeners();
      return;
    }
    if (_mood == CompanionMood.sleeping) {
      _mood = CompanionMood.idle;
      _companionMessage = tr.moodWakeUp;
    } else {
      _mood = CompanionMood.happy;
      _companionMessage = tr.moodTapHappy;
    }
    notifyListeners();
    _scheduleIdleReturn();
    _scheduleSleep();
  }

  void petCompanion() {
    _rapidTapCount = 0;
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    platform.playTone('pet', enabled: settings.soundEnabled);
    _stopDancingIfNeeded();
    _mood = CompanionMood.happy;
    _companionMessage = tr.moodPetHappy;
    notifyListeners();
    _scheduleIdleReturn();
    _scheduleSleep();
  }

  void clearDuplicateShowcase() {
    _duplicateBookmark = null;
    notifyListeners();
  }

  void toggleThemeQuick(Brightness platformBrightness) {
    final currentlyDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && platformBrightness == Brightness.dark);
    setThemeMode(currentlyDark ? 'light' : 'dark');
  }

  void setThemeMode(String mode) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateSettings(dir, themeMode: mode);
    _refreshAll();
    notifyListeners();
  }

  void setSoundEnabled(bool enabled) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateSettings(dir, soundEnabled: enabled);
    _refreshAll();
    if (enabled) {
      platform.playTone('tap', enabled: true);
    }
    notifyListeners();
  }

  void setHapticsEnabled(bool enabled) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateSettings(dir, hapticsEnabled: enabled);
    _refreshAll();
    if (enabled) {
      platform.hapticLight(enabled: true);
    }
    notifyListeners();
  }

  void setActiveDestination(String? collectionId) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateSettings(
      dir,
      updateActiveDestination: true,
      activeDestinationId: collectionId,
    );
    _refreshAll();
    notifyListeners();
  }

  void setLanguage(String nextLanguage) {
    final dir = _dataDir;
    if (dir == null) return;
    final normalized = nextLanguage == 'en' ? 'en' : 'id';
    if (settings.language == normalized) return;
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    bridge.updateSettings(dir, language: normalized);
    _refreshAll();
    _companionMessage = _defaultMessageForMood(_mood);
    showToast(tr.toastLanguageChanged(settings.language));
    notifyListeners();
  }

  void setRoomScene(String sceneId) {
    final dir = _dataDir;
    if (dir == null) return;
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    bridge.updateSettings(dir, roomScene: sceneId);
    _refreshAll();
    showToast(
      tr.toastBackdropSelected(
        RoomSceneOption.labelFor(sceneId, language: language),
      ),
    );
    notifyListeners();
  }

  Future<SaveBookmarkResult?> saveLink(
    String rawUrl, {
    VoidCallback? onAccepted,
  }) async {
    final dir = _dataDir;
    if (dir == null || _isSavingLink) return null;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;

    String normalizedUrl;
    String domain;
    try {
      final norm = bridge.normalizeUrl(trimmed);
      normalizedUrl = norm['url'] ?? trimmed;
      domain = norm['domain'] ?? '';
    } catch (e) {
      showToast(tr.localizeError(e.toString()));
      return null;
    }

    _stopDancingIfNeeded();
    _moodTimer?.cancel();

    final destId = settings.activeDestinationId;
    final result = bridge.addBookmark(
      dir,
      url: normalizedUrl,
      title: domain.isEmpty ? normalizedUrl : domain,
      collectionId: destId,
    );

    if (result.duplicate) {
      _mood = CompanionMood.confused;
      _companionMessage = tr.moodDuplicate;
      _duplicateBookmark = result.bookmark;
      _duplicateEventTick++;
      platform.hapticSelect(enabled: settings.hapticsEnabled);
      platform.playTone('tap', enabled: settings.soundEnabled);
      showToast(tr.toastDuplicate);
      notifyListeners();
      _scheduleIdleReturn();
      _scheduleSleep();
      return result;
    }

    _isSavingLink = true;
    _eatingDomain = domain.isEmpty ? normalizedUrl : domain;
    _eatEventTick++;
    _mood = CompanionMood.eating;
    _companionMessage = tr.moodEating;
    onAccepted?.call();
    platform.hapticLight(enabled: settings.hapticsEnabled);
    platform.playTone('save', enabled: settings.soundEnabled);
    _refreshAll();
    notifyListeners();

    final destName = collectionNameForId(destId);
    showToast(tr.toastSavedTo(destName));

    try {
      final meta = await previewService.fetchMetadata(normalizedUrl);
      if (_disposed) return result;
      var cachedPath = '';
      if (meta.imageUrl.isNotEmpty) {
        cachedPath = await previewService.downloadPreviewImage(
          dir,
          result.bookmark.id,
          meta.imageUrl,
        );
      }
      if (_disposed) return result;
      final latestBeforeMeta = bookmarkById(result.bookmark.id);
      if (latestBeforeMeta != null) {
        final payload = <String, dynamic>{
          'id': result.bookmark.id,
          'description': meta.description,
          'image_url': meta.imageUrl,
          'cached_image_path': cachedPath,
        };
        if (latestBeforeMeta.title == result.bookmark.title) {
          payload['title'] = meta.title;
        }
        bridge.updateBookmark(dir, payload);
        _refreshAll();
      }
    } catch (_) {
    } finally {
      _isSavingLink = false;
      if (!_disposed) {
        _moodTimer = Timer(const Duration(milliseconds: 1800), () {
          if (_disposed) return;
          _mood = CompanionMood.happy;
          _companionMessage = tr.moodSavedHappy;
          notifyListeners();
          _scheduleIdleReturn();
          _scheduleSleep();
        });
        notifyListeners();
      }
    }
    return result;
  }

  void toggleFavorite(Bookmark bm) {
    final dir = _dataDir;
    if (dir == null) return;
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    bridge.updateBookmark(dir, {
      'id': bm.id,
      'is_favorite': !bm.isFavorite,
    });
    _refreshAll();
    notifyListeners();
  }

  void toggleRead(Bookmark bm) {
    final dir = _dataDir;
    if (dir == null) return;
    final nextRead = !bm.isRead;
    bridge.updateBookmark(dir, {
      'id': bm.id,
      'is_read': nextRead,
    });
    _refreshAll();
    showToast(tr.toastReadMarked(nextRead));
    notifyListeners();
  }

  void updateBookmarkDetails(
    String id, {
    required String title,
    required String note,
    required String? collectionId,
  }) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateBookmark(dir, {
      'id': id,
      'title': title,
      'note': note,
      'collection_id': collectionId,
    });
    _refreshAll();
    showToast(tr.toastDetailsSaved);
    notifyListeners();
  }

  void moveBookmarkToCollection(String id, String? collectionId) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateBookmark(dir, {
      'id': id,
      'collection_id': collectionId,
      'is_archived': false,
    });
    _refreshAll();
    showToast(tr.toastMoved);
    notifyListeners();
  }

  void archiveBookmark(Bookmark bm, {required bool archive}) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateBookmark(dir, {
      'id': bm.id,
      'is_archived': archive,
    });
    _refreshAll();
    showToast(tr.toastArchived(archive));
    notifyListeners();
  }

  void moveToTrash(String id) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateBookmark(dir, {
      'id': id,
      'move_to_trash': true,
    });
    _refreshAll();
    showToast(tr.toastMovedToTrash);
    notifyListeners();
  }

  void restoreFromTrash(String id) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateBookmark(dir, {
      'id': id,
      'restore_from_trash': true,
    });
    _refreshAll();
    showToast(tr.toastRestoredFromTrash);
    notifyListeners();
  }

  void deleteBookmarkForever(String id) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.deleteBookmarkForever(dir, id);
    _refreshAll();
    showToast(tr.toastDeletedForever);
    notifyListeners();
  }

  void runBatchAction(String action, {String? collectionId}) {
    final dir = _dataDir;
    if (dir == null || _selectedIds.isEmpty) return;
    final count = _selectedIds.length;
    bridge.batchBookmarks(
      dir,
      ids: _selectedIds.toList(),
      action: action,
      collectionId: collectionId,
    );
    _isSelecting = false;
    _selectedIds.clear();
    _refreshAll();
    switch (action) {
      case 'move':
        showToast(tr.toastBatchMoved(count));
        break;
      case 'archive':
        showToast(tr.toastBatchArchived(count));
        break;
      case 'unarchive':
        showToast(tr.toastBatchUnarchived(count));
        break;
      case 'trash':
        showToast(tr.toastBatchTrashed(count));
        break;
      case 'restore':
        showToast(tr.toastBatchRestored(count));
        break;
      case 'delete_forever':
        showToast(tr.toastBatchDeletedForever(count));
        break;
    }
    notifyListeners();
  }

  void emptyTrash() {
    final dir = _dataDir;
    if (dir == null) return;
    final removed = bridge.emptyTrash(dir);
    _refreshAll();
    showToast(tr.toastTrashEmptied(removed));
    notifyListeners();
  }

  CollectionFolder? createCollection({
    required String name,
    String? parentId,
    CompanionConfig? guardian,
  }) {
    final dir = _dataDir;
    if (dir == null) return null;
    try {
      final created = bridge.createCollection(
        dir,
        name: name,
        parentId: parentId,
        guardian: guardian,
      );
      _refreshAll();
      showToast(tr.toastCollectionCreated(created.name));
      notifyListeners();
      return created;
    } catch (e) {
      showToast(tr.localizeError(e.toString()));
      return null;
    }
  }

  void deleteCollection(String collectionId) {
    final dir = _dataDir;
    if (dir == null) return;
    final deletedIds = <String>{
      collectionId,
      for (final col in collections)
        if (col.parentId == collectionId) col.id,
    };
    bridge.deleteCollection(dir, collectionId);
    if (_query.collectionId != null && deletedIds.contains(_query.collectionId)) {
      _query = _query.copyWith(collectionId: () => null);
    }
    _refreshAll();
    showToast(tr.toastCollectionDeleted);
    notifyListeners();
  }

  void saveCompanion(
    CompanionConfig config, {
    String target = 'home',
    String? collectionId,
  }) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.updateCompanion(
      dir,
      target: target,
      collectionId: collectionId,
      companion: config,
    );
    _refreshAll();
    showToast(tr.toastBuddySaved(config.name));
    notifyListeners();
  }

  void randomizeCompanion() {
    final dir = _dataDir;
    if (dir == null) return;
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    bridge.randomizeCompanion(dir, DateTime.now().microsecondsSinceEpoch);
    _refreshAll();
    notifyListeners();
  }

  void undoCompanion() {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.undoCompanion(dir);
    _refreshAll();
    notifyListeners();
  }

  List<CompanionConfig> getCompanionPresets() {
    return bridge.getPresets();
  }

  String generateBackupJson() {
    final dir = _dataDir;
    if (dir == null) return '';
    return bridge.exportBackup(dir);
  }

  BackupPreview previewBackupJson(String raw) {
    final preview = bridge.previewBackup(raw);
    if (!preview.valid && preview.error != null) {
      return BackupPreview(
        valid: false,
        exportedAt: preview.exportedAt,
        bookmarkCount: preview.bookmarkCount,
        collectionCount: preview.collectionCount,
        companionName: preview.companionName,
        error: tr.localizeError(preview.error!),
      );
    }
    return preview;
  }

  void applyBackupJson(String raw, String mode) {
    final dir = _dataDir;
    if (dir == null) return;
    try {
      final res = bridge.restoreBackup(dir, backupJson: raw, mode: mode);
      _refreshAll();
      showToast(
        tr.toastBackupApplied(
          res['bookmarks'] ?? 0,
          res['collections'] ?? 0,
        ),
      );
      notifyListeners();
    } catch (e) {
      showToast(tr.localizeError(e.toString()));
    }
  }

  Future<void> clearServerPreviewCache() async {
    final dir = _dataDir;
    if (dir == null || _disposed) return;
    await previewService.clearCachedPreviews(dir);
    if (_disposed) return;
    _refreshAll();
    showToast(tr.toastCacheCleared);
    notifyListeners();
  }

  void restoreLegacySnapshot() {
    final dir = _dataDir;
    if (dir == null) return;
    try {
      final res = bridge.restoreLegacy(dir);
      _refreshAll();
      showToast(
        tr.toastLegacyRestored(
          res['bookmarks'] ?? 0,
          res['collections'] ?? 0,
        ),
      );
      notifyListeners();
    } catch (e) {
      showToast(tr.localizeError(e.toString()));
    }
  }

  String collectionNameForId(String? id) {
    if (id == null) return tr.inbox;
    for (final c in collections) {
      if (c.id == id) return c.name;
    }
    return tr.inbox;
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _moodTimer?.cancel();
    _sleepTimer?.cancel();
    _danceBeatTimer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }
}
