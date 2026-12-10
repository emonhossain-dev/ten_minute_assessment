import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/debug/debug_switch.dart';
import '../models/notice_model.dart';

/// Knobs for the fake server.
abstract final class MockApiConfig {
  /// GET /notices answers after 5 seconds so the skeleton is clearly visible.
  static const Duration loadDelay = Duration(seconds: 5);

  /// Saves answer quickly; the UI is optimistic so they never block it.
  static const Duration saveDelay = Duration(milliseconds: 500);

  /// Set to false to make GET /notices return an empty list (empty state).
  static bool returnNotices = true;

  static const String assetPath = 'assets/mock/notices.json';
  static const String storageKey = 'notice_read_flags_v1';
}

/// Dio adapter that plays the role of the backend.
///
/// GET  /notices[?filter=unread]
/// POST /notices/{id}/read
/// POST /notices/{id}/unread   (used by swipe-to-unread)
/// POST /notices/read-all
///
/// Read flags live in memory and are mirrored to local storage so they
/// survive an app restart.
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({required this.debugSwitch});

  final DebugSwitch debugSwitch;
  List<NoticeModel>? _notices;

  static final RegExp _singlePath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final method = options.method.toUpperCase();
    final path = options.uri.path;
    final isLoad = method == 'GET';

    await Future<void>.delayed(
      isLoad ? MockApiConfig.loadDelay : MockApiConfig.saveDelay,
    );

    if (isLoad && debugSwitch.takeLoadFailure()) {
      return _json({'error': 'simulated_load_failure'}, 500);
    }
    if (!isLoad && debugSwitch.takeSaveFailure()) {
      return _json({'error': 'simulated_save_failure'}, 500);
    }

    final notices = await _ensureLoaded();

    if (isLoad && path == '/notices') {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      final visible = !MockApiConfig.returnNotices
          ? <NoticeModel>[]
          : [
              for (final n in notices)
                if (!unreadOnly || !n.isRead) n,
            ];
      return _json({
        'server_time': DateTime.now().toIso8601String(),
        'notices': [for (final n in visible) n.toJson()],
      }, 200);
    }

    if (method == 'POST' && path == '/notices/read-all') {
      final updated = notices.where((n) => !n.isRead).length;
      _notices = [for (final n in notices) n.copyWith(isRead: true)];
      await _persist();
      return _json({'updated': updated}, 200);
    }

    final match = _singlePath.firstMatch(path);
    if (method == 'POST' && match != null) {
      final id = match.group(1)!;
      final isRead = match.group(2) == 'read';
      if (!notices.any((n) => n.id == id)) {
        return _json({'error': 'not_found'}, 404);
      }
      _notices = [
        for (final n in notices) n.id == id ? n.copyWith(isRead: isRead) : n,
      ];
      await _persist();
      return _json({'id': id, 'is_read': isRead}, 200);
    }

    return _json({'error': 'not_found'}, 404);
  }

  Future<List<NoticeModel>> _ensureLoaded() async {
    final cached = _notices;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(MockApiConfig.assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final seed = [
      for (final item in decoded['notices'] as List<dynamic>)
        NoticeModel.fromJson(item as Map<String, dynamic>),
    ];

    final saved = await _loadSavedFlags();
    final merged = [
      for (final n in seed)
        saved.containsKey(n.id) ? n.copyWith(isRead: saved[n.id]!) : n,
    ];
    _notices = merged;
    return merged;
  }

  Future<Map<String, bool>> _loadSavedFlags() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(MockApiConfig.storageKey);
      if (raw == null) return {};
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value == true));
    } catch (_) {
      return {};
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final flags = {
        for (final n in _notices ?? <NoticeModel>[]) n.id: n.isRead,
      };
      await prefs.setString(MockApiConfig.storageKey, jsonEncode(flags));
    } catch (_) {
      // Local storage is best-effort; the in-memory state is still correct.
    }
  }

  ResponseBody _json(Map<String, dynamic> body, int status) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
