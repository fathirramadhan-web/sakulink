use crate::models::{
    AppDatabase, AppStateResponse, Bookmark, BookmarkQuery, CollectionFolder, CollectionWithCount,
    CompanionConfig, LegacySnapshotInfo, SummaryStats,
};
use std::fs;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};

const TRASH_RETENTION_MS: i64 = 30 * 24 * 60 * 60 * 1000;
const DAY_MS: i64 = 24 * 60 * 60 * 1000;

static ID_COUNTER: AtomicU64 = AtomicU64::new(1);

pub fn generate_id(prefix: &str, now_ms: i64) -> String {
    let seq = ID_COUNTER.fetch_add(1, Ordering::Relaxed);
    format!("{}_{}_{}", prefix, now_ms, seq)
}

pub fn db_file_path(data_dir: &str) -> PathBuf {
    Path::new(data_dir).join("sakulink_db.json")
}

pub fn load_db(data_dir: &str, now_ms: i64) -> Result<AppDatabase, String> {
    let dir = Path::new(data_dir);
    if !dir.exists() {
        fs::create_dir_all(dir).map_err(|e| format!("Gagal membuat folder data: {}", e))?;
    }
    let path = db_file_path(data_dir);
    let mut db = if path.exists() {
        let content = fs::read_to_string(&path).map_err(|e| format!("Gagal membaca data: {}", e))?;
        serde_json::from_str::<AppDatabase>(&content).unwrap_or_default()
    } else {
        let fresh = AppDatabase::default();
        save_db(data_dir, &fresh)?;
        fresh
    };

    if purge_expired_trash(&mut db, now_ms) {
        save_db(data_dir, &db)?;
    }

    Ok(db)
}

pub fn save_db(data_dir: &str, db: &AppDatabase) -> Result<(), String> {
    let dir = Path::new(data_dir);
    if !dir.exists() {
        fs::create_dir_all(dir).map_err(|e| format!("Gagal membuat folder data: {}", e))?;
    }
    let path = db_file_path(data_dir);
    let tmp_path = dir.join("sakulink_db.json.tmp");
    let json = serde_json::to_string_pretty(db).map_err(|e| format!("Gagal serialisasi: {}", e))?;
    fs::write(&tmp_path, json).map_err(|e| format!("Gagal menulis file sementara: {}", e))?;
    fs::rename(&tmp_path, &path).map_err(|e| format!("Gagal menyimpan data: {}", e))?;
    Ok(())
}

pub fn purge_expired_trash(db: &mut AppDatabase, now_ms: i64) -> bool {
    let before = db.bookmarks.len();
    db.bookmarks.retain(|b| match b.deleted_at {
        Some(del) => now_ms - del < TRASH_RETENTION_MS,
        None => true,
    });
    db.bookmarks.len() != before
}

pub fn is_same_local_day(ts_a: i64, ts_b: i64, tz_offset_minutes: i64) -> bool {
    let offset_ms = tz_offset_minutes * 60 * 1000;
    let day_a = (ts_a + offset_ms).div_euclid(DAY_MS);
    let day_b = (ts_b + offset_ms).div_euclid(DAY_MS);
    day_a == day_b
}

pub fn compute_stats(db: &AppDatabase, now_ms: i64, tz_offset_minutes: i64) -> SummaryStats {
    let mut total_saved = 0;
    let mut favorites = 0;
    let mut saved_today = 0;
    let mut unread = 0;
    let mut trash_count = 0;
    let mut archived_count = 0;
    let mut inbox_count = 0;

    for b in &db.bookmarks {
        if b.deleted_at.is_some() {
            trash_count += 1;
            continue;
        }
        if b.is_archived {
            archived_count += 1;
            continue;
        }
        total_saved += 1;
        if b.is_favorite {
            favorites += 1;
        }
        if !b.is_read {
            unread += 1;
        }
        if b.collection_id.is_none() {
            inbox_count += 1;
        }
        if is_same_local_day(b.created_at, now_ms, tz_offset_minutes) {
            saved_today += 1;
        }
    }

    SummaryStats {
        total_saved,
        favorites,
        collections: db.collections.len(),
        saved_today,
        unread,
        trash_count,
        archived_count,
        inbox_count,
    }
}

pub fn collection_descendant_ids(collections: &[CollectionFolder], root_id: &str) -> Vec<String> {
    let mut ids = vec![root_id.to_string()];
    for c in collections {
        if c.parent_id.as_deref() == Some(root_id) {
            ids.push(c.id.clone());
        }
    }
    ids
}

pub fn build_state_response(db: &AppDatabase, now_ms: i64, tz_offset_minutes: i64) -> AppStateResponse {
    let collections_with_count = db
        .collections
        .iter()
        .map(|c| {
            let scope_ids = collection_descendant_ids(&db.collections, &c.id);
            let item_count = db
                .bookmarks
                .iter()
                .filter(|b| {
                    b.deleted_at.is_none()
                        && !b.is_archived
                        && b.collection_id
                            .as_ref()
                            .map(|cid| scope_ids.contains(cid))
                            .unwrap_or(false)
                })
                .count();
            CollectionWithCount {
                id: c.id.clone(),
                name: c.name.clone(),
                parent_id: c.parent_id.clone(),
                guardian: c.guardian.clone(),
                created_at: c.created_at,
                item_count,
            }
        })
        .collect();

    let mut recent: Vec<Bookmark> = db
        .bookmarks
        .iter()
        .filter(|b| b.deleted_at.is_none() && !b.is_archived)
        .cloned()
        .collect();
    recent.sort_by(|a, b| b.created_at.cmp(&a.created_at));
    recent.truncate(8);

    AppStateResponse {
        settings: db.settings.clone(),
        companion: db.companion.clone(),
        collections: collections_with_count,
        stats: compute_stats(db, now_ms, tz_offset_minutes),
        recent_bookmarks: recent,
        legacy: LegacySnapshotInfo {
            has_snapshot: db.legacy.has_snapshot,
            captured_at: db.legacy.captured_at,
            bookmark_count: db.legacy.bookmark_count,
            collection_count: db.legacy.collection_count,
        },
    }
}

pub fn query_bookmarks(db: &AppDatabase, query: &BookmarkQuery, now_ms: i64) -> Vec<Bookmark> {
    let search_lower = query.search.trim().to_lowercase();
    let scope_ids = query
        .collection_id
        .as_deref()
        .map(|cid| collection_descendant_ids(&db.collections, cid));

    let mut results: Vec<Bookmark> = db
        .bookmarks
        .iter()
        .filter(|b| {
            match query.scope.as_str() {
                "trash" => {
                    if b.deleted_at.is_none() {
                        return false;
                    }
                }
                "archived" => {
                    if b.deleted_at.is_some() || !b.is_archived {
                        return false;
                    }
                }
                "inbox" => {
                    if b.deleted_at.is_some() || b.is_archived || b.collection_id.is_some() {
                        return false;
                    }
                }
                "today" => {
                    if b.deleted_at.is_some()
                        || b.is_archived
                        || !is_same_local_day(b.created_at, now_ms, query.tz_offset_minutes)
                    {
                        return false;
                    }
                }
                _ => {
                    if b.deleted_at.is_some() || b.is_archived {
                        return false;
                    }
                }
            }

            if let Some(ref ids) = scope_ids {
                if !b
                    .collection_id
                    .as_ref()
                    .map(|cid| ids.contains(cid))
                    .unwrap_or(false)
                {
                    return false;
                }
            }

            match query.status.as_str() {
                "unread" => {
                    if b.is_read {
                        return false;
                    }
                }
                "read" => {
                    if !b.is_read {
                        return false;
                    }
                }
                "favorite" => {
                    if !b.is_favorite {
                        return false;
                    }
                }
                _ => {}
            }

            if !search_lower.is_empty() {
                let matches_text = b.title.to_lowercase().contains(&search_lower)
                    || b.url.to_lowercase().contains(&search_lower)
                    || b.domain.to_lowercase().contains(&search_lower)
                    || b.description.to_lowercase().contains(&search_lower)
                    || b.note.to_lowercase().contains(&search_lower);
                if !matches_text {
                    return false;
                }
            }

            true
        })
        .cloned()
        .collect();

    match query.sort.as_str() {
        "oldest" => results.sort_by(|a, b| a.created_at.cmp(&b.created_at)),
        "title_asc" => results.sort_by(|a, b| a.title.to_lowercase().cmp(&b.title.to_lowercase())),
        "domain_asc" => results.sort_by(|a, b| a.domain.cmp(&b.domain)),
        _ => results.sort_by(|a, b| b.created_at.cmp(&a.created_at)),
    }

    results
}

pub fn create_collection(
    db: &mut AppDatabase,
    name: &str,
    parent_id: Option<String>,
    guardian: Option<CompanionConfig>,
    now_ms: i64,
) -> Result<CollectionFolder, String> {
    let trimmed = name.trim();
    if trimmed.is_empty() {
        return Err("Nama koleksi tidak boleh kosong".to_string());
    }

    let resolved_parent = match parent_id {
        Some(pid) if !pid.trim().is_empty() => {
            let parent = db
                .collections
                .iter()
                .find(|c| c.id == pid)
                .ok_or_else(|| "Folder induk tidak ditemukan".to_string())?;
            if parent.parent_id.is_some() {
                return Err("Maksimal dua tingkat folder".to_string());
            }
            Some(pid)
        }
        _ => None,
    };

    let folder = CollectionFolder {
        id: generate_id("col", now_ms),
        name: trimmed.to_string(),
        parent_id: resolved_parent,
        guardian: guardian.unwrap_or_else(|| CompanionConfig {
            name: "Penjaga Kecil".to_string(),
            body_shape: "kendi".to_string(),
            eye_style: "berbinar".to_string(),
            accessory: "tunas".to_string(),
            color_id: "terakota".to_string(),
            texture_id: "tanah_liat".to_string(),
        }),
        created_at: now_ms,
    };
    db.collections.push(folder.clone());
    Ok(folder)
}
