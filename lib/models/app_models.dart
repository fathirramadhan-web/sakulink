class CompanionConfig {
  final String name;
  final String bodyShape;
  final String eyeStyle;
  final String accessory;
  final String colorId;
  final String textureId;

  const CompanionConfig({
    required this.name,
    required this.bodyShape,
    required this.eyeStyle,
    required this.accessory,
    required this.colorId,
    required this.textureId,
  });

  factory CompanionConfig.fromJson(Map<String, dynamic> json) {
    return CompanionConfig(
      name: (json['name'] as String?) ?? 'Kantong Saku',
      bodyShape: (json['body_shape'] as String?) ?? 'kantong',
      eyeStyle: (json['eye_style'] as String?) ?? 'berbinar',
      accessory: (json['accessory'] as String?) ?? 'tunas',
      colorId: (json['color_id'] as String?) ?? 'terakota',
      textureId: (json['texture_id'] as String?) ?? 'halus',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'body_shape': bodyShape,
        'eye_style': eyeStyle,
        'accessory': accessory,
        'color_id': colorId,
        'texture_id': textureId,
      };

  CompanionConfig copyWith({
    String? name,
    String? bodyShape,
    String? eyeStyle,
    String? accessory,
    String? colorId,
    String? textureId,
  }) {
    return CompanionConfig(
      name: name ?? this.name,
      bodyShape: bodyShape ?? this.bodyShape,
      eyeStyle: eyeStyle ?? this.eyeStyle,
      accessory: accessory ?? this.accessory,
      colorId: colorId ?? this.colorId,
      textureId: textureId ?? this.textureId,
    );
  }
}

class CompanionHistory {
  final CompanionConfig current;
  final List<CompanionConfig> undoStack;
  final CompanionConfig inboxGuardian;

  const CompanionHistory({
    required this.current,
    required this.undoStack,
    required this.inboxGuardian,
  });

  factory CompanionHistory.fromJson(Map<String, dynamic> json) {
    final stack = (json['undo_stack'] as List<dynamic>? ?? const [])
        .map((e) => CompanionConfig.fromJson(e as Map<String, dynamic>))
        .toList();
    return CompanionHistory(
      current: CompanionConfig.fromJson(
        (json['current'] as Map<String, dynamic>?) ?? const {},
      ),
      undoStack: stack,
      inboxGuardian: CompanionConfig.fromJson(
        (json['inbox_guardian'] as Map<String, dynamic>?) ??
            const {
              'name': 'Kendi Masuk',
              'body_shape': 'kendi',
              'eye_style': 'berbinar',
              'accessory': 'embun',
              'color_id': 'terakota',
              'texture_id': 'halus',
            },
      ),
    );
  }
}

class Bookmark {
  final String id;
  final String url;
  final String domain;
  final String title;
  final String description;
  final String note;
  final String imageUrl;
  final String cachedImagePath;
  final String? collectionId;
  final bool isFavorite;
  final bool isRead;
  final bool isArchived;
  final int? deletedAt;
  final int createdAt;
  final int updatedAt;

  const Bookmark({
    required this.id,
    required this.url,
    required this.domain,
    required this.title,
    required this.description,
    required this.note,
    required this.imageUrl,
    required this.cachedImagePath,
    required this.collectionId,
    required this.isFavorite,
    required this.isRead,
    required this.isArchived,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: (json['id'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
      domain: (json['domain'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      note: (json['note'] as String?) ?? '',
      imageUrl: (json['image_url'] as String?) ?? '',
      cachedImagePath: (json['cached_image_path'] as String?) ?? '',
      collectionId: json['collection_id'] as String?,
      isFavorite: (json['is_favorite'] as bool?) ?? false,
      isRead: (json['is_read'] as bool?) ?? false,
      isArchived: (json['is_archived'] as bool?) ?? false,
      deletedAt: (json['deleted_at'] as num?)?.toInt(),
      createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updated_at'] as num?)?.toInt() ?? 0,
    );
  }
}

class CollectionFolder {
  final String id;
  final String name;
  final String? parentId;
  final CompanionConfig guardian;
  final int createdAt;
  final int itemCount;

  const CollectionFolder({
    required this.id,
    required this.name,
    required this.parentId,
    required this.guardian,
    required this.createdAt,
    required this.itemCount,
  });

  factory CollectionFolder.fromJson(Map<String, dynamic> json) {
    return CollectionFolder(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      parentId: json['parent_id'] as String?,
      guardian: CompanionConfig.fromJson(
        (json['guardian'] as Map<String, dynamic>?) ?? const {},
      ),
      createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Orders root collections followed immediately by their child subfolders.
  static List<CollectionFolder> flattenHierarchy(List<CollectionFolder> cols) {
    final ordered = <CollectionFolder>[];
    final seen = <String>{};
    for (final main in cols.where((c) => c.parentId == null)) {
      ordered.add(main);
      seen.add(main.id);
      for (final sub in cols.where((s) => s.parentId == main.id)) {
        ordered.add(sub);
        seen.add(sub.id);
      }
    }
    for (final extra in cols) {
      if (!seen.contains(extra.id)) {
        ordered.add(extra);
      }
    }
    return ordered;
  }
}

class RoomSceneOption {
  final String id;
  final String label;
  final String labelEn;
  final String subtitle;
  final String subtitleEn;

  const RoomSceneOption({
    required this.id,
    required this.label,
    required this.labelEn,
    required this.subtitle,
    required this.subtitleEn,
  });

  String labelForLang(String language) => language == 'en' ? labelEn : label;
  String subtitleForLang(String language) =>
      language == 'en' ? subtitleEn : subtitle;

  static const List<RoomSceneOption> presets = [
    RoomSceneOption(
      id: 'studio',
      label: 'Studio Hangat',
      labelEn: 'Warm Studio',
      subtitle: 'Jendela lengkung, meja kayu & tanaman pot',
      subtitleEn: 'Arched window, wooden desk & potted plant',
    ),
    RoomSceneOption(
      id: 'taman',
      label: 'Taman Pagi',
      labelEn: 'Morning Garden',
      subtitle: 'Bukit hijau, awan lembut & bunga liar',
      subtitleEn: 'Green hills, soft clouds & wildflowers',
    ),
    RoomSceneOption(
      id: 'kafe',
      label: 'Pojok Kafe',
      labelEn: 'Cafe Corner',
      subtitle: 'Lampu gantung hangat, rak bingkai & cangkir',
      subtitleEn: 'Warm pendant lamp, framed art & mug',
    ),
    RoomSceneOption(
      id: 'pantai',
      label: 'Pesisir Tenang',
      labelEn: 'Calm Coast',
      subtitle: 'Ombak biru lembut, pasir pantai & payung santai',
      subtitleEn: 'Gentle blue waves, sandy shore & beach umbrella',
    ),
    RoomSceneOption(
      id: 'bintang',
      label: 'Langit Malam',
      labelEn: 'Night Sky',
      subtitle: 'Bintang berkelip, planet bercincin & bulan sabit',
      subtitleEn: 'Twinkling stars, ringed planet & crescent moon',
    ),
    RoomSceneOption(
      id: 'baca',
      label: 'Pojok Baca',
      labelEn: 'Reading Nook',
      subtitle: 'Rak buku hangat, lampu baca & karpet nyaman',
      subtitleEn: 'Warm bookshelf, reading lamp & cozy rug',
    ),
  ];

  static String labelFor(String id, {String language = 'id'}) {
    for (final item in presets) {
      if (item.id == id) return item.labelForLang(language);
    }
    return language == 'en' ? 'Warm Studio' : 'Studio Hangat';
  }
}

class AppSettings {
  final String themeMode;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final String? activeDestinationId;
  final String roomScene;
  final String language;

  const AppSettings({
    required this.themeMode,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.activeDestinationId,
    this.roomScene = 'studio',
    this.language = 'id',
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawLang = json['language'] as String?;
    return AppSettings(
      themeMode: (json['theme_mode'] as String?) ?? 'system',
      soundEnabled: (json['sound_enabled'] as bool?) ?? false,
      hapticsEnabled: (json['haptics_enabled'] as bool?) ?? true,
      activeDestinationId: json['active_destination_id'] as String?,
      roomScene: (json['room_scene'] as String?) ?? 'studio',
      language: rawLang == 'en' ? 'en' : 'id',
    );
  }
}

class SummaryStats {
  final int totalSaved;
  final int favorites;
  final int collections;
  final int savedToday;
  final int unread;
  final int trashCount;
  final int archivedCount;
  final int inboxCount;

  const SummaryStats({
    required this.totalSaved,
    required this.favorites,
    required this.collections,
    required this.savedToday,
    required this.unread,
    required this.trashCount,
    required this.archivedCount,
    required this.inboxCount,
  });

  factory SummaryStats.fromJson(Map<String, dynamic> json) {
    return SummaryStats(
      totalSaved: (json['total_saved'] as num?)?.toInt() ?? 0,
      favorites: (json['favorites'] as num?)?.toInt() ?? 0,
      collections: (json['collections'] as num?)?.toInt() ?? 0,
      savedToday: (json['saved_today'] as num?)?.toInt() ?? 0,
      unread: (json['unread'] as num?)?.toInt() ?? 0,
      trashCount: (json['trash_count'] as num?)?.toInt() ?? 0,
      archivedCount: (json['archived_count'] as num?)?.toInt() ?? 0,
      inboxCount: (json['inbox_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class LegacySnapshotInfo {
  final bool hasSnapshot;
  final int? capturedAt;
  final int bookmarkCount;
  final int collectionCount;

  const LegacySnapshotInfo({
    required this.hasSnapshot,
    required this.capturedAt,
    required this.bookmarkCount,
    required this.collectionCount,
  });

  factory LegacySnapshotInfo.fromJson(Map<String, dynamic> json) {
    return LegacySnapshotInfo(
      hasSnapshot: (json['has_snapshot'] as bool?) ?? false,
      capturedAt: (json['captured_at'] as num?)?.toInt(),
      bookmarkCount: (json['bookmark_count'] as num?)?.toInt() ?? 0,
      collectionCount: (json['collection_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class AppStateData {
  final AppSettings settings;
  final CompanionHistory companion;
  final List<CollectionFolder> collections;
  final SummaryStats stats;
  final List<Bookmark> recentBookmarks;
  final LegacySnapshotInfo legacy;

  const AppStateData({
    required this.settings,
    required this.companion,
    required this.collections,
    required this.stats,
    required this.recentBookmarks,
    required this.legacy,
  });

  factory AppStateData.fromJson(Map<String, dynamic> json) {
    return AppStateData(
      settings: AppSettings.fromJson(
        (json['settings'] as Map<String, dynamic>?) ?? const {},
      ),
      companion: CompanionHistory.fromJson(
        (json['companion'] as Map<String, dynamic>?) ?? const {},
      ),
      collections: (json['collections'] as List<dynamic>? ?? const [])
          .map((e) => CollectionFolder.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: SummaryStats.fromJson(
        (json['stats'] as Map<String, dynamic>?) ?? const {},
      ),
      recentBookmarks: (json['recent_bookmarks'] as List<dynamic>? ?? const [])
          .map((e) => Bookmark.fromJson(e as Map<String, dynamic>))
          .toList(),
      legacy: LegacySnapshotInfo.fromJson(
        (json['legacy'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class BookmarkQuery {
  final String search;
  final String? collectionId;
  final String scope;
  final String status;
  final String sort;
  final int tzOffsetMinutes;

  const BookmarkQuery({
    this.search = '',
    this.collectionId,
    this.scope = 'all',
    this.status = 'all',
    this.sort = 'newest',
    this.tzOffsetMinutes = 0,
  });

  BookmarkQuery copyWith({
    String? search,
    String? Function()? collectionId,
    String? scope,
    String? status,
    String? sort,
    int? tzOffsetMinutes,
  }) {
    return BookmarkQuery(
      search: search ?? this.search,
      collectionId: collectionId != null ? collectionId() : this.collectionId,
      scope: scope ?? this.scope,
      status: status ?? this.status,
      sort: sort ?? this.sort,
      tzOffsetMinutes: tzOffsetMinutes ?? this.tzOffsetMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'search': search,
        'collection_id': collectionId,
        'scope': scope,
        'status': status,
        'sort': sort,
        'tz_offset_minutes': tzOffsetMinutes,
      };
}

class LinkMetadata {
  final String url;
  final String domain;
  final String title;
  final String description;
  final String imageUrl;

  const LinkMetadata({
    required this.url,
    required this.domain,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  factory LinkMetadata.fromJson(Map<String, dynamic> json) {
    return LinkMetadata(
      url: (json['url'] as String?) ?? '',
      domain: (json['domain'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      imageUrl: (json['image_url'] as String?) ?? '',
    );
  }
}

class BackupPreview {
  final bool valid;
  final int exportedAt;
  final int bookmarkCount;
  final int collectionCount;
  final String companionName;
  final String? error;

  const BackupPreview({
    required this.valid,
    required this.exportedAt,
    required this.bookmarkCount,
    required this.collectionCount,
    required this.companionName,
    this.error,
  });

  factory BackupPreview.fromJson(Map<String, dynamic> json) {
    return BackupPreview(
      valid: (json['valid'] as bool?) ?? false,
      exportedAt: (json['exported_at'] as num?)?.toInt() ?? 0,
      bookmarkCount: (json['bookmark_count'] as num?)?.toInt() ?? 0,
      collectionCount: (json['collection_count'] as num?)?.toInt() ?? 0,
      companionName: (json['companion_name'] as String?) ?? '',
      error: json['error'] as String?,
    );
  }
}

class SaveBookmarkResult {
  final bool duplicate;
  final Bookmark bookmark;

  const SaveBookmarkResult({
    required this.duplicate,
    required this.bookmark,
  });
}
