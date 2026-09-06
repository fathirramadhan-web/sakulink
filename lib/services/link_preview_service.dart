import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/services/rust_bridge.dart';

class LinkPreviewService {
  final RustBridge _bridge;
  final Duration requestTimeout;

  LinkPreviewService(
    this._bridge, {
    this.requestTimeout = const Duration(seconds: 8),
  });

  Future<List<int>?> _readBoundedBytes(
    HttpClientResponse res, {
    required int maxBytes,
    required bool rejectOversize,
  }) {
    Future<List<int>?> consume() async {
      final bytes = <int>[];
      await for (final part in res) {
        bytes.addAll(part);
        if (bytes.length > maxBytes) {
          if (rejectOversize) return null;
          break;
        }
      }
      return bytes;
    }

    return consume().timeout(requestTimeout);
  }

  Future<LinkMetadata> fetchMetadata(String url) async {
    final client = HttpClient()..connectionTimeout = requestTimeout;
    try {
      final uri = Uri.parse(url);
      final req = await client.getUrl(uri).timeout(requestTimeout);
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Mobile Safari/537.36',
      );
      req.headers.set(HttpHeaders.acceptHeader, 'text/html,application/xhtml+xml');
      final res = await req.close().timeout(requestTimeout);
      if (res.statusCode >= 200 && res.statusCode < 400) {
        final chunks = await _readBoundedBytes(
          res,
          maxBytes: 262144,
          rejectOversize: false,
        );
        if (chunks != null) {
          final html = utf8.decode(chunks, allowMalformed: true);
          return _bridge.extractMetadata(html, url);
        }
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
    final client = HttpClient()..connectionTimeout = requestTimeout;
    try {
      final uri = Uri.parse(imageUrl);
      final req = await client.getUrl(uri).timeout(requestTimeout);
      req.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0');
      final res = await req.close().timeout(requestTimeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final bytes = await _readBoundedBytes(
          res,
          maxBytes: 2 * 1024 * 1024,
          rejectOversize: true,
        );
        if (bytes == null || bytes.isEmpty) return '';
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
