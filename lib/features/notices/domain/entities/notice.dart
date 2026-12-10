import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  general,
  classes,
  exams,
  events;

  static NoticeCategory fromKey(String key) {
    return NoticeCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => NoticeCategory.general,
    );
  }
}

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,

    /// Time of day as sent by the API, e.g. `09:45:00`.
    required String publishedAt,
    required bool isRead,
    String? attachmentUrl,
  }) = _Notice;
}
