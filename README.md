# SakuLink

**SakuLink** is an offline-first personal link organizer and cozy desk companion built with **Rust** (`sakulink_core`) and **Flutter**.

## Highlights

- **Warm Terracotta & Sage Aesthetic**: Tactile rounded Bento cards with seamless Light, Dark, and System themes.
- **Interactive Desk Companion**: Tap or pet your companion on Home, switch themes from the room scene, and customize shapes, eyes, accessories, colors, and textures in the Character Studio (`Teman di Home`).
- **2-Level Collections & Guardians**: Organize links into `Masuk`, main collections, and subfolders, each guarded by its own customizable companion.
- **Smart Local Search & Batch Actions**: Filter by collection, read/unread, favorite, archive, or 30-day Trash retention, sort results, and perform multi-select batch moves, archiving, or cleanup.
- **Rust Core FFI Engine**: Atomic JSON persistence, URL normalization, OpenGraph HTML metadata extraction, backup export/import preview, and legacy snapshot recovery written in Rust.
- **Self-Contained Backup & Transfer**: Export and preview `.json` backups locally via Android Storage Access Framework without cloud accounts.

## Architecture

- `rust_core/`: Pure-Rust FFI library (`sakulink_core`) compiled to Android (`arm64-v8a`, `x86_64`, `armeabi-v7a`) and desktop test targets.
- `lib/`: Flutter UI, `dart:ffi` bridge, preview cache service, custom procedural `CompanionPainter`, and reactive state management.
- `android/`: Android host configuration, Storage Access Framework handlers, share-intent ingestion, synthesized companion audio chimes, and adaptive icon assets.

## Development

```bash
cd rust_core
cargo test
cargo build --release --target aarch64-linux-android
cargo build --release --target x86_64-linux-android
cargo build --release --target armv7-linux-androideabi
cd ..
flutter test
flutter build apk --release
```
