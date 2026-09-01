use crate::models::{
    AppDatabase, AppSettings, BackupPreview, Bookmark, CollectionFolder, CompanionHistory,
    LegacySnapshot,
};
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct BackupEnvelope {
    pub format: String,
    pub version: u32,
    pub exported_at: i64,
    pub bookmarks: Vec<Bookmark>,
    pub collections: Vec<CollectionFolder>,
    pub companion: CompanionHistory,
    pub settings: AppSettings,
}

pub fn export_backup_json(db: &AppDatabase, now_ms: i64) -> Result<String, String> {
    let envelope = BackupEnvelope {
        format: "sakulink-backup".to_string(),
        version: 1,
        exported_at: now_ms,
        bookmarks: db.bookmarks.clone(),
        collections: db.collections.clone(),
        companion: db.companion.clone(),
        settings: db.settings.clone(),
    };
    serde_json::to_string_pretty(&envelope).map_err(|e| format!("Gagal membuat cadangan: {}", e))
}

pub fn preview_backup_json(raw: &str) -> BackupPreview {
    match serde_json::from_str::<BackupEnvelope>(raw) {
        Ok(env) if env.format == "sakulink-backup" => BackupPreview {
            valid: true,
            exported_at: env.exported_at,
            bookmark_count: env.bookmarks.len(),
            collection_count: env.collections.len(),
            companion_name: env.companion.current.name,
            error: None,
        },
        Ok(_) => BackupPreview {
            valid: false,
            exported_at: 0,
            bookmark_count: 0,
            collection_count: 0,
            companion_name: String::new(),
            error: Some("Format file cadangan tidak dikenali".to_string()),
        },
        Err(e) => BackupPreview {
            valid: false,
            exported_at: 0,
            bookmark_count: 0,
            collection_count: 0,
            companion_name: String::new(),
            error: Some(format!("File JSON tidak valid: {}", e)),
        },
    }
}

pub fn capture_legacy_snapshot(db: &AppDatabase, now_ms: i64) -> LegacySnapshot {
    let mut snapshot_db = db.clone();
    // Avoid nesting prior legacy raw_json recursively across repeated restores.
    snapshot_db.legacy = LegacySnapshot::default();
    let raw = serde_json::to_string(&snapshot_db).ok();
    LegacySnapshot {
        has_snapshot: raw.is_some(),
        captured_at: Some(now_ms),
        bookmark_count: db.bookmarks.len(),
        collection_count: db.collections.len(),
        raw_json: raw,
    }
}

pub fn apply_backup_json(
    db: &mut AppDatabase,
    raw: &str,
    mode: &str,
    now_ms: i64,
) -> Result<(usize, usize), String> {
    let env: BackupEnvelope = serde_json::from_str(raw)
        .map_err(|e| format!("File cadangan tidak valid: {}", e))?;
    if env.format != "sakulink-backup" {
        return Err("Format file cadangan tidak sesuai".to_string());
    }

    db.legacy = capture_legacy_snapshot(db, now_ms);

    if mode == "replace" {
        db.bookmarks = env.bookmarks;
        db.collections = env.collections;
        db.companion = env.companion;
        db.settings = env.settings;
        return Ok((db.bookmarks.len(), db.collections.len()));
    }

    let mut added_cols = 0usize;
    for col in env.collections {
        if !db.collections.iter().any(|c| c.id == col.id) {
            db.collections.push(col);
            added_cols += 1;
        }
    }

    let mut added_bms = 0usize;
    for bm in env.bookmarks {
        let bm_key = crate::metadata::canonical_url_key(&bm.url);
        let exists = db.bookmarks.iter().any(|b| {
            b.id == bm.id
                || (b.deleted_at.is_none() == bm.deleted_at.is_none()
                    && crate::metadata::canonical_url_key(&b.url) == bm_key)
        });
        if !exists {
            db.bookmarks.push(bm);
            added_bms += 1;
        }
    }

    Ok((added_bms, added_cols))
}

pub fn restore_legacy_snapshot(db: &mut AppDatabase) -> Result<(usize, usize), String> {
    let raw = db
        .legacy
        .raw_json
        .clone()
        .ok_or_else(|| "Belum ada sumber data lama yang tersimpan".to_string())?;
    let mut restored: AppDatabase =
        serde_json::from_str(&raw).map_err(|e| format!("Gagal memulihkan data lama: {}", e))?;
    restored.legacy = db.legacy.clone();
    let counts = (restored.bookmarks.len(), restored.collections.len());
    *db = restored;
    Ok(counts)
}
