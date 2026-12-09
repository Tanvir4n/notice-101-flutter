import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Signature for loading raw JSON text from an asset bundle or test fixture.
typedef AssetJsonLoader = Future<String> Function(String path);

/// A Dio [HttpClientAdapter] that serves `/notices` endpoints from local JSON
/// while keeping read flags in memory and supporting deterministic one-shot
/// failure/empty switches.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    AssetJsonLoader? assetLoader,
    this.loadDelay = const Duration(seconds: 5),
    this.mutationDelay = const Duration(milliseconds: 350),
    Map<String, bool> initialReadOverrides = const {},
  })  : _assetLoader = assetLoader ?? rootBundle.loadString,
        _initialReadOverrides = Map<String, bool>.from(initialReadOverrides);

  static const String _assetPath = 'assets/data/notices.json';

  final AssetJsonLoader _assetLoader;
  final Duration loadDelay;
  final Duration mutationDelay;
  Map<String, bool> _initialReadOverrides;

  List<Map<String, dynamic>>? _inMemoryNotices;

  /// One-shot debug switches (no random errors).
  bool failNextLoadOnce = false;
  bool failNextSaveOnce = false;
  bool simulateEmptyOnce = false;

  Future<void> _ensureSeeded() async {
    if (_inMemoryNotices != null) return;

    final raw = await _assetLoader(_assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((item) {
      final copy = Map<String, dynamic>.from(item);
      final id = copy['id'] as String;
      if (_initialReadOverrides.containsKey(id)) {
        copy['is_read'] = _initialReadOverrides[id];
      }
      return copy;
    }).toList();

    _inMemoryNotices = list;
  }

  /// Resets the in-memory notices back to the asset JSON defaults.
  Future<void> reset({Map<String, bool> readOverrides = const {}}) async {
    _initialReadOverrides = Map<String, bool>.from(readOverrides);
    _inMemoryNotices = null;
    await _ensureSeeded();
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(loadDelay);

      if (failNextLoadOnce) {
        failNextLoadOnce = false;
        return _jsonResponse(
          503,
          {'error': 'simulated_network_error'},
        );
      }

      if (simulateEmptyOnce) {
        simulateEmptyOnce = false;
        return _jsonResponse(200, {
          'server_time': DateTime.now().toUtc().toIso8601String(),
          'notices': <Map<String, dynamic>>[],
        });
      }

      await _ensureSeeded();
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final notices = _inMemoryNotices!
          .where((n) => !unreadOnly || n['is_read'] == false)
          .map((n) => Map<String, dynamic>.from(n))
          .toList();

      return _jsonResponse(200, {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': notices,
      });
    }

    if (method == 'POST' && path == '/notices/read-all') {
      await Future<void>.delayed(mutationDelay);

      if (failNextSaveOnce) {
        failNextSaveOnce = false;
        return _jsonResponse(500, {'error': 'simulated_save_error'});
      }

      await _ensureSeeded();
      var updated = 0;
      final ids = <String>[];
      for (final notice in _inMemoryNotices!) {
        ids.add(notice['id'] as String);
        if (notice['is_read'] == false) {
          notice['is_read'] = true;
          updated++;
        }
      }

      return _jsonResponse(200, {'updated': updated, 'ids': ids});
    }

    final singleReadMatch =
        RegExp(r'^/notices/([^/]+)/(read|unread)$').firstMatch(path);
    if (method == 'POST' && singleReadMatch != null) {
      await Future<void>.delayed(mutationDelay);

      if (failNextSaveOnce) {
        failNextSaveOnce = false;
        return _jsonResponse(500, {'error': 'simulated_save_error'});
      }

      await _ensureSeeded();
      final id = singleReadMatch.group(1)!;
      final markRead = singleReadMatch.group(2) == 'read';

      final index = _inMemoryNotices!.indexWhere((n) => n['id'] == id);
      if (index == -1) {
        return _jsonResponse(404, {'error': 'notice_not_found'});
      }

      _inMemoryNotices![index]['is_read'] = markRead;
      return _jsonResponse(200, {'id': id, 'is_read': markRead});
    }

    return _jsonResponse(404, {'error': 'route_not_found'});
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
