import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../domain/entities/notice.dart';

String categoryLabel(NoticeCategory category) {
  final String key;
  switch (category) {
    case NoticeCategory.general:
      key = L10nKeys.categoryGeneral;
    case NoticeCategory.classes:
      key = L10nKeys.categoryClasses;
    case NoticeCategory.exams:
      key = L10nKeys.categoryExams;
    case NoticeCategory.events:
      key = L10nKeys.categoryEvents;
  }
  return key.tr();
}

IconData categoryIcon(NoticeCategory category) {
  return switch (category) {
    NoticeCategory.general => Icons.description_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.events => Icons.event_outlined,
  };
}

/// "16:00:01" -> "4:00 PM" (Bangla digits and AM/PM words in Bangla).
String formatPublishedTime(String raw, {required bool bangla}) {
  final parts = raw.split(':');
  final hour24 = int.tryParse(parts.first);
  final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (hour24 == null || minute == null) return raw;

  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final suffix = (hour24 >= 12 ? L10nKeys.pm : L10nKeys.am).tr();
  final text = '$hour12:${minute.toString().padLeft(2, '0')} $suffix';
  return bangla ? _toBanglaDigits(text) : text;
}

String _toBanglaDigits(String input) {
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return input.replaceAllMapped(
    RegExp('[0-9]'),
    (m) => bn[int.parse(m.group(0)!)],
  );
}
