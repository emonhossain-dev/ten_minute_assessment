import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switch.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_mode_notifier.dart';
import '../../domain/entities/notice.dart';
import '../providers/notice_providers.dart';
import '../utils/notice_format.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_states.dart';

enum _Tab { all, unread }

enum _DebugAction { failLoad, failSave }

class NoticeBoardScreen extends ConsumerStatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  ConsumerState<NoticeBoardScreen> createState() => _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends ConsumerState<NoticeBoardScreen> {
  _Tab _tab = _Tab.all;
  NoticeCategory? _category;
  String _query = '';
  final Set<String> _expandedIds = {};

  Notices get _notifier => ref.read(noticesProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(noticesProvider);
    final unreadCount = async.value?.where((n) => !n.isRead).length ?? 0;
    final isEnglish = context.locale.languageCode == 'en';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // No AppBar here, so tell the OS which status/navigation bar icons to use
    // (dark icons on the day theme, light icons on the night theme).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Theme.of(context).scaffoldBackgroundColor,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(isEnglish, isDark),
              _buildFilters(unreadCount),
              Expanded(child: _buildBody(async, isEnglish)),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- header

  Widget _buildHeader(bool isEnglish, bool isDark) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.s,
        AppSpacing.s,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              L10nKeys.appTitle.tr(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: _markAllRead,
            child: Text(
              L10nKeys.markAllRead.tr(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: L10nKeys.languageTooltip.tr(),
            icon: Text(
              L10nKeys.switchLanguage.tr(),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            onPressed: () => context.setLocale(
              isEnglish ? const Locale('bn') : const Locale('en'),
            ),
          ),
          IconButton(
            tooltip: (isDark ? L10nKeys.switchToDay : L10nKeys.switchToNight)
                .tr(),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                key: ValueKey(isDark),
              ),
            ),
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
          ),
          PopupMenuButton<_DebugAction>(
            tooltip: L10nKeys.debugMenu.tr(),
            icon: const Icon(Icons.bug_report_outlined),
            onSelected: _onDebugAction,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _DebugAction.failLoad,
                child: Text(L10nKeys.debugFailLoad.tr()),
              ),
              PopupMenuItem(
                value: _DebugAction.failSave,
                child: Text(L10nKeys.debugFailSave.tr()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onDebugAction(_DebugAction action) {
    final DebugSwitch debug = ref.read(debugSwitchProvider);
    final String messageKey;
    switch (action) {
      case _DebugAction.failLoad:
        debug.failNextLoad = true;
        messageKey = L10nKeys.debugLoadArmed;
      case _DebugAction.failSave:
        debug.failNextSave = true;
        messageKey = L10nKeys.debugSaveArmed;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(messageKey.tr())));
  }

  // --------------------------------------------------------------- filters

  Widget _buildFilters(int unreadCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.s,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: L10nKeys.searchHint.tr(),
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.m),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: Text(L10nKeys.filterAll.tr()),
                selected: _tab == _Tab.all,
                showCheckmark: false,
                onSelected: (_) => setState(() => _tab = _Tab.all),
              ),
              ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(L10nKeys.filterUnread.tr()),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: AppSpacing.xs),
                      _CountBadge(
                        count: unreadCount,
                        onPrimary: _tab == _Tab.unread,
                      ),
                    ],
                  ],
                ),
                selected: _tab == _Tab.unread,
                showCheckmark: false,
                onSelected: (_) => setState(() => _tab = _Tab.unread),
              ),
              for (final category in NoticeCategory.values)
                FilterChip(
                  label: Text(categoryLabel(category)),
                  selected: _category == category,
                  showCheckmark: false,
                  onSelected: (selected) =>
                      setState(() => _category = selected ? category : null),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ body

  Widget _buildBody(AsyncValue<List<Notice>> async, bool isEnglish) {
    return async.when(
      loading: () => const NoticeSkeletonList(),
      error: (error, stackTrace) => _refreshable(
        NoticeMessageView(
          icon: Icons.warning_amber_rounded,
          tone: Theme.of(context).colorScheme.error,
          title: L10nKeys.errorTitle.tr(),
          subtitle: L10nKeys.errorSubtitle.tr(),
          actionLabel: L10nKeys.retry.tr(),
          onAction: _notifier.refresh,
        ),
      ),
      data: (all) {
        if (all.isEmpty) {
          return _refreshable(
            NoticeMessageView(
              icon: Icons.campaign_outlined,
              title: L10nKeys.emptyTitle.tr(),
              subtitle: L10nKeys.emptySubtitle.tr(),
            ),
          );
        }

        final visible = _visible(all);
        if (visible.isEmpty) {
          final caughtUp =
              _tab == _Tab.unread && _category == null && _query.trim().isEmpty;
          return _refreshable(
            NoticeMessageView(
              icon: caughtUp ? Icons.done_all : Icons.search_off,
              title:
                  (caughtUp ? L10nKeys.caughtUpTitle : L10nKeys.noResultsTitle)
                      .tr(),
              subtitle:
                  (caughtUp
                          ? L10nKeys.caughtUpSubtitle
                          : L10nKeys.noResultsSubtitle)
                      .tr(),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _notifier.refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.xs,
              AppSpacing.l,
              AppSpacing.xl,
            ),
            itemCount: visible.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.s),
            itemBuilder: (context, index) =>
                _buildSwipeable(visible[index], isEnglish),
          ),
        );
      },
    );
  }

  /// Empty / error views must still support pull to refresh.
  Widget _refreshable(Widget child) {
    return RefreshIndicator(
      onRefresh: _notifier.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  List<Notice> _visible(List<Notice> all) {
    final query = _query.trim().toLowerCase();
    return [
      for (final n in all)
        if (_matches(n, query)) n,
    ];
  }

  bool _matches(Notice n, String query) {
    // A notice you just opened stays visible in the Unread tab until you
    // leave it, otherwise it would vanish under your finger.
    if (_tab == _Tab.unread && n.isRead && !_expandedIds.contains(n.id)) {
      return false;
    }
    if (_category != null && n.category != _category) return false;
    if (query.isEmpty) return true;
    return n.titleEn.toLowerCase().contains(query) ||
        n.bodyEn.toLowerCase().contains(query) ||
        n.titleBn.contains(query) ||
        n.bodyBn.contains(query);
  }

  // ----------------------------------------------------------------- cards

  Widget _buildSwipeable(Notice notice, bool isEnglish) {
    return Dismissible(
      key: ValueKey(notice.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        await _toggleFromSwipe(notice);
        return false; // the card never leaves the list
      },
      background: _swipeBackground(Alignment.centerLeft, Icons.mark_email_read),
      secondaryBackground: _swipeBackground(
        Alignment.centerRight,
        Icons.mark_email_unread,
      ),
      child: NoticeCard(
        notice: notice,
        isEnglish: isEnglish,
        expanded: _expandedIds.contains(notice.id),
        onTap: () => _onCardTap(notice),
        onAttachmentTap: () => _onAttachmentTap(notice),
      ),
    );
  }

  Widget _swipeBackground(Alignment alignment, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: scheme.onPrimary),
          const SizedBox(width: AppSpacing.s),
          Text(
            L10nKeys.swipeToggle.tr(),
            style: TextStyle(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- actions

  Future<void> _onCardTap(Notice notice) async {
    final opening = !_expandedIds.contains(notice.id);
    setState(() {
      if (opening) {
        _expandedIds.add(notice.id);
      } else {
        _expandedIds.remove(notice.id);
      }
    });
    if (opening && !notice.isRead) {
      await _setRead(notice, isRead: true);
    }
  }

  Future<void> _setRead(Notice notice, {required bool isRead}) async {
    final ok = await _notifier.setRead(notice.id, isRead: isRead);
    if (!ok && mounted) {
      _showSaveFailed(
        isRead ? L10nKeys.saveFailedRead : L10nKeys.saveFailedUnread,
        () => _setRead(notice, isRead: isRead),
      );
    }
  }

  Future<void> _toggleFromSwipe(Notice notice) async {
    final target = !notice.isRead;
    final ok = await _notifier.setRead(notice.id, isRead: target);
    if (!mounted) return;
    if (!ok) {
      _showSaveFailed(
        target ? L10nKeys.saveFailedRead : L10nKeys.saveFailedUnread,
        () => _setRead(notice, isRead: target),
      );
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            (target ? L10nKeys.markedRead : L10nKeys.markedUnread).tr(),
          ),
          action: SnackBarAction(
            label: L10nKeys.undo.tr(),
            onPressed: () => _notifier.setRead(notice.id, isRead: !target),
          ),
        ),
      );
  }

  Future<void> _markAllRead() async {
    final ok = await _notifier.markAllAsRead();
    if (!ok && mounted) {
      _showSaveFailed(L10nKeys.saveFailedAll, _markAllRead);
    }
  }

  void _onAttachmentTap(Notice notice) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            L10nKeys.openingAttachment.tr(args: [notice.attachmentUrl!]),
          ),
        ),
      );
  }

  /// Kind rollback message with a Retry action. Never shows a raw error.
  void _showSaveFailed(String messageKey, VoidCallback onRetry) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(messageKey.tr()),
          action: SnackBarAction(
            label: L10nKeys.retry.tr().toUpperCase(),
            onPressed: onRetry,
          ),
        ),
      );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.onPrimary});

  final int count;
  final bool onPrimary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: onPrimary ? scheme.onPrimary : scheme.error,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: onPrimary ? scheme.primary : scheme.onError,
        ),
      ),
    );
  }
}
