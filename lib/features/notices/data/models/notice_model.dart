import '../../domain/entities/notice.dart';

/// Wire format of one notice (snake_case JSON from the mock API).
class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.attachmentUrl,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: json['id'] as String,
      category: json['category'] as String,
      titleEn: json['title_en'] as String,
      titleBn: json['title_bn'] as String,
      bodyEn: json['body_en'] as String,
      bodyBn: json['body_bn'] as String,
      publishedAt: json['published_at'] as String,
      isRead: json['is_read'] as bool,
      attachmentUrl: json['attachment_url'] as String?,
    );
  }

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;
  final String? attachmentUrl;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'title_en': titleEn,
      'title_bn': titleBn,
      'body_en': bodyEn,
      'body_bn': bodyBn,
      'published_at': publishedAt,
      'is_read': isRead,
      'attachment_url': attachmentUrl,
    };
  }

  NoticeModel copyWith({bool? isRead}) {
    return NoticeModel(
      id: id,
      category: category,
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead ?? this.isRead,
      attachmentUrl: attachmentUrl,
    );
  }

  Notice toEntity() {
    return Notice(
      id: id,
      category: NoticeCategory.fromKey(category),
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead,
      attachmentUrl: attachmentUrl,
    );
  }
}
