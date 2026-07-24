import 'dart:convert';
import 'dart:io';

import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/services/rust_bridge.dart';

class LinkPreviewService {
  final RustBridge _bridge;

  LinkPreviewService(this._bridge);

  Future<LinkMetadata> fetchMetadata(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 7);
    try {
      final uri = Uri.parse(url);
      final req = await client.getUrl(uri);
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Mobile Safari/537.36',
      );
      req.headers.set(HttpHeaders.acceptHeader, 'text/html,application/xhtml+xml');
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode >= 200 && res.statusCode < 400) {
        final chunks = <int>[];
        await for (final part in res) {
          chunks.addAll(part);
          if (chunks.length > 262144) break;
        }
        final html = utf8.decode(chunks, allowMalformed: true);
        return _bridge.extractMetadata(html, url);
      }
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    final norm = _bridge.normalizeUrl(url);
    return LinkMetadata(
      url: norm['url'] ?? url,
      domain: norm['domain'] ?? '',
      title: norm['domain'] ?? url,
      description: '',
      imageUrl: '',
    );
  }

  Future<String> downloadPreviewImage(
    String dataDir,
    String bookmarkId,
    String imageUrl,
  ) async {
    if (imageUrl.isEmpty) return '';
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final uri = Uri.parse(imageUrl);
      final req = await client.getUrl(uri);
      req.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0');
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final bytes = <int>[];
        await for (final part in res) {
          bytes.addAll(part);
          if (bytes.length > 2 * 1024 * 1024) return '';
        }
        if (bytes.isEmpty) return '';
        final dir = Directory('$dataDir/previews');
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        final file = File('${dir.path}/$bookmarkId.img');
        await file.writeAsBytes(bytes, flush: true);
        return file.path;
      }
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    return '';
  }

  Future<void> clearCachedPreviews(String dataDir) async {
    final dir = Directory('$dataDir/previews');
    if (dir.existsSync()) {
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    }
    _bridge.clearPreviewCacheMeta(dataDir);
  }
}
