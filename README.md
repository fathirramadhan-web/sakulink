<p align="center">
  <img src="assets/icon/app_icon.png" alt="SakuLink App Icon" width="84" />
</p>

<h1 align="center">SakuLink</h1>

<p align="center">
  <strong>Offline-first personal link organizer and interactive cozy desk companion powered by Rust FFI &amp; Flutter.</strong>
</p>

<p align="center">
  Warm Terracotta &amp; Sage UI · Procedural Canvas Mascot &amp; 6 Room Scenes · Native Rust Storage &amp; HTML Metadata Engine · Bilingual (EN / ID)
</p>

---

## Overview

**SakuLink** lets you collect, search, organize, and revisit web links locally on your device without cloud accounts, sign-ups, or external databases. Every bookmark and folder lives inside an atomic local JSON store managed by a compiled **Rust core (`sakulink_core`)** and surfaced through a reactive **Flutter** interface accompanied by an expressive desktop mascot that reacts to saves, duplicates, taps, pets, movement, dancing, and inactivity.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/home.png" alt="SakuLink Home Screen" width="220" /><br />
      <sub><b>Home &amp; Interactive Buddy Stage</b><br />Walk/dance controls, <code>FINDS</code> stack, quick link composer &amp; destination picker</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/scenes.png" alt="Character Backdrop Picker" width="220" /><br />
      <sub><b>6 Customizable Room Scenes</b><br />Warm Studio, Morning Garden, Cafe Corner, Calm Coast, Night Sky &amp; Reading Nook</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/finds_deck.png" alt="Fanned Pocket Findings Deck" width="220" /><br />
      <sub><b>Fanned Findings Deck</b><br />Swipeable card pairs from today's saves or recent pocket items</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/saved.png" alt="Saved Library and Collections" width="220" /><br />
      <sub><b>Saved Library &amp; Collections</b><br />2-level folders with peeking guardians, search, filters &amp; batch selection</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/me.png" alt="Me Summary Screen" width="220" /><br />
      <sub><b>Me Summary &amp; Quick Stats</b><br />Live companion mood over your chosen scene, totals, today &amp; unread shortcuts</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/settings.png" alt="Settings and Studio" width="220" /><br />
      <sub><b>Companion Studio &amp; Settings</b><br />Buddy studio, backdrop switcher, Light/Dark/System themes, EN/ID &amp; backups</sub>
    </td>
  </tr>
</table>

---

## Key Features

- **Offline-First Link Organizer**: Normalizes URLs, checks canonical duplicates (`http`/`https`, leading `www.`, and trailing `/` ignored cleanly), fetches OpenGraph/meta/favicon previews with bounded timeouts (`8s` request timeout, `262 KB` HTML limit, `2 MB` preview image cap), and caches thumbnails locally.
- **Duplicate Prevention & Showcase**: Re-saving an existing URL plays a confused head-shake (`Already saved!`) and opens `DuplicateShowcaseSheet` displaying the already-saved bookmark card for quick inspection or opening.
- **Interactive Cross-Screen Desk Companion**:
  - Procedurally rendered on Flutter `Canvas` (`CompanionPainter`) with 6 body shapes, 5 eye styles, 6 accessories, 6 colors, and 4 surface textures (`6` curated presets + procedural PRNG randomizer + undo history).
  - Responds uniformly across **Home**, **Saved**, **Me**, and **Settings** with tap, horizontal pet drag, `Left`/`Dance`/`Right` controls, paper-eating animation on new saves, angry reaction on `3–5` rapid taps, `360°` dizzy spin on `6` rapid taps, and automatic sleep after `10s` of inactivity.
- **6 Switchable Room Backdrops**: Switch between `Warm Studio`, `Morning Garden`, `Cafe Corner`, `Calm Coast`, `Night Sky`, and `Reading Nook` via the Home `Scene` button or Settings `Backdrop` row; persisted in Rust settings across restarts and backups.
- **2-Level Collection Guardians**: Organize links into `Inbox`, root collections, and one subfolder tier, each with a customizable guardian mascot peeking above its shelf card.
- **Smart Search, Filtering & 30-Day Trash**: Full-text search across title, URL, domain, description, and notes; status filters (`Unread`, `Read`, `Favorites`, `Archived`); sorting (`Newest`, `Oldest`, `Title A-Z`, `Domain A-Z`); multi-select batch operations; and automatic Trash cleanup after `30` days.
- **Self-Contained Backups & Share Target**: Export and import `.json` archives (`sakulink-backup` envelope) via Android Storage Access Framework with pre-import validation (`merge` or `replace` mode + rollback snapshot), plus direct Android `ACTION_SEND` text share ingestion.
- **Synthesized Native Audio & Bilingual Copy**: Real-time PCM sine chime synthesizer (`AudioTrack`) and haptic feedback wired through Kotlin platform channels, with full instant switching between **English** and **Bahasa Indonesia**.

---

## System Architecture

```mermaid
flowchart TB
    User["User & Android OS (Share Intent / SAF Picker)"]
    UI["Flutter Presentation Layer (Screens, Modals, Theme, AppStrings)"]
    Painters["Procedural Rendering Layer (CompanionPainter & RoomBackdropView)"]
    State["AppController (ChangeNotifier, Mood Timers, UI State)"]
    Services["LinkPreviewService (HTTP/OG Fetch) & PlatformService (MethodChannel)"]
    Host["Android Host (MainActivity.kt: Intent Ingestion, SAF Files, AudioTrack PCM)"]
    Bridge["RustBridge (dart:ffi C-ABI JSON Envelope & UTF-8 Memory Management)"]
    Rust["sakulink_core (Rust Library: 21 FFI Exports)"]
    Disk["Local App Storage (sakulink_db.json & previews/*.img)"]

    User --> UI
    User --> Host
    UI --> Painters
    UI --> State
    State --> Services
    Services --> Host
    State --> Bridge
    Services --> Bridge
    Bridge --> Rust
    Rust --> Disk
```

### Layer Breakdown

| Layer | Location | Responsibility |
| :--- | :--- | :--- |
| **UI & Modals** | `lib/screens/`, `lib/modals/` | Four root tabs (`Home`, `Saved`, `Me`, `Settings`) inside `IndexedStack`, plus sheets for Backdrop Picker, Buddy Studio, Fanned Findings Deck, Duplicate Showcase, Filters, Actions, Collections, and Backup Transfer. |
| **Custom Canvas & Motion** | `lib/widgets/` | Procedural vector mascot (`CompanionPainter`), cross-tab wrapper (`InteractiveCompanion`), interactive room (`CozyRoomScene`), 6 multi-theme scenes (`RoomBackdropView`), floating nav bar, cards, and toast notifications. |
| **State & Coordination** | `lib/state/app_controller.dart` | Owns companion mood state machine (`sleeping`, `idle`, `happy`, `eating`, `dancing`, `confused`, `angry`, `dizzy`), rapid-tap detection, inactivity auto-sleep timer, bookmark query filters, multi-select batch actions, and preview enrichment orchestration. |
| **Services & Native Bridge** | `lib/services/` | `RustBridge` loads `libsakulink_core.so` (Android) / `sakulink_core.dll` (Windows) via `dart:ffi` and marshals JSON payloads cleanly; `LinkPreviewService` handles bounded HTTP fetching; `PlatformService` wraps Kotlin platform channels. |
| **Android Host** | `android/app/src/main/kotlin/com/fathir/sakulink/MainActivity.kt` | Receives `ACTION_SEND` share intents, manages `ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT` SAF streams for backups, launches external URLs, and synthesizes 16-bit PCM mascot chimes. |
| **Rust Engine** | `rust_core/src/` | Compiled crate (`sakulink_core`, `cdylib` + `rlib`) split into `models.rs`, `storage.rs`, `metadata.rs`, `companion.rs`, `backup.rs`, and `lib.rs` (21 `sakulink_*` `extern "C"` entry points). Writes atomically via temp file rename to `sakulink_db.json`. |

---

## Core User Flows

### 1. Link Saving, Duplicate Guard & Metadata Enrichment

```mermaid
flowchart LR
    Input["Paste / Type URL or Android Share Intent"] --> Normalize["Rust: normalize_url & canonical_url_key"]
    Normalize --> Check{"Duplicate active bookmark?"}
    Check -- Yes --> Shake["Confused shake + Badge ('Already saved!')"]
    Shake --> Showcase["Open DuplicateShowcaseSheet"]
    Check -- No --> Store["Write bookmark to sakulink_db.json"]
    Store --> Eat["Paper-eating animation + Chime & Toast"]
    Eat --> Fetch["Async HTML fetch (max 262 KB, 8s timeout)"]
    Fetch --> Meta["Rust: sakulink_extract_metadata + cache thumbnail (max 2 MB)"]
    Meta --> Refresh["Update card & refresh UI stats"]
```

1. Entering a link on Home runs `normalize_url` in Rust to validate the host/port and normalize the scheme; when shared from another Android app, `AppController._extractSharedTarget` first extracts any embedded `http`/`https` URL from captions before normalization.
2. `sakulink_add_bookmark` compares the normalized canonical key against existing active bookmarks (ignoring protocol differences, `www.`, and trailing slashes).
3. If unique, `CozyRoomScene` animates a miniature note flying into the companion's pocket/mouth while background enrichment scrapes `<title>`, OpenGraph tags, descriptions, and preview images safely within size and timeout limits.
4. If already saved, insertion is blocked cleanly, the mascot shakes its head, and `DuplicateShowcaseSheet` reveals the existing record so you can edit or open it immediately.

### 2. Companion Mood & Gesture State Machine

```mermaid
stateDiagram-v2
    [*] --> sleeping : Startup / 10s inactivity
    sleeping --> idle : 1st tap (wake up)
    idle --> happy : Single tap / horizontal pet drag
    idle --> dancing : Dance button
    dancing --> idle : Stop dance button
    angry --> dizzy : 6th rapid tap (within 900ms gap)
    happy --> angry : 3 to 5 rapid taps (within 900ms gap)
    idle --> angry : 3 to 5 rapid taps (within 900ms gap)
    idle --> eating : New bookmark saved
    idle --> confused : Duplicate URL attempted
    angry --> sleeping : 10s inactivity
    dizzy --> sleeping : 10s inactivity
    happy --> sleeping : 10s inactivity
    eating --> happy : ~1.8s post-chomp
```

- All states stay synchronized across tabs via `AppController`, so tapping or switching backdrops on **Home**, **Me**, or **Settings** updates every mounted companion view seamlessly.

### 3. Collections, Trash Lifecycle & Local Backup

- **Collections**: Folders support up to two hierarchy levels (`Main folder` -> `Subfolder`), plus default `Inbox`. Long-pressing any collection card or subfolder chip opens companion guardian editing and deletion controls (deleted folder links safely return to `Inbox`).
- **Trash Retention**: Deleting a bookmark moves it to `Trash` with a `deleted_at` timestamp; `load_db` in Rust automatically purges expired items older than `30` days (`TRASH_RETENTION_MS`).
- **Backup & Recovery**: Exporting produces a portable `.json` envelope (`format: "sakulink-backup"`). Importing validates the structure via `sakulink_preview_backup`, saves an automatic pre-restore snapshot into `legacy`, and applies either `merge` or `replace` mode atomically.

---

## Project Structure

```text
sakulink/
├── assets/
│   └── icon/
│       └── app_icon.png              # SakuLink launcher & README app icon
├── docs/
│   └── images/                       # Verified UI screenshots referenced in README
├── android/
│   └── app/src/main/
│       ├── jniLibs/                  # Prebuilt sakulink_core .so (arm64-v8a, armeabi-v7a, x86_64)
│       └── kotlin/com/fathir/sakulink/MainActivity.kt
├── rust_core/
│   ├── Cargo.toml
│   └── src/
│       ├── lib.rs                    # 21 C-ABI FFI exports & unit tests
│       ├── models.rs                 # Core structs & serde defaults
│       ├── storage.rs                # Atomic DB I/O, queries, collections & 30-day trash purge
│       ├── metadata.rs               # URL normalization, canonical keys & HTML/OG parser
│       ├── companion.rs              # 6 presets & deterministic mascot randomizer
│       └── backup.rs                 # JSON export, preview validation & merge/replace restore
├── lib/
│   ├── main.dart                     # App shell, IndexedStack navigation & MethodChannel hookup
│   ├── l10n/app_strings.dart         # Bilingual English & Indonesian strings
│   ├── models/app_models.dart        # Immutable Dart models & RoomSceneOption presets
│   ├── theme/app_theme.dart          # Warm Terracotta & Sage Light/Dark palettes
│   ├── state/app_controller.dart     # State notifier, companion state machine & workflows
│   ├── services/                     # RustBridge (dart:ffi), LinkPreviewService, PlatformService
│   ├── screens/                      # HomeScreen, SavedScreen, MeScreen, SettingsScreen, PrivacyScreen
│   ├── modals/                       # Backdrop picker, Buddy studio, Fanned deck, Duplicate showcase, Backup
│   └── widgets/                      # CompanionPainter, CozyRoomScene, RoomBackdropView, InteractiveCompanion
└── test/
    └── widget_test.dart              # Rust FFI integration & multi-screen widget tests
```

---

## Building & Running Tests

### 1. Rust Core (`sakulink_core`)

Run unit tests and compile the native shared libraries for desktop testing (`sakulink_core.dll` / `.so`) and Android ABIs (`aarch64-linux-android`, `armv7-linux-androideabi`, `x86_64-linux-android`):

```bash
cd rust_core
cargo test
cargo build --release

cargo build --release --target aarch64-linux-android
cargo build --release --target armv7-linux-androideabi
cargo build --release --target x86_64-linux-android
```

Copy the Android shared objects into `android/app/src/main/jniLibs/<abi>/libsakulink_core.so`.

### 2. Flutter Static Analysis, Tests & Android APK

```bash
flutter analyze
flutter test
flutter build apk --release
```
