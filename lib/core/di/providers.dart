import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/notices/data/datasources/mock_notice_adapter.dart';
import '../../features/notices/data/repositories/notice_repository_impl.dart';
import '../../features/notices/domain/repositories/notice_repository.dart';
import '../constants/api_url.dart';
import '../debug/debug_switch.dart';

/// Composition root. This is the only place that connects the data layer to
/// the domain interface, so screens and notifiers never import `data/`.
final debugSwitchProvider = Provider<DebugSwitch>((ref) => DebugSwitch());

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiUrls.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  dio.httpClientAdapter = MockNoticeAdapter(
    debugSwitch: ref.watch(debugSwitchProvider),
  );
  return dio;
});

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return NoticeRepositoryImpl(ref.watch(dioProvider));
});
