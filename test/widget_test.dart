import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakulink/main.dart';
import 'package:sakulink/services/platform_service.dart';
import 'package:sakulink/services/rust_bridge.dart';
import 'package:sakulink/state/app_controller.dart';

class _TestPlatformService extends PlatformService {
  @override
  Future<String?> consumeSharedText() async => null;

  @override
  Future<void> playTone(String kind, {required bool enabled}) async {}

  @override
  Future<void> hapticLight({required bool enabled}) async {}

  @override
  Future<void> hapticSelect({required bool enabled}) async {}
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
      expect(find.text('Buat koleksi'), findsOneWidget);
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
}
