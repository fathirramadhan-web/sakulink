pub mod backup;
pub mod companion;
pub mod metadata;
pub mod models;
pub mod storage;

use crate::models::{Bookmark, BookmarkQuery, CompanionConfig};
use serde::{Deserialize, Serialize};
use std::ffi::{CStr, CString};
use std::os::raw::c_char;

#[derive(Serialize)]
struct ApiResponse<T> {
    ok: bool,
    data: Option<T>,
    error: Option<String>,
}

fn to_c_string<T: Serialize>(resp: ApiResponse<T>) -> *mut c_char {
    let json = serde_json::to_string(&resp)
        .unwrap_or_else(|_| "{\"ok\":false,\"data\":null,\"error\":\"serialization\"}".to_string());
    CString::new(json)
        .unwrap_or_else(|_| CString::new("{\"ok\":false}").unwrap())
        .into_raw()
}

fn ok_resp<T: Serialize>(data: T) -> *mut c_char {
    to_c_string(ApiResponse {
        ok: true,
        data: Some(data),
        error: None,
    })
}

fn err_resp(msg: impl Into<String>) -> *mut c_char {
    to_c_string::<serde_json::Value>(ApiResponse {
        ok: false,
        data: None,
        error: Some(msg.into()),
    })
}

unsafe fn read_c_str(ptr: *const c_char) -> Result<String, String> {
    if ptr.is_null() {
        return Err("Pointer string kosong".to_string());
    }
    CStr::from_ptr(ptr)
        .to_str()
        .map(|s| s.to_string())
        .map_err(|_| "String UTF-8 tidak valid".to_string())
}

#[derive(Deserialize)]
struct AddBookmarkRequest {
    url: String,
    title: Option<String>,
    description: Option<String>,
    image_url: Option<String>,
    cached_image_path: Option<String>,
    collection_id: Option<String>,
    note: Option<String>,
}

fn deserialize_double_option<'de, D, T>(deserializer: D) -> Result<Option<Option<T>>, D::Error>
where
    T: Deserialize<'de>,
    D: serde::Deserializer<'de>,
{
    Deserialize::deserialize(deserializer).map(Some)
}

#[derive(Deserialize)]
struct UpdateBookmarkRequest {
    id: String,
    title: Option<String>,
    note: Option<String>,
    #[serde(default, deserialize_with = "deserialize_double_option")]
    collection_id: Option<Option<String>>,
    is_favorite: Option<bool>,
    is_read: Option<bool>,
    is_archived: Option<bool>,
    move_to_trash: Option<bool>,
    restore_from_trash: Option<bool>,
    delete_forever: Option<bool>,
    image_url: Option<String>,
    description: Option<String>,
    cached_image_path: Option<String>,
}

#[derive(Deserialize)]
struct BatchBookmarksRequest {
    ids: Vec<String>,
    action: String,
    collection_id: Option<String>,
}

#[derive(Deserialize)]
struct CreateCollectionRequest {
    name: String,
    parent_id: Option<String>,
    guardian: Option<CompanionConfig>,
}

#[derive(Deserialize)]
struct UpdateSettingsRequest {
    theme_mode: Option<String>,
    sound_enabled: Option<bool>,
    haptics_enabled: Option<bool>,
    #[serde(default, deserialize_with = "deserialize_double_option")]
    active_destination_id: Option<Option<String>>,
    room_scene: Option<String>,
    language: Option<String>,
}

#[derive(Deserialize)]
struct UpdateCompanionRequest {
    target: String,
    collection_id: Option<String>,
    companion: CompanionConfig,
}

#[derive(Deserialize)]
struct RestoreBackupRequest {
    backup_json: String,
    mode: String,
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        drop(CString::from_raw(ptr));
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_get_state(
    data_dir: *const c_char,
    now_ms: i64,
    tz_offset_minutes: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    match storage::load_db(&dir, now_ms) {
        Ok(db) => ok_resp(storage::build_state_response(&db, now_ms, tz_offset_minutes)),
        Err(e) => err_resp(e),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_query_bookmarks(
    data_dir: *const c_char,
    query_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let q_str = match read_c_str(query_json) {
        Ok(q) => q,
        Err(e) => return err_resp(e),
    };
    let query: BookmarkQuery = match serde_json::from_str(&q_str) {
        Ok(q) => q,
        Err(e) => return err_resp(format!("Query tidak valid: {}", e)),
    };
    match storage::load_db(&dir, now_ms) {
        Ok(db) => ok_resp(storage::query_bookmarks(&db, &query, now_ms)),
        Err(e) => err_resp(e),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_add_bookmark(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: AddBookmarkRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let (normalized_url, domain) = match metadata::normalize_url(&req.url) {
        Ok(v) => v,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };

    let target_key = metadata::canonical_url_key(&normalized_url);
    if let Some(existing) = db
        .bookmarks
        .iter()
        .find(|b| b.deleted_at.is_none() && metadata::canonical_url_key(&b.url) == target_key)
    {
        return ok_resp(serde_json::json!({
            "duplicate": true,
            "bookmark": existing,
        }));
    }

    let title = req
        .title
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| domain.clone());

    let bookmark = Bookmark {
        id: storage::generate_id("bm", now_ms),
        url: normalized_url,
        domain,
        title,
        description: req.description.unwrap_or_default(),
        note: req.note.unwrap_or_default(),
        image_url: req.image_url.unwrap_or_default(),
        cached_image_path: req.cached_image_path.unwrap_or_default(),
        collection_id: req.collection_id,
        is_favorite: false,
        is_read: false,
        is_archived: false,
        deleted_at: None,
        created_at: now_ms,
        updated_at: now_ms,
    };
    db.bookmarks.push(bookmark.clone());
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(serde_json::json!({
        "duplicate": false,
        "bookmark": bookmark,
    }))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_update_bookmark(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: UpdateBookmarkRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };

    if req.delete_forever == Some(true) {
        db.bookmarks.retain(|b| b.id != req.id);
        if let Err(e) = storage::save_db(&dir, &db) {
            return err_resp(e);
        }
        return ok_resp(serde_json::json!({ "deleted": true }));
    }

    let mut updated_bm = None;
    for bm in &mut db.bookmarks {
        if bm.id == req.id {
            if let Some(ref title) = req.title {
                let t = title.trim();
                if !t.is_empty() {
                    bm.title = t.to_string();
                }
            }
            if let Some(ref note) = req.note {
                bm.note = note.clone();
            }
            if let Some(ref col) = req.collection_id {
                bm.collection_id = col.clone();
            }
            if let Some(fav) = req.is_favorite {
                bm.is_favorite = fav;
            }
            if let Some(read) = req.is_read {
                bm.is_read = read;
            }
            if let Some(arch) = req.is_archived {
                bm.is_archived = arch;
            }
            if req.move_to_trash == Some(true) {
                bm.deleted_at = Some(now_ms);
            }
            if req.restore_from_trash == Some(true) {
                bm.deleted_at = None;
                bm.is_archived = false;
            }
            if let Some(ref img) = req.image_url {
                bm.image_url = img.clone();
            }
            if let Some(ref desc) = req.description {
                bm.description = desc.clone();
            }
            if let Some(ref path) = req.cached_image_path {
                bm.cached_image_path = path.clone();
            }
            bm.updated_at = now_ms;
            updated_bm = Some(bm.clone());
            break;
        }
    }

    match updated_bm {
        Some(bm) => {
            if let Err(e) = storage::save_db(&dir, &db) {
                return err_resp(e);
            }
            ok_resp(bm)
        }
        None => err_resp("Temuan tidak ditemukan"),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_batch_bookmarks(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: BatchBookmarksRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };

    if req.action == "delete_forever" {
        db.bookmarks.retain(|b| !req.ids.contains(&b.id));
    } else {
        for bm in &mut db.bookmarks {
            if req.ids.contains(&bm.id) {
                match req.action.as_str() {
                    "move" => {
                        bm.collection_id = req.collection_id.clone();
                        bm.is_archived = false;
                    }
                    "archive" => bm.is_archived = true,
                    "unarchive" => bm.is_archived = false,
                    "trash" => bm.deleted_at = Some(now_ms),
                    "restore" => {
                        bm.deleted_at = None;
                        bm.is_archived = false;
                    }
                    "mark_read" => bm.is_read = true,
                    "mark_unread" => bm.is_read = false,
                    _ => {}
                }
                bm.updated_at = now_ms;
            }
        }
    }

    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(serde_json::json!({ "affected": req.ids.len() }))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_empty_trash(
    data_dir: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let before = db.bookmarks.len();
    db.bookmarks.retain(|b| b.deleted_at.is_none());
    let removed = before - db.bookmarks.len();
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(serde_json::json!({ "removed": removed }))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_create_collection(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: CreateCollectionRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    match storage::create_collection(&mut db, &req.name, req.parent_id, req.guardian, now_ms) {
        Ok(col) => {
            if let Err(e) = storage::save_db(&dir, &db) {
                return err_resp(e);
            }
            ok_resp(col)
        }
        Err(e) => err_resp(e),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_delete_collection(
    data_dir: *const c_char,
    collection_id: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let cid = match read_c_str(collection_id) {
        Ok(c) => c,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let ids = storage::collection_descendant_ids(&db.collections, &cid);
    db.collections.retain(|c| !ids.contains(&c.id));
    for bm in &mut db.bookmarks {
        if let Some(ref b_cid) = bm.collection_id {
            if ids.contains(b_cid) {
                bm.collection_id = None;
            }
        }
    }
    if db
        .settings
        .active_destination_id
        .as_ref()
        .map(|a| ids.contains(a))
        .unwrap_or(false)
    {
        db.settings.active_destination_id = None;
    }
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(serde_json::json!({ "deleted": true }))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_update_settings(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: UpdateSettingsRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    if let Some(mode) = req.theme_mode {
        db.settings.theme_mode = mode;
    }
    if let Some(sound) = req.sound_enabled {
        db.settings.sound_enabled = sound;
    }
    if let Some(haptics) = req.haptics_enabled {
        db.settings.haptics_enabled = haptics;
    }
    if let Some(dest) = req.active_destination_id {
        db.settings.active_destination_id = dest;
    }
    if let Some(scene) = req.room_scene {
        db.settings.room_scene = scene;
    }
    if let Some(lang) = req.language {
        db.settings.language = if lang == "en" {
            "en".to_string()
        } else {
            "id".to_string()
        };
    }
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(db.settings)
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_update_companion(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: UpdateCompanionRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    match req.target.as_str() {
        "inbox" => {
            db.companion.inbox_guardian = req.companion;
        }
        "collection" => {
            if let Some(cid) = req.collection_id {
                for c in &mut db.collections {
                    if c.id == cid {
                        c.guardian = req.companion.clone();
                        break;
                    }
                }
            }
        }
        _ => {
            if db.companion.current != req.companion {
                let prev = db.companion.current.clone();
                db.companion.undo_stack.push(prev);
                if db.companion.undo_stack.len() > 20 {
                    db.companion.undo_stack.remove(0);
                }
                db.companion.current = req.companion;
            }
        }
    }
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(db.companion)
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_randomize_companion(
    data_dir: *const c_char,
    seed: u64,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let prev = db.companion.current.clone();
    db.companion.undo_stack.push(prev);
    if db.companion.undo_stack.len() > 20 {
        db.companion.undo_stack.remove(0);
    }
    db.companion.current = companion::randomize_companion(seed, &db.companion.current.name);
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(db.companion)
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_undo_companion(
    data_dir: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    if let Some(prev) = db.companion.undo_stack.pop() {
        db.companion.current = prev;
        if let Err(e) = storage::save_db(&dir, &db) {
            return err_resp(e);
        }
    }
    ok_resp(db.companion)
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_get_presets() -> *mut c_char {
    ok_resp(companion::preset_companions())
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_extract_metadata(
    html: *const c_char,
    url: *const c_char,
) -> *mut c_char {
    let html_str = match read_c_str(html) {
        Ok(h) => h,
        Err(e) => return err_resp(e),
    };
    let url_str = match read_c_str(url) {
        Ok(u) => u,
        Err(e) => return err_resp(e),
    };
    ok_resp(metadata::extract_html_metadata(&html_str, &url_str))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_normalize_url(raw_url: *const c_char) -> *mut c_char {
    let url_str = match read_c_str(raw_url) {
        Ok(u) => u,
        Err(e) => return err_resp(e),
    };
    match metadata::normalize_url(&url_str) {
        Ok((url, domain)) => ok_resp(serde_json::json!({ "url": url, "domain": domain })),
        Err(e) => err_resp(e),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_export_backup(
    data_dir: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    match backup::export_backup_json(&db, now_ms) {
        Ok(json) => ok_resp(serde_json::json!({ "json": json })),
        Err(e) => err_resp(e),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_preview_backup(backup_json: *const c_char) -> *mut c_char {
    let raw = match read_c_str(backup_json) {
        Ok(r) => r,
        Err(e) => return err_resp(e),
    };
    ok_resp(backup::preview_backup_json(&raw))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_restore_backup(
    data_dir: *const c_char,
    req_json: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let req_str = match read_c_str(req_json) {
        Ok(s) => s,
        Err(e) => return err_resp(e),
    };
    let req: RestoreBackupRequest = match serde_json::from_str(&req_str) {
        Ok(r) => r,
        Err(e) => return err_resp(format!("Request tidak valid: {}", e)),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    match backup::apply_backup_json(&mut db, &req.backup_json, &req.mode, now_ms) {
        Ok((bms, cols)) => {
            if let Err(e) = storage::save_db(&dir, &db) {
                return err_resp(e);
            }
            ok_resp(serde_json::json!({ "bookmarks": bms, "collections": cols }))
        }
        Err(e) => err_resp(e),
    }
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_clear_preview_cache_meta(
    data_dir: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    for bm in &mut db.bookmarks {
        bm.cached_image_path.clear();
    }
    if let Err(e) = storage::save_db(&dir, &db) {
        return err_resp(e);
    }
    ok_resp(serde_json::json!({ "cleared": true }))
}

#[no_mangle]
pub unsafe extern "C" fn sakulink_restore_legacy(
    data_dir: *const c_char,
    now_ms: i64,
) -> *mut c_char {
    let dir = match read_c_str(data_dir) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    let mut db = match storage::load_db(&dir, now_ms) {
        Ok(d) => d,
        Err(e) => return err_resp(e),
    };
    match backup::restore_legacy_snapshot(&mut db) {
        Ok((bms, cols)) => {
            if let Err(e) = storage::save_db(&dir, &db) {
                return err_resp(e);
            }
            ok_resp(serde_json::json!({ "bookmarks": bms, "collections": cols }))
        }
        Err(e) => err_resp(e),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_normalize_and_extract_metadata() {
        let (norm, dom) = metadata::normalize_url("www.example.com/artikel").unwrap();
        assert_eq!(norm, "https://www.example.com/artikel");
        assert_eq!(dom, "example.com");

        let html = r#"
        <html><head>
        <title>Fallback &amp; Title</title>
        <meta property="og:title" content="Artikel Desain &amp; Terakota" />
        <meta name="description" content="Catatan ringkas tentang tata letak." />
        <meta property="og:image" content="/assets/cover.png" />
        </head></html>"#;
        let meta = metadata::extract_html_metadata(html, &norm);
        assert_eq!(meta.title, "Artikel Desain & Terakota");
        assert_eq!(meta.description, "Catatan ringkas tentang tata letak.");
        assert_eq!(meta.image_url, "https://www.example.com/assets/cover.png");

        let (upper_scheme, upper_dom) = metadata::normalize_url("HTTPS://Example.ORG/Path").unwrap();
        assert_eq!(upper_scheme, "https://example.org/Path");
        assert_eq!(upper_dom, "example.org");

        let (upper_www, upper_www_dom) =
            metadata::normalize_url("https://WWW.PYTHON.org").unwrap();
        assert_eq!(upper_www, "https://www.python.org");
        assert_eq!(upper_www_dom, "python.org");

        assert!(metadata::normalize_url("javascript:alert(1.2)").is_err());
        assert!(metadata::normalize_url("https://javascript:alert(1.2)").is_err());
        assert!(metadata::normalize_url("mailto:user@example.com").is_err());
        assert!(metadata::normalize_url("localhost:8080").is_err());
        assert!(metadata::normalize_url("ftp://files.example.com/a.zip").is_err());
        assert!(metadata::normalize_url("https://example.com:8080/docs").is_ok());
    }

    #[test]
    fn test_collection_hierarchy_and_trash_retention() {
        let mut db = models::AppDatabase::default();
        let parent = storage::create_collection(&mut db, "Desain", None, None, 1000).unwrap();
        let child =
            storage::create_collection(&mut db, "Tipografi", Some(parent.id.clone()), None, 2000)
                .unwrap();
        assert!(storage::create_collection(&mut db, "Cucu", Some(child.id.clone()), None, 3000)
            .is_err());

        db.bookmarks.push(Bookmark {
            id: "b1".to_string(),
            url: "https://example.com".to_string(),
            domain: "example.com".to_string(),
            title: "Contoh".to_string(),
            description: String::new(),
            note: String::new(),
            image_url: String::new(),
            cached_image_path: String::new(),
            collection_id: Some(child.id.clone()),
            is_favorite: true,
            is_read: false,
            is_archived: false,
            deleted_at: None,
            created_at: 5000,
            updated_at: 5000,
        });

        let state = storage::build_state_response(&db, 5000, 420);
        assert_eq!(state.collections[0].item_count, 1);
        assert_eq!(state.stats.favorites, 1);
        assert_eq!(state.stats.unread, 1);

        db.bookmarks[0].deleted_at = Some(1000);
        let expired_time = 1000 + 31 * 24 * 60 * 60 * 1000;
        assert!(storage::purge_expired_trash(&mut db, expired_time));
        assert!(db.bookmarks.is_empty());
    }

    #[test]
    fn test_backup_export_preview_and_restore() {
        let mut db = models::AppDatabase::default();
        storage::create_collection(&mut db, "Bacaan", None, None, 1000).unwrap();
        let raw = backup::export_backup_json(&db, 5000).unwrap();
        let preview = backup::preview_backup_json(&raw);
        assert!(preview.valid);
        assert_eq!(preview.collection_count, 1);

        let mut target = models::AppDatabase::default();
        let (_, cols) = backup::apply_backup_json(&mut target, &raw, "merge", 9000).unwrap();
        assert_eq!(cols, 1);
        assert!(target.legacy.has_snapshot);

        // Canonical duplicate detection during merge
        let mut existing_db = models::AppDatabase::default();
        existing_db.bookmarks.push(Bookmark {
            id: "bm_orig".to_string(),
            url: "https://rust-lang.org".to_string(),
            domain: "rust-lang.org".to_string(),
            title: "Rust".to_string(),
            description: String::new(),
            note: String::new(),
            image_url: String::new(),
            cached_image_path: String::new(),
            collection_id: None,
            is_favorite: false,
            is_read: false,
            is_archived: false,
            deleted_at: None,
            created_at: 1000,
            updated_at: 1000,
        });

        let mut incoming_db = models::AppDatabase::default();
        incoming_db.bookmarks.push(Bookmark {
            id: "bm_dup_canonical".to_string(),
            url: "http://www.rust-lang.org/".to_string(),
            domain: "rust-lang.org".to_string(),
            title: "Rust Dup".to_string(),
            description: String::new(),
            note: String::new(),
            image_url: String::new(),
            cached_image_path: String::new(),
            collection_id: None,
            is_favorite: false,
            is_read: false,
            is_archived: false,
            deleted_at: None,
            created_at: 2000,
            updated_at: 2000,
        });
        incoming_db.bookmarks.push(Bookmark {
            id: "bm_new_unique".to_string(),
            url: "https://dart.dev".to_string(),
            domain: "dart.dev".to_string(),
            title: "Dart".to_string(),
            description: String::new(),
            note: String::new(),
            image_url: String::new(),
            cached_image_path: String::new(),
            collection_id: None,
            is_favorite: false,
            is_read: false,
            is_archived: false,
            deleted_at: None,
            created_at: 3000,
            updated_at: 3000,
        });
        let merge_raw = backup::export_backup_json(&incoming_db, 6000).unwrap();
        let (added_bms, _) =
            backup::apply_backup_json(&mut existing_db, &merge_raw, "merge", 9500).unwrap();
        assert_eq!(added_bms, 1);
        assert_eq!(existing_db.bookmarks.len(), 2);
        assert!(existing_db.bookmarks.iter().any(|b| b.id == "bm_new_unique"));
    }

    #[test]
    fn test_companion_presets_and_randomize() {
        let presets = companion::preset_companions();
        assert_eq!(presets.len(), 6);
        let rnd = companion::randomize_companion(42, "Kantong");
        assert_eq!(rnd.name, "Kantong");
    }

    #[test]
    fn test_duplicate_url_key_matching() {
        let k1 = metadata::canonical_url_key("https://www.dart.dev/");
        let k2 = metadata::canonical_url_key("http://dart.dev");
        assert_eq!(k1, k2);
        let k3 = metadata::canonical_url_key("https://blog.github.com/2026/news/");
        let k4 = metadata::canonical_url_key("https://blog.github.com/2026/news");
        assert_eq!(k3, k4);
        let k5 = metadata::canonical_url_key("HTTPS://WWW.PYTHON.ORG/");
        let k6 = metadata::canonical_url_key("http://python.org");
        assert_eq!(k5, k6);
    }

    #[test]
    fn test_settings_room_scene_default_and_update() {
        let legacy_json = r#"{"theme_mode":"dark","sound_enabled":true,"haptics_enabled":true,"active_destination_id":null}"#;
        let parsed: models::AppSettings = serde_json::from_str(legacy_json).unwrap();
        assert_eq!(parsed.room_scene, "studio");
        assert_eq!(parsed.language, "id");

        let mut db = models::AppDatabase::default();
        assert_eq!(db.settings.room_scene, "studio");
        assert_eq!(db.settings.language, "id");
        db.settings.room_scene = "pantai".to_string();
        db.settings.language = "en".to_string();
        let json = serde_json::to_string(&db.settings).unwrap();
        let restored: models::AppSettings = serde_json::from_str(&json).unwrap();
        assert_eq!(restored.room_scene, "pantai");
        assert_eq!(restored.language, "en");
    }

    #[test]
    fn test_utf8_scheme_slicing_does_not_panic() {
        let (u1, d1) = metadata::normalize_url("abcdefü.com").unwrap();
        assert_eq!(u1, "https://abcdefü.com");
        assert_eq!(d1, "abcdefü.com");

        let (u2, d2) = metadata::normalize_url("abcdefgü.com").unwrap();
        assert_eq!(u2, "https://abcdefgü.com");
        assert_eq!(d2, "abcdefgü.com");

        assert_eq!(metadata::canonical_url_key("abcdefü.com/"), "abcdefü.com");
        assert_eq!(metadata::canonical_url_key("abcdefgü.com/"), "abcdefgü.com");

        let html = r#"<meta property="og:image" content="images/ü.png">"#;
        let meta = metadata::extract_html_metadata(html, "https://example.com");
        assert_eq!(meta.image_url, "https://example.com/images/ü.png");
    }

    #[test]
    fn test_extract_html_metadata_unicode_case_expansion() {
        let html_tail = r#"<head><title>İ</title><meta name="description" content="Hi">"#;
        let m1 = metadata::extract_html_metadata(html_tail, "https://example.com");
        assert_eq!(m1.title, "İ");
        assert_eq!(m1.description, "Hi");

        let html_mid = "<head><title>İstanbul</title><meta property=\"og:title\" content=\"Café — ﬁnal ẞ\"><meta name=\"description\" content=\"ü\"></head>";
        let m2 = metadata::extract_html_metadata(html_mid, "https://example.com");
        assert_eq!(m2.title, "Café — ﬁnal ẞ");
        assert_eq!(m2.description, "ü");
    }

    #[test]
    fn test_update_bookmark_collection_id_null_moves_back_to_inbox() {
        let req_omitted: UpdateBookmarkRequest = serde_json::from_str(r#"{"id":"b1"}"#).unwrap();
        assert_eq!(req_omitted.collection_id, None);

        let req_null: UpdateBookmarkRequest =
            serde_json::from_str(r#"{"id":"b1","collection_id":null}"#).unwrap();
        assert_eq!(req_null.collection_id, Some(None));

        let req_set: UpdateBookmarkRequest =
            serde_json::from_str(r#"{"id":"b1","collection_id":"col_1"}"#).unwrap();
        assert_eq!(req_set.collection_id, Some(Some("col_1".to_string())));
    }

    #[test]
    fn test_update_settings_active_destination_null_resets_to_inbox() {
        let req_omitted: UpdateSettingsRequest = serde_json::from_str(r#"{}"#).unwrap();
        assert_eq!(req_omitted.active_destination_id, None);

        let req_null: UpdateSettingsRequest =
            serde_json::from_str(r#"{"active_destination_id":null}"#).unwrap();
        assert_eq!(req_null.active_destination_id, Some(None));

        let req_set: UpdateSettingsRequest =
            serde_json::from_str(r#"{"active_destination_id":"col_2"}"#).unwrap();
        assert_eq!(req_set.active_destination_id, Some(Some("col_2".to_string())));
    }

    #[test]
    fn test_legacy_snapshot_does_not_nest_recursively() {
        let mut db = models::AppDatabase::default();
        storage::create_collection(&mut db, "Arsip Riset", None, None, 1000).unwrap();
        let raw_backup = backup::export_backup_json(&db, 2000).unwrap();

        let mut prev_len = 0usize;
        for i in 0..12 {
            backup::apply_backup_json(&mut db, &raw_backup, "replace", 3000 + i).unwrap();
            let snap_raw = db.legacy.raw_json.as_ref().unwrap();
            let parsed: models::AppDatabase = serde_json::from_str(snap_raw).unwrap();
            assert!(!parsed.legacy.has_snapshot);
            assert!(parsed.legacy.raw_json.is_none());
            if i > 0 {
                assert_eq!(snap_raw.len(), prev_len);
            }
            prev_len = snap_raw.len();
        }
        assert!(prev_len < 2048);
    }
}
