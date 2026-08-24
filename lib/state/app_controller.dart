import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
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
    if (_initialized) return;
    if (_dataDir == null) {
      final dir = await getApplicationSupportDirectory();
      _dataDir = '${dir.path}/sakulink_data';
    }
    _refreshAll();
    _initialized = true;
    _scheduleSleep();
    platform.listenForSharedIntent(checkSharedIntent);
    notifyListeners();
    await checkSharedIntent();
  }

  Future<void> checkSharedIntent() async {
    final text = await platform.consumeSharedText();
    if (text != null && text.trim().isNotEmpty) {
      _pendingSharedUrl = text.trim();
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
    _toastTimer?.cancel();
    _toastMessage = message;
    notifyListeners();
    _toastTimer = Timer(const Duration(seconds: 3), () {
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
      _companionMessage = 'Tap, tap! Jalan ke kiri.';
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
      _companionMessage = 'Tap, tap! Melangkah ke kanan.';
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
      _companionMessage = 'La la la~ ayo menari!';
      platform.playTone('pet', enabled: settings.soundEnabled);
      _danceBeatTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
        if (_isDancing && settings.soundEnabled) {
          platform.playTone('tap', enabled: true);
        }
      });
    } else {
      _mood = CompanionMood.idle;
      _companionMessage = 'Huff... seru sekali menari!';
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
    _moodTimer = Timer(const Duration(seconds: 4), () {
      if (_isDancing) return;
      _mood = CompanionMood.idle;
      _companionMessage = 'Siap menjaga temuan barumu.';
      notifyListeners();
    });
  }

  void _scheduleSleep() {
    _sleepTimer?.cancel();
    if (_isDancing) return;
    _sleepTimer = Timer(sleepTimeout, () {
      if (_isDancing || _isSavingLink) return;
      _moodTimer?.cancel();
      _rapidTapCount = 0;
      _mood = CompanionMood.sleeping;
      _companionMessage = 'Zzz... istirahat sebentar.';
      notifyListeners();
    });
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
      _companionMessage = 'Waaah!! Pusing tujuh keliling! Ampun!!';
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
      _companionMessage = _rapidTapCount == 3
          ? 'Hei! Jangan dicolek terus dong!'
          : 'Hmph! Awas ya kalau dilanjut lagi!';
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
      _companionMessage = 'Asyik! Musiknya bikin semangat!';
      notifyListeners();
      return;
    }
    if (_mood == CompanionMood.sleeping) {
      _mood = CompanionMood.idle;
      _companionMessage = 'Hai! Ada link menarik hari ini?';
    } else {
      _mood = CompanionMood.happy;
      _companionMessage = 'Senang dijaga bersama kamu!';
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
    _companionMessage = 'Heh... geli tapi nyaman!';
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

  void setRoomScene(String sceneId) {
    final dir = _dataDir;
    if (dir == null) return;
    platform.hapticSelect(enabled: settings.hapticsEnabled);
    bridge.updateSettings(dir, roomScene: sceneId);
    _refreshAll();
    showToast('Latar "${RoomSceneOption.labelFor(sceneId)}" dipilih.');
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
      showToast(e.toString().replaceFirst('Bad state: ', ''));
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
      _companionMessage = 'Eh? Link ini sudah tersimpan!';
      _duplicateBookmark = result.bookmark;
      _duplicateEventTick++;
      platform.hapticSelect(enabled: settings.hapticsEnabled);
      platform.playTone('tap', enabled: settings.soundEnabled);
      showToast('Link sudah ada di sakumu. Menampilkan temuan yang sama.');
      notifyListeners();
      _scheduleIdleReturn();
      _scheduleSleep();
      return result;
    }

    _isSavingLink = true;
    _eatingDomain = domain.isEmpty ? normalizedUrl : domain;
    _eatEventTick++;
    _mood = CompanionMood.eating;
    _companionMessage = 'Nyam! Kertas link masuk ke saku!';
    onAccepted?.call();
    platform.hapticLight(enabled: settings.hapticsEnabled);
    platform.playTone('save', enabled: settings.soundEnabled);
    _refreshAll();
    notifyListeners();

    final destName = destId == null
        ? 'Masuk'
        : collections
                .where((c) => c.id == destId)
                .map((c) => c.name)
                .firstOrNull ??
            'Masuk';
    showToast('Tersimpan ke $destName.');

    try {
      final meta = await previewService.fetchMetadata(normalizedUrl);
      var cachedPath = '';
      if (meta.imageUrl.isNotEmpty) {
        cachedPath = await previewService.downloadPreviewImage(
          dir,
          result.bookmark.id,
          meta.imageUrl,
        );
      }
      bridge.updateBookmark(dir, {
        'id': result.bookmark.id,
        'title': meta.title,
        'description': meta.description,
        'image_url': meta.imageUrl,
        'cached_image_path': cachedPath,
      });
      _refreshAll();
    } catch (_) {
    } finally {
      _isSavingLink = false;
      _moodTimer = Timer(const Duration(milliseconds: 1800), () {
        _mood = CompanionMood.happy;
        _companionMessage = 'Kenyang! Tersimpan rapi di sakumu.';
        notifyListeners();
        _scheduleIdleReturn();
        _scheduleSleep();
      });
      notifyListeners();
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
    showToast(
      nextRead
          ? 'Temuan ditandai sudah dibaca.'
          : 'Temuan ditandai belum dibaca.',
    );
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
    showToast('Perubahan temuan disimpan.');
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
    showToast('Temuan dipindahkan.');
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
    showToast(
      archive ? 'Temuan dipindahkan ke Arsip.' : 'Temuan dikeluarkan dari Arsip.',
    );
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
    showToast('1 temuan dipindahkan ke Sampah.');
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
    showToast('Temuan dipulihkan dari Sampah.');
    notifyListeners();
  }

  void deleteBookmarkForever(String id) {
    final dir = _dataDir;
    if (dir == null) return;
    bridge.deleteBookmarkForever(dir, id);
    _refreshAll();
    showToast('Temuan dihapus permanen.');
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
        showToast('$count temuan dipindahkan.');
        break;
      case 'archive':
        showToast('$count temuan diarsipkan.');
        break;
      case 'unarchive':
        showToast('$count temuan dikeluarkan dari Arsip.');
        break;
      case 'trash':
        showToast('$count temuan dipindahkan ke Sampah.');
        break;
      case 'restore':
        showToast('$count temuan dipulihkan.');
        break;
      case 'delete_forever':
        showToast('$count temuan dihapus permanen.');
        break;
    }
    notifyListeners();
  }

  void emptyTrash() {
    final dir = _dataDir;
    if (dir == null) return;
    final removed = bridge.emptyTrash(dir);
    _refreshAll();
    showToast('$removed item di Sampah dihapus permanen.');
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
      showToast('Koleksi "${created.name}" dibuat.');
      notifyListeners();
      return created;
    } catch (e) {
      showToast(e.toString().replaceFirst('Bad state: ', ''));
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
    showToast('Koleksi dihapus. Link dipindahkan ke Masuk.');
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
    showToast('Karakter "${config.name}" disimpan.');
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
    return bridge.previewBackup(raw);
  }

  void applyBackupJson(String raw, String mode) {
    final dir = _dataDir;
    if (dir == null) return;
    final res = bridge.restoreBackup(dir, backupJson: raw, mode: mode);
    _refreshAll();
    showToast(
      'Cadangan diterapkan (${res['bookmarks']} link, ${res['collections']} koleksi).',
    );
    notifyListeners();
  }

  Future<void> clearServerPreviewCache() async {
    final dir = _dataDir;
    if (dir == null) return;
    await previewService.clearCachedPreviews(dir);
    _refreshAll();
    showToast('Data cache preview dibersihkan.');
    notifyListeners();
  }

  void restoreLegacySnapshot() {
    final dir = _dataDir;
    if (dir == null) return;
    try {
      final res = bridge.restoreLegacy(dir);
      _refreshAll();
      showToast(
        'Data lama dipulihkan (${res['bookmarks']} link, ${res['collections']} koleksi).',
      );
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  String collectionNameForId(String? id) {
    if (id == null) return 'Masuk';
    for (final c in collections) {
      if (c.id == id) return c.name;
    }
    return 'Masuk';
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _sleepTimer?.cancel();
    _danceBeatTimer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }
}
