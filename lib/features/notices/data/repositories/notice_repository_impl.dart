import 'package:dio/dio.dart';

import '../../../../core/constants/api_url.dart';
import '../../domain/entities/notice.dart';
import '../../domain/failures/notice_failure.dart';
import '../../domain/repositories/notice_repository.dart';
import '../models/notice_model.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiUrls.notices,
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      final items = response.data!['notices'] as List<dynamic>;
      return [
        for (final item in items)
          NoticeModel.fromJson(item as Map<String, dynamic>).toEntity(),
      ];
    });
  }

  @override
  Future<void> markAsRead(String id) {
    return _guard(() => _dio.post<void>(ApiUrls.noticeRead(id)));
  }

  @override
  Future<void> markAsUnread(String id) {
    return _guard(() => _dio.post<void>(ApiUrls.noticeUnread(id)));
  }

  @override
  Future<int> markAllAsRead() {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiUrls.readAllNotices,
      );
      return response.data!['updated'] as int;
    });
  }

  /// Turns every transport / parsing problem into a [NoticeFailure] so no raw
  /// error ever reaches the UI.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw NoticeFailure(
        e.type == DioExceptionType.connectionError
            ? NoticeFailureKind.offline
            : NoticeFailureKind.server,
      );
    } on FormatException {
      throw const NoticeFailure(NoticeFailureKind.unknown);
    } on TypeError {
      throw const NoticeFailure(NoticeFailureKind.unknown);
    }
  }
}
