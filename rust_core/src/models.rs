use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct CompanionConfig {
    pub name: String,
    pub body_shape: String,
    pub eye_style: String,
    pub accessory: String,
    pub color_id: String,
    pub texture_id: String,
}

impl Default for CompanionConfig {
    fn default() -> Self {
        Self {
            name: "Kantong Saku".to_string(),
            body_shape: "kantong".to_string(),
            eye_style: "berbinar".to_string(),
            accessory: "tunas".to_string(),
            color_id: "terakota".to_string(),
            texture_id: "halus".to_string(),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CompanionHistory {
    pub current: CompanionConfig,
    pub undo_stack: Vec<CompanionConfig>,
    pub inbox_guardian: CompanionConfig,
}

impl Default for CompanionHistory {
    fn default() -> Self {
        Self {
            current: CompanionConfig::default(),
            undo_stack: Vec::new(),
            inbox_guardian: CompanionConfig {
                name: "Kendi Masuk".to_string(),
                body_shape: "kendi".to_string(),
                eye_style: "berbinar".to_string(),
                accessory: "embun".to_string(),
                color_id: "sage".to_string(),
                texture_id: "tanah_liat".to_string(),
            },
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Bookmark {
    pub id: String,
    pub url: String,
    pub domain: String,
    pub title: String,
    pub description: String,
    pub note: String,
    pub image_url: String,
    pub cached_image_path: String,
    pub collection_id: Option<String>,
    pub is_favorite: bool,
    pub is_read: bool,
    pub is_archived: bool,
    pub deleted_at: Option<i64>,
    pub created_at: i64,
    pub updated_at: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CollectionFolder {
    pub id: String,
    pub name: String,
    pub parent_id: Option<String>,
    pub guardian: CompanionConfig,
    pub created_at: i64,
}

fn default_room_scene() -> String {
    "studio".to_string()
}

fn default_language() -> String {
    "id".to_string()
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AppSettings {
    pub theme_mode: String,
    pub sound_enabled: bool,
    pub haptics_enabled: bool,
    pub active_destination_id: Option<String>,
    #[serde(default = "default_room_scene")]
    pub room_scene: String,
    #[serde(default = "default_language")]
    pub language: String,
}

impl Default for AppSettings {
    fn default() -> Self {
        Self {
            theme_mode: "system".to_string(),
            sound_enabled: false,
            haptics_enabled: true,
            active_destination_id: None,
            room_scene: default_room_scene(),
            language: default_language(),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct LegacySnapshot {
    pub has_snapshot: bool,
    pub captured_at: Option<i64>,
    pub bookmark_count: usize,
    pub collection_count: usize,
    pub raw_json: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AppDatabase {
    pub version: u32,
    pub bookmarks: Vec<Bookmark>,
    pub collections: Vec<CollectionFolder>,
    pub companion: CompanionHistory,
    pub settings: AppSettings,
    pub legacy: LegacySnapshot,
}

impl Default for AppDatabase {
    fn default() -> Self {
        Self {
            version: 1,
            bookmarks: Vec::new(),
            collections: Vec::new(),
            companion: CompanionHistory::default(),
            settings: AppSettings::default(),
            legacy: LegacySnapshot::default(),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CollectionWithCount {
    pub id: String,
    pub name: String,
    pub parent_id: Option<String>,
    pub guardian: CompanionConfig,
    pub created_at: i64,
    pub item_count: usize,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SummaryStats {
    pub total_saved: usize,
    pub favorites: usize,
    pub collections: usize,
    pub saved_today: usize,
    pub unread: usize,
    pub trash_count: usize,
    pub archived_count: usize,
    pub inbox_count: usize,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AppStateResponse {
    pub settings: AppSettings,
    pub companion: CompanionHistory,
    pub collections: Vec<CollectionWithCount>,
    pub stats: SummaryStats,
    pub recent_bookmarks: Vec<Bookmark>,
    pub legacy: LegacySnapshotInfo,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct LegacySnapshotInfo {
    pub has_snapshot: bool,
    pub captured_at: Option<i64>,
    pub bookmark_count: usize,
    pub collection_count: usize,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct BookmarkQuery {
    pub search: String,
    pub collection_id: Option<String>,
    pub scope: String,
    pub status: String,
    pub sort: String,
    pub tz_offset_minutes: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct LinkMetadata {
    pub url: String,
    pub domain: String,
    pub title: String,
    pub description: String,
    pub image_url: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct BackupPreview {
    pub valid: bool,
    pub exported_at: i64,
    pub bookmark_count: usize,
    pub collection_count: usize,
    pub companion_name: String,
    pub error: Option<String>,
}
