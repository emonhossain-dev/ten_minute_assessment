import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/providers.dart';
import '../../domain/entities/notice.dart';

part 'notice_providers.g.dart';

@Riverpod(keepAlive: true)
class Notices extends _$Notices {
  final Set<String> _pendingIds = {};
  bool _markingAll = false;

  @override
  Future<List<Notice>> build() {
    return ref.read(noticeRepositoryProvider).getNotices();
  }

  /// Pull to refresh / Retry. Keeps the current list on screen while loading.
  Future<void> refresh() async {
    if (!state.hasValue) state = const AsyncLoading();
    final repository = ref.read(noticeRepositoryProvider);
    state = await AsyncValue.guard(() => repository.getNotices());
  }

  /// Optimistic read/unread. Returns false when the save failed and the item
  /// was rolled back. A second call for the same id while one is in flight is
  /// ignored (double-tap protection) and counts as success.
  Future<bool> setRead(String id, {required bool isRead}) async {
    if (_pendingIds.contains(id)) return true;

    final current = state.value;
    if (current == null) return true;
    final index = current.indexWhere((n) => n.id == id);
    if (index == -1 || current[index].isRead == isRead) return true;

    _pendingIds.add(id);
    _replace(id, isRead);
    try {
      final repository = ref.read(noticeRepositoryProvider);
      if (isRead) {
        await repository.markAsRead(id);
      } else {
        await repository.markAsUnread(id);
      }
      return true;
    } catch (_) {
      _replace(id, !isRead); // roll back only this item
      return false;
    } finally {
      _pendingIds.remove(id);
    }
  }

  /// Optimistic "Mark all read" with rollback of exactly the items it changed.
  Future<bool> markAllAsRead() async {
    if (_markingAll) return true;

    final current = state.value;
    if (current == null) return true;
    final changedIds = {
      for (final n in current)
        if (!n.isRead) n.id,
    };
    if (changedIds.isEmpty) return true;

    _markingAll = true;
    state = AsyncData([for (final n in current) n.copyWith(isRead: true)]);
    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead();
      return true;
    } catch (_) {
      final latest = state.value ?? current;
      state = AsyncData([
        for (final n in latest)
          changedIds.contains(n.id) ? n.copyWith(isRead: false) : n,
      ]);
      return false;
    } finally {
      _markingAll = false;
    }
  }

  void _replace(String id, bool isRead) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      for (final n in list) n.id == id ? n.copyWith(isRead: isRead) : n,
    ]);
  }
}
