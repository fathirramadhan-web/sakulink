import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/main.dart';
import 'package:sakulink/modals/bookmark_actions_sheet.dart';
import 'package:sakulink/modals/companion_studio_sheet.dart';
import 'package:sakulink/modals/filter_sort_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/screens/home_screen.dart';
import 'package:sakulink/screens/me_screen.dart';
import 'package:sakulink/screens/saved_screen.dart';
import 'package:sakulink/screens/settings_screen.dart';
import 'package:sakulink/services/link_preview_service.dart';
import 'package:sakulink/services/platform_service.dart';
import 'package:sakulink/services/rust_bridge.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/widgets/companion_painter.dart';
import 'package:sakulink/widgets/floating_nav_bar.dart';
import 'package:sakulink/widgets/interactive_companion.dart';

class _TestPlatformService extends PlatformService {
  String? nextSharedText;

  @override
  Future<String?> consumeSharedText() async {
    final val = nextSharedText;
    nextSharedText = null;
    return val;
  }

  @override
  Future<void> playTone(String kind, {required bool enabled}) async {}

  @override
  Future<void> hapticLight({required bool enabled}) async {}

  @override
  Future<void> hapticSelect({required bool enabled}) async {}
}

class _SlowPreviewService extends LinkPreviewService {
  Completer<LinkMetadata>? pendingFetch;
  Completer<void>? pendingClear;

  _SlowPreviewService(super.bridge);

  @override
  Future<LinkMetadata> fetchMetadata(String url) {
    final c = pendingFetch;
    if (c != null) return c.future;
    return Future.value(
      LinkMetadata(
        url: url,
        domain: Uri.tryParse(url)?.host ?? '',
        title: 'Title for $url',
        description: '',
        imageUrl: '',
      ),
    );
  }

  @override
  Future<void> clearCachedPreviews(String dataDir) async {
    final c = pendingClear;
    if (c != null) {
      await c.future;
    }
    await super.clearCachedPreviews(dataDir);
  }
}

void main() {
  test('Rust FFI storage, duplicate prevention, collection, backup, and trash flow',
      () {
    final tempDir = Directory.systemTemp.createTempSync('sakulink_rust_');
    try {
      final bridge = RustBridge();
      final col = bridge.createCollection(tempDir.path, name: 'Desain UI');
      final res1 = bridge.addBookmark(
        tempDir.path,
        url: 'https://flutter.dev',
        title: 'Flutter Dev',
        collectionId: col.id,
      );
      expect(res1.duplicate, false);
      expect(res1.bookmark.domain, 'flutter.dev');

      final res2 = bridge.addBookmark(
        tempDir.path,
        url: 'http://www.flutter.dev/',
      );
      expect(res2.duplicate, true);
      expect(res2.bookmark.id, res1.bookmark.id);

      bridge.updateBookmark(tempDir.path, {
        'id': res1.bookmark.id,
        'is_favorite': true,
      });

      final state = bridge.getState(tempDir.path);
      expect(state.stats.totalSaved, 1);
      expect(state.stats.favorites, 1);
      expect(state.stats.collections, 1);

      final backup = bridge.exportBackup(tempDir.path);
      final preview = bridge.previewBackup(backup);
      expect(preview.valid, true);
      expect(preview.bookmarkCount, 1);

      bridge.updateBookmark(tempDir.path, {
        'id': res1.bookmark.id,
        'move_to_trash': true,
      });
      expect(bridge.getState(tempDir.path).stats.trashCount, 1);
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'SakuLink navigation, movement, dance, fanned pocket deck, and studio render',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_ui_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://dart.dev',
        title: 'Dart programming language',
      );
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://blog.github.com',
        title: 'Raising the bar for code',
      );
      ctrl.resetFilters();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Tempel link untuk disimpan...'), findsOneWidget);
      expect(find.text('Sentuh atau usap temanmu'), findsNothing);
      expect(find.text('Buat koleksi'), findsOneWidget);
      expect(find.text('Latar'), findsOneWidget);
      expect(find.text('Kiri'), findsOneWidget);
      expect(find.text('Kanan'), findsOneWidget);
      expect(find.text('Menari'), findsOneWidget);

      await tester.tap(find.text('Kiri'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(ctrl.companionOffset, lessThan(0));

      await tester.tap(find.text('Kanan'));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Menari'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(ctrl.isDancing, true);
      expect(find.text('Joget!'), findsOneWidget);

      await tester.tap(find.text('Joget!'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(ctrl.isDancing, false);

      await tester.tap(find.text('TEMUAN'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Temuan hari ini'), findsOneWidget);
      expect(find.text('1–2 dari 2'), findsOneWidget);
      expect(find.text('dart.dev'), findsOneWidget);
      expect(find.text('blog.github.com'), findsOneWidget);

      await tester.tap(find.text('Rak'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Rak temuanmu'), findsOneWidget);

      await tester.tap(find.text('Me'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Ringkasanmu'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Ubah karakter'), findsOneWidget);
      expect(find.text('Tampilan'), findsOneWidget);

      await tester.tap(find.text('Ubah karakter'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Teman di Home'), findsOneWidget);
      await tester.ensureVisible(find.text('Racik sendiri'));
      await tester.tap(find.text('Racik sendiri'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Badan'), findsOneWidget);
      expect(find.text('Tekstur'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Companion rapid tap 3x angry, 6x dizzy, auto-sleep, and cross-screen interaction',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_mood_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
        sleepTimeout: const Duration(milliseconds: 500),
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pump(const Duration(milliseconds: 550));
      expect(ctrl.mood, CompanionMood.sleeping);
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text('Z z'),
        ),
        findsOneWidget,
      );

      final homeBuddy = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(CompanionWidget),
          )
          .first;

      await tester.tap(homeBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.idle);

      await tester.tap(homeBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.happy);

      await tester.tap(homeBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.angry);
      expect(ctrl.angryEventTick, 1);
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text('Hmph!'),
        ),
        findsOneWidget,
      );

      await tester.tap(homeBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(homeBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(homeBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.dizzy);
      expect(ctrl.dizzyEventTick, 1);
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text('Pusing!'),
        ),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 550));
      expect(ctrl.mood, CompanionMood.sleeping);

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(ctrl.mood, CompanionMood.sleeping);

      final savedBuddy = find
          .descendant(
            of: find.byType(SavedScreen),
            matching: find.byType(InteractiveCompanion),
          )
          .first;

      await tester.tap(savedBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(savedBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(savedBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.angry);
      expect(
        find.descendant(
          of: find.byType(SavedScreen),
          matching: find.text('Hmph!'),
        ),
        findsWidgets,
      );

      await tester.tap(savedBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(savedBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(savedBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.dizzy);
      expect(
        find.descendant(
          of: find.byType(SavedScreen),
          matching: find.text('Pusing!'),
        ),
        findsWidgets,
      );

      await tester.pump(const Duration(milliseconds: 550));
      expect(ctrl.mood, CompanionMood.sleeping);

      await tester.tap(find.text('Me'));
      await tester.pump(const Duration(milliseconds: 150));
      final meBuddy = find.descendant(
        of: find.byType(MeScreen),
        matching: find.byType(InteractiveCompanion),
      );
      await tester.tap(meBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(meBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(meBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.angry);
      expect(
        find.descendant(
          of: find.byType(MeScreen),
          matching: find.text('Hmph!'),
        ),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 550));
      expect(ctrl.mood, CompanionMood.sleeping);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      final settingsBuddy = find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(InteractiveCompanion),
      );
      await tester.tap(settingsBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(settingsBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tap(settingsBuddy);
      await tester.pump(const Duration(milliseconds: 30));
      expect(ctrl.mood, CompanionMood.angry);
      expect(
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text('Hmph!'),
        ),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 550));
      expect(ctrl.mood, CompanionMood.sleeping);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Companion backdrop picker on Home and Settings persists scene choice',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_bg_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Sentuh atau usap temanmu'), findsNothing);
      expect(ctrl.settings.roomScene, 'studio');

      await tester.tap(find.text('Latar'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Latar belakang karakter'), findsOneWidget);
      expect(find.text('Studio Hangat'), findsOneWidget);
      expect(find.text('Taman Pagi'), findsOneWidget);
      expect(find.text('Pojok Kafe'), findsOneWidget);
      expect(find.text('Pesisir Tenang'), findsOneWidget);
      expect(find.text('Langit Malam'), findsOneWidget);
      expect(find.text('Pojok Baca'), findsOneWidget);

      await tester.ensureVisible(find.text('Pesisir Tenang'));
      await tester.tap(find.text('Pesisir Tenang'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.settings.roomScene, 'pantai');

      await tester.tap(find.byIcon(Icons.close_rounded).last);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Latar belakang'), findsOneWidget);
      expect(find.text('Pesisir Tenang'), findsOneWidget);

      await tester.tap(find.text('Ganti latar'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.ensureVisible(find.text('Langit Malam'));
      await tester.tap(find.text('Langit Malam'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.settings.roomScene, 'bintang');

      await tester.tap(find.byIcon(Icons.close_rounded).last);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(ctrl.bridge.getState(tempDir.path).settings.roomScene, 'bintang');

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Share intent cold start and warm resume stay responsive without build-phase mutation',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_share_');
    try {
      final platform = _TestPlatformService()
        ..nextSharedText = 'Catatan belanja hari ini';
      final ctrl = AppController(
        platform: platform,
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(find.text('Format tautan tidak valid'), findsOneWidget);
      expect(ctrl.stats.totalSaved, 0);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.currentTab, 3);

      platform.nextSharedText = 'https://shared-sample.invalid/artikel';
      await ctrl.checkSharedIntent();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(ctrl.currentTab, 0);
      expect(ctrl.stats.totalSaved, 1);

      await tester.pump(const Duration(milliseconds: 1900));
      expect(ctrl.mood, CompanionMood.happy);

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('shared-sample.invalid'), findsWidgets);

      platform.nextSharedText = 'https://shared-sample.invalid/artikel';
      await ctrl.checkSharedIntent();
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(tester.takeException(), isNull);
      expect(find.text('Link sudah ada di sakumu'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded).last);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Link sudah ada di sakumu'), findsNothing);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Deep-jump from Me clears stale search input in Saved',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_search_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://rust-lang.org',
        title: 'Rust Language',
      );
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://dart.dev',
        title: 'Dart Language',
      );
      ctrl.resetFilters();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));

      final searchField = find.descendant(
        of: find.byType(SavedScreen),
        matching: find.byType(TextField),
      );
      await tester.enterText(searchField, 'rust');
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.bookmarks.length, 1);
      expect(tester.widget<TextField>(searchField).controller!.text, 'rust');

      await tester.tap(find.text('Me'));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Disimpan hari ini'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(ctrl.currentTab, 1);
      expect(ctrl.query.search, '');
      expect(ctrl.bookmarks.length, 2);
      expect(tester.widget<TextField>(searchField).controller!.text, '');

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Move collection sheet scrolls long list and renders clean subfolder prefix',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_movecol_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      final desain = ctrl.createCollection(name: 'Desain')!;
      ctrl.createCollection(name: 'Tipografi', parentId: desain.id);
      ctrl.createCollection(name: 'Ilustrasi', parentId: desain.id);
      for (var i = 1; i <= 7; i++) {
        ctrl.createCollection(name: 'Koleksi $i');
      }
      final podcast = ctrl.createCollection(name: 'Podcast')!;
      final saved = ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://example.org',
        title: 'Contoh Link',
      );
      ctrl.resetFilters();

      (bool, String?)? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () async {
                    picked = await showMoveCollectionDialog(
                      context,
                      controller: ctrl,
                      currentId: saved.bookmark.collectionId,
                    );
                  },
                  child: const Text('Buka pindah'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka pindah'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(tester.takeException(), isNull);
      expect(find.text('Pindah ke koleksi'), findsOneWidget);
      expect(find.text('└ Tipografi'), findsOneWidget);
      expect(find.text('└ Ilustrasi'), findsOneWidget);
      expect(find.textContaining('â'), findsNothing);

      await tester.drag(find.byType(ListView).last, const Offset(0, -450));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.ensureVisible(find.text('Podcast'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Podcast'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(picked, (true, podcast.id));

      // Also verify FilterSortSheet renders clean tree prefix without mojibake.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showFilterSortSheet(context, controller: ctrl),
                  child: const Text('Buka filter'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka filter'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.textContaining('Semua bookmark').last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.textContaining('  └ Tipografi'), findsWidgets);
      expect(find.textContaining('â'), findsNothing);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('Deleting parent collection resets active subfolder filter', () async {
    final tempDir = Directory.systemTemp.createTempSync('sakulink_delparent_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final desain = ctrl.createCollection(name: 'Desain')!;
      final tipografi =
          ctrl.createCollection(name: 'Tipografi', parentId: desain.id)!;
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://design.example.com',
        title: 'Design',
        collectionId: desain.id,
      );
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://type.example.com',
        title: 'Type',
        collectionId: tipografi.id,
      );
      ctrl.setActiveDestination(tipografi.id);
      ctrl.updateQuery(collectionId: () => tipografi.id);
      expect(ctrl.bookmarks.length, 1);

      ctrl.deleteCollection(desain.id);
      expect(ctrl.query.collectionId, isNull);
      expect(ctrl.settings.activeDestinationId, isNull);
      expect(ctrl.collections, isEmpty);
      expect(ctrl.bookmarks.length, 2);
      expect(ctrl.stats.inboxCount, 2);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Sibling subfolder chips remain visible when selecting a child',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_subchips_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final desain = ctrl.createCollection(name: 'Desain')!;
      final tipografi =
          ctrl.createCollection(name: 'Tipografi', parentId: desain.id)!;
      final ilustrasi =
          ctrl.createCollection(name: 'Ilustrasi', parentId: desain.id)!;
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://type.example.com',
        title: 'Type Guide',
        collectionId: tipografi.id,
      );
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://illus.example.com',
        title: 'Illus Guide',
        collectionId: ilustrasi.id,
      );
      ctrl.resetFilters();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Desain'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Tipografi (1)'), findsOneWidget);
      expect(find.text('Ilustrasi (1)'), findsOneWidget);
      expect(ctrl.bookmarks.length, 2);

      await tester.tap(find.text('Tipografi (1)'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(ctrl.query.collectionId, tipografi.id);
      expect(ctrl.bookmarks.length, 1);
      expect(find.text('Tipografi (1)'), findsOneWidget);
      expect(find.text('Ilustrasi (1)'), findsOneWidget);

      await tester.tap(find.text('Ilustrasi (1)'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(ctrl.query.collectionId, ilustrasi.id);
      expect(ctrl.bookmarks.length, 1);
      expect(find.text('Tipografi (1)'), findsOneWidget);

      await tester.tap(find.text('Ilustrasi (1)'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(ctrl.query.collectionId, desain.id);
      expect(ctrl.bookmarks.length, 2);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('FilterSortSheet previews accurate link count before applying',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_filtercnt_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final bm1 = ctrl.bridge
          .addBookmark(tempDir.path, url: 'https://one.example.com', title: 'One')
          .bookmark;
      ctrl.bridge
          .addBookmark(tempDir.path, url: 'https://two.example.com', title: 'Two');
      ctrl.bridge.updateBookmark(tempDir.path, {
        'id': bm1.id,
        'is_favorite': true,
      });
      ctrl.resetFilters();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showFilterSortSheet(context, controller: ctrl),
                  child: const Text('Buka filter'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka filter'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Lihat 2 link'), findsOneWidget);

      await tester.tap(find.textContaining('Semua bookmark').last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Arsip (0)').last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Lihat 0 link'), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<String>).first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Semua bookmark (2)').last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Favorit').last);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Lihat 1 link'), findsOneWidget);

      await tester.tap(find.text('Reset'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Lihat 2 link'), findsOneWidget);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Batch unarchive from archive view displays confirmation toast',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_unarchive_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final bm = ctrl.bridge
          .addBookmark(
            tempDir.path,
            url: 'https://archive.example.com',
            title: 'Archived Item',
          )
          .bookmark;
      ctrl.bridge.updateBookmark(tempDir.path, {
        'id': bm.id,
        'is_archived': true,
      });
      ctrl.jumpToSavedFilter(scope: 'archived');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Pilih'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Archived Item'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Keluarkan'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(ctrl.toastMessage, '1 temuan dikeluarkan dari Arsip.');
      expect(find.text('1 temuan dikeluarkan dari Arsip.'), findsOneWidget);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Empty trash requires confirmation before permanent deletion',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_emptytrash_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final b1 = ctrl.bridge
          .addBookmark(tempDir.path, url: 'https://t1.example.com', title: 'T1')
          .bookmark;
      final b2 = ctrl.bridge
          .addBookmark(tempDir.path, url: 'https://t2.example.com', title: 'T2')
          .bookmark;
      ctrl.bridge.updateBookmark(tempDir.path, {
        'id': b1.id,
        'move_to_trash': true,
      });
      ctrl.bridge.updateBookmark(tempDir.path, {
        'id': b2.id,
        'move_to_trash': true,
      });
      ctrl.jumpToSavedFilter(scope: 'trash');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      expect(ctrl.stats.trashCount, 2);

      await tester.tap(find.text('Kosongkan Sampah'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Kosongkan Sampah?'), findsOneWidget);
      expect(ctrl.stats.trashCount, 2);

      await tester.tap(find.text('Batal'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(ctrl.stats.trashCount, 2);

      await tester.tap(find.text('Kosongkan Sampah'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Hapus permanen'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(ctrl.stats.trashCount, 0);
      expect(find.text('Sampah masih bersih.'), findsOneWidget);
      expect(ctrl.toastMessage, '2 item di Sampah dihapus permanen.');

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('FannedPocketDeck closes when tapping outer barrier scrim',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_deckscrim_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('TEMUAN'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Kantongmu masih lapang'), findsOneWidget);

      await tester.tap(find.text('Kantongmu masih lapang'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Kantongmu masih lapang'), findsOneWidget);

      await tester.tapAt(const Offset(216, 80));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Kantongmu masih lapang'), findsNothing);

      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://deck.example.com',
        title: 'Deck Card',
      );
      ctrl.resetFilters();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('TEMUAN'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Deck Card'), findsOneWidget);

      await tester.tapAt(const Offset(216, 80));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Deck Card'), findsNothing);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Landscape nav clears Home controls, Studio adapts to 360dp IME, and icon buttons expose Semantics',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_layout_');
    try {
      final ctrl = AppController(
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.bridge.addBookmark(
        tempDir.path,
        url: 'https://a11y.example.com',
        title: 'Accessibility Check',
      );
      ctrl.resetFilters();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      final navTop = tester.getTopLeft(find.byType(FloatingNavBar)).dy;
      expect(tester.getBottomRight(find.text('Kiri')).dy, lessThanOrEqualTo(navTop));
      expect(tester.getBottomRight(find.text('Menari')).dy, lessThanOrEqualTo(navTop));
      expect(tester.getBottomRight(find.text('Kanan')).dy, lessThanOrEqualTo(navTop));

      await tester.tap(find.text('Kiri'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(ctrl.companionOffset, lessThan(0));

      // Verify icon button semantics on Home and Saved.
      final semanticsHandle = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Aktifkan tema gelap'), findsOneWidget);
      expect(find.bySemanticsLabel('Kirim tautan'), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.bySemanticsLabel('Tambah tautan baru'), findsOneWidget);
      expect(find.bySemanticsLabel('Filter dan urutan'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -320));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.bySemanticsLabel('Tandai favorit'), findsOneWidget);
      expect(find.bySemanticsLabel('Menu aksi temuan'), findsOneWidget);
      semanticsHandle.dispose();

      // Switch to 360x640dp Portrait with simulated IME open for Studio sheet.
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Me'));
      await tester.pump(const Duration(milliseconds: 150));
      final meNavTop = tester.getTopLeft(find.byType(FloatingNavBar)).dy;
      expect(
        tester.getBottomRight(find.text('Belum dibaca')).dy,
        lessThanOrEqualTo(meNavTop),
      );

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Ubah karakter'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      await tester.ensureVisible(find.text('Racik sendiri'));
      await tester.tap(find.text('Racik sendiri'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(tester.getBottomRight(find.text('Tekstur')).dx, lessThanOrEqualTo(360.0));

      tester.view.viewInsets = const FakeViewPadding(bottom: 840);
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
      expect(find.text('Simpan karakter'), findsOneWidget);

      await tester.ensureVisible(find.text('Tekstur'));
      await tester.tap(find.text('Tekstur'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Batal'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Link input clears immediately on save without wiping text typed during slow metadata fetch',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_race_');
    try {
      final bridge = RustBridge();
      final preview = _SlowPreviewService(bridge)
        ..pendingFetch = Completer<LinkMetadata>();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: preview,
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      final linkField = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(TextField),
      );

      await tester.enterText(linkField, 'https://first-slow.example.com');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Kirim tautan'));
      await tester.pump();

      expect(ctrl.isSavingLink, isTrue);
      expect(tester.widget<TextField>(linkField).controller!.text, '');

      await tester.enterText(linkField, 'https://second-queued.example.com');
      await tester.pump();

      preview.pendingFetch!.complete(
        const LinkMetadata(
          url: 'https://first-slow.example.com',
          domain: 'first-slow.example.com',
          title: 'Slow Site Title',
          description: '',
          imageUrl: '',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(ctrl.isSavingLink, isFalse);
      expect(
        tester.widget<TextField>(linkField).controller!.text,
        'https://second-queued.example.com',
      );
      expect(ctrl.bookmarks.first.title, 'Slow Site Title');

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Switching language between Indonesian and English updates screens, modals, companion copy, and errors without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_lang_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      expect(ctrl.language, 'id');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Tampilan'), findsOneWidget);
      expect(find.text('Bahasa'), findsOneWidget);

      await tester.ensureVisible(find.text('English'));
      await tester.tap(find.text('English'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(ctrl.language, 'en');
      expect(tester.takeException(), isNull);
      expect(find.text('Language switched to English.'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Edit buddy'), findsOneWidget);
      expect(find.text('Change scene'), findsOneWidget);
      expect(find.text('Stored locally on this device.'), findsAtLeastNWidgets(1));

      await tester.ensureVisible(find.text('Privacy policy'));
      await tester.tap(find.text('Privacy policy'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('SakuLink Privacy Policy'), findsOneWidget);
      await tester.tap(find.text('Back to SakuLink'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      await tester.tap(find.text('Home'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Zzz... taking a quick nap.'), findsAtLeastNWidgets(1));
      expect(find.text('Paste a link to save...'), findsOneWidget);
      expect(find.text('New collection'), findsOneWidget);
      expect(find.text('Save to'), findsOneWidget);
      expect(find.text('FINDS'), findsOneWidget);
      expect(find.text('Scene'), findsOneWidget);
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Dance'), findsOneWidget);
      expect(find.text('Right'), findsOneWidget);

      final linkField = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(TextField),
      );
      await tester.enterText(linkField, 'ftp://invalid.example.com');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Save link'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Use an http or https link'), findsOneWidget);

      await tester.enterText(linkField, 'https://lang-test.example.com');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Save link'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Saved to Inbox.'), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Your shelf'), findsOneWidget);
      expect(find.text('Search your finds...'), findsOneWidget);
      expect(find.text('COLLECTIONS'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Filter & sort'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Filter & sort'), findsOneWidget);
      expect(find.text('View 1 links'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      await tester.tap(find.text('Me'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Your summary'), findsOneWidget);
      expect(find.text('Saved today'), findsOneWidget);
      expect(find.text('Archived finds'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Selected language persists across restarts and can switch back to Indonesian',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_lang_persist_');
    try {
      final bridge = RustBridge();
      final ctrl1 = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl1.init();
      ctrl1.setLanguage('en');
      await tester.pump(const Duration(seconds: 4));
      ctrl1.dispose();

      final ctrl2 = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl2.init();
      expect(ctrl2.language, 'en');
      expect(ctrl2.settings.language, 'en');
      expect(ctrl2.companionMessage, 'Zzz... taking a quick nap.');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl2));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.ensureVisible(find.text('Indonesia'));
      await tester.tap(find.text('Indonesia'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(ctrl2.language, 'id');
      expect(find.text('Tampilan'), findsOneWidget);
      expect(find.text('Bahasa diubah ke Indonesia.'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      ctrl2.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Moving or editing a bookmark back to Inbox clears collectionId',
      (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('sakulink_bm_inbox_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final col = ctrl.createCollection(name: 'Desain')!;
      ctrl.setActiveDestination(col.id);
      await ctrl.saveLink('https://move-inbox.example.com');
      await tester.pump(const Duration(seconds: 4));
      expect(ctrl.bookmarks.single.collectionId, col.id);

      ctrl.moveBookmarkToCollection(ctrl.bookmarks.single.id, null);
      await tester.pump(const Duration(seconds: 4));
      expect(ctrl.bookmarks.single.collectionId, isNull);

      ctrl.moveBookmarkToCollection(ctrl.bookmarks.single.id, col.id);
      await tester.pump(const Duration(seconds: 4));
      expect(ctrl.bookmarks.single.collectionId, col.id);

      ctrl.updateBookmarkDetails(
        ctrl.bookmarks.single.id,
        title: 'Updated Title',
        note: 'Note',
        collectionId: null,
      );
      await tester.pump(const Duration(seconds: 4));
      expect(ctrl.bookmarks.single.collectionId, isNull);

      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Home Save-to destination can switch from collection back to Inbox',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_dest_inbox_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      final col = ctrl.createCollection(name: 'Riset UI')!;

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.descendant(of: find.byType(HomeScreen), matching: find.text('Masuk')),
        findsOneWidget,
      );

      ctrl.setActiveDestination(col.id);
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.settings.activeDestinationId, col.id);
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text('Riset UI'),
        ),
        findsOneWidget,
      );

      ctrl.setActiveDestination(null);
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.settings.activeDestinationId, isNull);
      expect(
        find.descendant(of: find.byType(HomeScreen), matching: find.text('Masuk')),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Bottom sheets with ListTile provide Material ancestor without framework errors',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_listtile_sheet_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      final col = ctrl.createCollection(name: 'Artikel')!;
      await ctrl.saveLink('https://sheet-material.example.com');
      await tester.pump(const Duration(seconds: 4));

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      // Open DestinationPickerSheet from Home and pick a collection then Inbox
      await tester.tap(find.descendant(
        of: find.byType(HomeScreen),
        matching: find.text('Masuk'),
      ));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Artikel').last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(ctrl.settings.activeDestinationId, col.id);

      // Open BookmarkActionsSheet in Saved
      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.bySemanticsLabel('Menu aksi temuan').first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('Tutup').last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Open collection long-press sheet in Saved
      await tester.longPress(find.text('Artikel').first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Ubah penjaga koleksi'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Duplicate showcase sheet reflects favorite toggles for archived links and scrolls in landscape',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 720);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_dup_sheet_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      final saved = await ctrl.saveLink('https://dup-archive.example.com');
      await tester.pump(const Duration(seconds: 4));
      ctrl.archiveBookmark(saved!.bookmark, archive: true);
      expect(ctrl.bookmarks, isEmpty);

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      final linkField = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(TextField),
      );
      await tester.enterText(linkField, 'https://dup-archive.example.com');
      await tester.pump();
      await tester.ensureVisible(find.bySemanticsLabel('Kirim tautan'));
      await tester.tap(find.bySemanticsLabel('Kirim tautan'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(tester.takeException(), isNull);
      expect(find.text('Link sudah ada di sakumu'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Tandai favorit'));
      await tester.tap(find.bySemanticsLabel('Tandai favorit'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Hapus dari favorit'), findsOneWidget);
      expect(
        ctrl.bookmarkById(saved.bookmark.id, isArchived: true)?.isFavorite,
        isTrue,
      );

      await tester.tap(find.bySemanticsLabel('Hapus dari favorit'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Tandai favorit'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Double-tap or dismissing clear-cache dialog while clearing never pops root route',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_pop_guard_');
    try {
      final bridge = RustBridge();
      final preview = _SlowPreviewService(bridge)
        ..pendingClear = Completer<void>();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: preview,
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.ensureVisible(find.text('Hapus data cache preview'));
      await tester.tap(find.text('Hapus data cache preview'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('Bersihkan cache'), findsOneWidget);
      await tester.tap(find.text('Bersihkan cache'));
      await tester.pump();
      // Rapid second tap & scrim dismissal while clear is still awaiting
      await tester.tap(find.text('Bersihkan cache'), warnIfMissed: false);
      await tester.tapAt(const Offset(100, 100));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      preview.pendingClear!.complete();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Slow metadata fetch preserves user-edited title and handles controller dispose safely',
      (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('sakulink_dispose_race_');
    try {
      final bridge = RustBridge();
      final preview = _SlowPreviewService(bridge)
        ..pendingFetch = Completer<LinkMetadata>();
      final ctrl1 = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: preview,
        overrideDataDir: tempDir.path,
      );
      await ctrl1.init();

      final saveFuture = ctrl1.saveLink('https://slow-edit.example.com');
      await tester.pump();
      final savedId = ctrl1.bookmarks.single.id;

      // User renames title while metadata fetch is still pending
      ctrl1.updateBookmarkDetails(
        savedId,
        title: 'My Custom Title',
        note: 'Custom Note',
        collectionId: null,
      );

      preview.pendingFetch!.complete(
        const LinkMetadata(
          url: 'https://slow-edit.example.com',
          domain: 'slow-edit.example.com',
          title: 'Remote Page Title',
          description: 'Remote Description',
          imageUrl: '',
        ),
      );
      await saveFuture;
      expect(ctrl1.bookmarks.single.title, 'My Custom Title');
      expect(ctrl1.bookmarks.single.description, 'Remote Description');
      await tester.pump(const Duration(seconds: 4));
      ctrl1.dispose();

      // Now verify disposing mid-fetch does not throw or leak timers
      final preview2 = _SlowPreviewService(bridge)
        ..pendingFetch = Completer<LinkMetadata>();
      final ctrl2 = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: preview2,
        overrideDataDir: tempDir.path,
      );
      await ctrl2.init();
      final save2 = ctrl2.saveLink('https://dispose-midflight.example.com');
      await tester.pump();
      ctrl2.dispose();
      preview2.pendingFetch!.complete(
        const LinkMetadata(
          url: 'https://dispose-midflight.example.com',
          domain: 'dispose-midflight.example.com',
          title: 'Late Title',
          description: '',
          imageUrl: '',
        ),
      );
      await save2;
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('LinkPreviewService times out on stalled HTTP body stream without hanging',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final openResponses = <HttpResponse>[];
    final sub = server.listen((req) {
      req.response.statusCode = 200;
      req.response.headers.contentType = ContentType.html;
      req.response.write('<head><title>Partial');
      req.response.flush();
      openResponses.add(req.response);
      // Intentionally leave body open and stalled
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_stalled_http_');
    try {
      final bridge = RustBridge();
      final service = LinkPreviewService(
        bridge,
        requestTimeout: const Duration(milliseconds: 200),
      );
      final meta = await service.fetchMetadata(
        'http://127.0.0.1:${server.port}/stall.html',
      );
      expect(meta.domain, '127.0.0.1');
      expect(meta.title, '127.0.0.1');

      final img = await service.downloadPreviewImage(
        tempDir.path,
        'bm_stall',
        'http://127.0.0.1:${server.port}/stall.png',
      );
      expect(img, '');
    } finally {
      for (final res in openResponses) {
        try {
          await res.close();
        } catch (_) {}
      }
      await sub.cancel();
      await server.close(force: true);
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Share intent extracts URL from caption text and dismisses pushed PrivacyScreen before saving',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_share_caption_');
    try {
      final bridge = RustBridge();
      final platform = _TestPlatformService();
      final ctrl = AppController(
        bridge: bridge,
        platform: platform,
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      // Navigate into PrivacyScreen so _MainShell / HomeScreen is occluded
      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.ensureVisible(find.text('Kebijakan privasi'));
      await tester.tap(find.text('Kebijakan privasi'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Kebijakan Privasi SakuLink'), findsOneWidget);

      // Simulate sharing multi-line caption + URL from another app
      platform.nextSharedText =
          'Artikel bagus nih!\nhttps://shared-caption.example.com/post?id=42.';
      await ctrl.checkSharedIntent();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('Kebijakan Privasi SakuLink'), findsNothing);
      expect(ctrl.currentTab, 0);
      expect(
        ctrl.bookmarks.any(
          (b) => b.url == 'https://shared-caption.example.com/post?id=42',
        ),
        isTrue,
      );

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('Long-pressing subfolder chip allows editing guardian and deleting subfolder',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_sub_actions_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      final parent = ctrl.createCollection(name: 'Desain')!;
      final sub = ctrl.createCollection(name: 'Tipografi', parentId: parent.id)!;

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Desain').first);
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('Tipografi (0)'), findsOneWidget);
      await tester.longPress(find.text('Tipografi (0)'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Ubah penjaga koleksi'), findsOneWidget);
      expect(find.text('Hapus koleksi'), findsOneWidget);

      await tester.tap(find.text('Hapus koleksi'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(ctrl.collections.any((c) => c.id == sub.id), isFalse);
      expect(ctrl.collections.any((c) => c.id == parent.id), isTrue);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'SavedScreen keeps alphabetical sort order across dates and formats prior years',
      (tester) async {
    const idStrings = AppStrings('id');
    const enStrings = AppStrings('en');
    final nowRef = DateTime(2026, 3, 10, 12, 0);
    final priorYearMs = DateTime(2025, 1, 15, 10, 0).millisecondsSinceEpoch;
    expect(idStrings.dateBucketLabel(priorYearMs, now: nowRef), '15 Januari 2025');
    expect(enStrings.dateBucketLabel(priorYearMs, now: nowRef), 'January 15, 2025');
    // Yesterday even when elapsed wall-clock difference is 23 hours
    final nowEarly = DateTime(2026, 3, 10, 22, 0);
    final yestLateMs = DateTime(2026, 3, 9, 23, 0).millisecondsSinceEpoch;
    expect(nowEarly.difference(DateTime(2026, 3, 9, 23, 0)).inDays, 0);
    expect(idStrings.dateBucketLabel(yestLateMs, now: nowEarly), 'Kemarin');
    expect(enStrings.dateBucketLabel(yestLateMs, now: nowEarly), 'Yesterday');

    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final tempDir = Directory.systemTemp.createTempSync('sakulink_sort_dates_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      final bToday = (await ctrl.saveLink('https://banana.example.com'))!.bookmark;
      await tester.pump(const Duration(seconds: 4));
      ctrl.updateBookmarkDetails(
        bToday.id,
        title: 'Banana',
        note: '',
        collectionId: null,
      );

      // Inject an older-day bookmark "Apple" directly via backup restore or JSON
      final dbFile = File('${tempDir.path}/sakulink_db.json');
      final rawDb = dbFile.readAsStringSync();
      final yesterdayMs =
          DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch;
      final injected = rawDb.replaceFirst(
        '"bookmarks": [',
        '"bookmarks": [{"id":"bm_old_apple","url":"https://apple.example.com","domain":"apple.example.com","title":"Apple","description":"","note":"","image_url":"","cached_image_path":"","collection_id":null,"is_favorite":false,"is_read":false,"is_archived":false,"deleted_at":null,"created_at":$yesterdayMs,"updated_at":$yesterdayMs},',
      );
      dbFile.writeAsStringSync(injected);
      ctrl.updateQuery(sort: 'title_asc');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(ctrl.bookmarks.map((b) => b.title).toList(), ['Apple', 'Banana']);
      expect(find.textContaining('Kemarin'), findsNothing);
      await tester.drag(
        find.descendant(
          of: find.byType(SavedScreen),
          matching: find.byType(CustomScrollView),
        ),
        const Offset(0, -340),
      );
      await tester.pump(const Duration(milliseconds: 150));

      final appleY = tester.getTopLeft(find.text('Apple')).dy;
      final bananaY = tester.getTopLeft(find.text('Banana')).dy;
      expect(appleY, lessThan(bananaY));

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Long collection names and scaled EditorialHeader render without overflow at 320dp',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final tempDir = Directory.systemTemp.createTempSync('sakulink_overflow_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        previewService: _SlowPreviewService(bridge),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.setLanguage('en');

      const longName =
          'Extremely Long Collection Name That Previously Overflowed Narrow Screens';
      final col = ctrl.createCollection(name: longName);
      expect(col, isNotNull);
      ctrl.setActiveDestination(col!.id);
      await ctrl.saveLink('https://narrow.example.com/item');
      await tester.pump(const Duration(seconds: 4));

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text(longName), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text(longName), findsWidgets);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'RecentFindingsSheet displays all >8 finds today and fits narrow 320dp screen without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final tempDir = Directory.systemTemp.createTempSync('sakulink_findings_');
    try {
      final bridge = RustBridge();
      for (var i = 0; i < 10; i++) {
        bridge.addBookmark(tempDir.path, url: 'https://today$i.example.com');
      }
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.setLanguage('en');

      expect(ctrl.stats.savedToday, 10);
      expect(ctrl.todayBookmarks.length, 10);

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('FINDS'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('1–2 of 10'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-260, 0));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('3–4 of 10'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'CompanionStudioSheet grids render without vertical overflow at 320dp',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final tempDir = Directory.systemTemp.createTempSync('sakulink_studio_320_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.setLanguage('en');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 150));

      showCompanionStudioSheet(
        tester.element(find.byType(HomeScreen)),
        controller: ctrl,
        initial: ctrl.companion.current,
        title: ctrl.tr.homeBuddyTitle,
        confirmLabel: ctrl.tr.saveBuddy,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(ctrl.tr.chooseBuddyTab), findsOneWidget);

      await tester.ensureVisible(find.text(ctrl.tr.customizeBuddyTab));
      await tester.pump();
      await tester.tap(find.text(ctrl.tr.customizeBuddyTab));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(ctrl.tr.partColor), findsOneWidget);

      await tester.ensureVisible(find.text(ctrl.tr.partColor));
      await tester.pump();
      await tester.tap(find.text(ctrl.tr.partColor));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'CreateCollectionSheet shows inline validation error for blank name and clears on edit',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final tempDir = Directory.systemTemp.createTempSync('sakulink_col_err_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.setLanguage('en');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(seconds: 4));

      await tester.tap(find.text(ctrl.tr.createCollection));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final submitBtn = find.descendant(
        of: find.byType(ElevatedButton),
        matching: find.text(ctrl.tr.createCollection),
      );
      await tester.tap(submitBtn);
      await tester.pump();

      expect(find.text('Collection name cannot be empty'), findsOneWidget);
      expect(ctrl.toastMessage, isNull);
      expect(ctrl.collections, isEmpty);

      await tester.enterText(
        find.byType(TextField).last,
        'Design Archive',
      );
      await tester.pump();
      expect(find.text('Collection name cannot be empty'), findsNothing);

      await tester.tap(submitBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(ctrl.collections.map((c) => c.name), ['Design Archive']);
      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Backup replace and legacy restore sync companion speech language and localize all Rust errors',
      (tester) async {
    const enStrings = AppStrings('en');
    expect(enStrings.localizeError('Pointer string kosong'),
        'Empty string pointer');
    expect(enStrings.localizeError('String UTF-8 tidak valid'),
        'Invalid UTF-8 string');
    expect(enStrings.localizeError('Query tidak valid: bad syntax'),
        'Invalid query: bad syntax');
    expect(enStrings.localizeError('Request tidak valid: missing field'),
        'Invalid request: missing field');
    expect(enStrings.localizeError('Gagal menyimpan data: disk full'),
        'Failed to save data: disk full');
    expect(enStrings.localizeError('Gagal membuat cadangan: io err'),
        'Failed to create backup: io err');

    final tempDir = Directory.systemTemp.createTempSync('sakulink_backup_i18n_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();

      // Capture Indonesian backup
      expect(ctrl.settings.language, 'id');
      final idBackup = ctrl.generateBackupJson();

      // Switch to English
      ctrl.setLanguage('en');
      expect(ctrl.companionMessage, const AppStrings('en').moodSleep);

      // Replace with Indonesian backup -> companion message should switch to Indonesian
      ctrl.applyBackupJson(idBackup, 'replace');
      expect(ctrl.settings.language, 'id');
      expect(ctrl.companionMessage, const AppStrings('id').moodSleep);

      // Restore legacy snapshot (which had English) -> companion message syncs back to English
      expect(ctrl.legacy.hasSnapshot, isTrue);
      ctrl.restoreLegacySnapshot();
      expect(ctrl.settings.language, 'en');
      expect(ctrl.companionMessage, const AppStrings('en').moodSleep);

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'Settings and Me tabs render without overflow at 320dp and 1.35x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final tempDir = Directory.systemTemp.createTempSync('sakulink_settings_320_');
    try {
      final bridge = RustBridge();
      final ctrl = AppController(
        bridge: bridge,
        platform: _TestPlatformService(),
        overrideDataDir: tempDir.path,
      );
      await ctrl.init();
      ctrl.setLanguage('en');

      await tester.pumpWidget(SakuLinkApp(controller: ctrl));
      await tester.pump(const Duration(seconds: 4));

      await tester.tap(find.text(ctrl.tr.navSettings));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text(ctrl.tr.changeBackdrop), findsOneWidget);

      await tester.ensureVisible(find.text(ctrl.tr.privacyPolicyTitle));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text(ctrl.tr.navMe));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.ensureVisible(find.text(ctrl.tr.archiveRowTitle));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.pump(const Duration(seconds: 4));
      ctrl.dispose();
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });
}
