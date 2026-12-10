import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_minit/core/di/providers.dart';
import 'package:ten_minit/features/notices/data/models/notice_model.dart';
import 'package:ten_minit/features/notices/domain/entities/notice.dart';
import 'package:ten_minit/features/notices/domain/failures/notice_failure.dart';
import 'package:ten_minit/features/notices/domain/repositories/notice_repository.dart';
import 'package:ten_minit/features/notices/presentation/providers/notice_providers.dart';

class _FakeRepository implements NoticeRepository {
  _FakeRepository({this.failSaves = false});

  bool failSaves;
  int saveCalls = 0;

  static const _items = [
    Notice(
      id: 'a',
      category: NoticeCategory.classes,
      titleEn: 'A',
      titleBn: 'এ',
      bodyEn: 'a body',
      bodyBn: 'এ বডি',
      publishedAt: '09:45:00',
      isRead: false,
    ),
    Notice(
      id: 'b',
      category: NoticeCategory.exams,
      titleEn: 'B',
      titleBn: 'বি',
      bodyEn: 'b body',
      bodyBn: 'বি বডি',
      publishedAt: '16:00:01',
      isRead: false,
    ),
  ];

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async => _items;

  Future<void> _save() async {
    saveCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (failSaves) throw const NoticeFailure(NoticeFailureKind.server);
  }

  @override
  Future<void> markAsRead(String id) => _save();

  @override
  Future<void> markAsUnread(String id) => _save();

  @override
  Future<int> markAllAsRead() async {
    await _save();
    return _items.length;
  }
}

ProviderContainer _container(_FakeRepository repo) {
  final container = ProviderContainer(
    overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('NoticeModel parses JSON and maps to the entity', () {
    final model = NoticeModel.fromJson({
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাসের সময় পরিবর্তন',
      'body_en': 'Body',
      'body_bn': 'বডি',
      'published_at': '09:45:00',
      'is_read': false,
    });
    final notice = model.toEntity();

    expect(notice.id, 'n_001');
    expect(notice.category, NoticeCategory.classes);
    expect(notice.isRead, isFalse);
    expect(notice.attachmentUrl, isNull);
  });

  test('setRead marks the notice read optimistically', () async {
    final repo = _FakeRepository();
    final container = _container(repo);
    await container.read(noticesProvider.future);

    final ok = await container
        .read(noticesProvider.notifier)
        .setRead('a', isRead: true);

    expect(ok, isTrue);
    final list = container.read(noticesProvider).value!;
    expect(list.firstWhere((n) => n.id == 'a').isRead, isTrue);
    expect(list.firstWhere((n) => n.id == 'b').isRead, isFalse);
  });

  test('a failed save rolls the notice back to unread', () async {
    final repo = _FakeRepository(failSaves: true);
    final container = _container(repo);
    await container.read(noticesProvider.future);

    final ok = await container
        .read(noticesProvider.notifier)
        .setRead('a', isRead: true);

    expect(ok, isFalse);
    expect(
      container
          .read(noticesProvider)
          .value!
          .firstWhere((n) => n.id == 'a')
          .isRead,
      isFalse,
    );
  });

  test('double tap sends only one save', () async {
    final repo = _FakeRepository();
    final container = _container(repo);
    await container.read(noticesProvider.future);
    final notifier = container.read(noticesProvider.notifier);

    await Future.wait([
      notifier.setRead('a', isRead: true),
      notifier.setRead('a', isRead: true),
    ]);

    expect(repo.saveCalls, 1);
  });

  test('mark all read rolls back when the save fails', () async {
    final repo = _FakeRepository(failSaves: true);
    final container = _container(repo);
    await container.read(noticesProvider.future);

    final ok = await container.read(noticesProvider.notifier).markAllAsRead();

    expect(ok, isFalse);
    expect(
      container.read(noticesProvider).value!.every((n) => !n.isRead),
      isTrue,
    );
  });
}
