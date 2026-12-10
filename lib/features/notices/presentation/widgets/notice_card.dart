import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/notice.dart';
import '../utils/notice_format.dart';

/// One notice. It expands in place to show the full text.
///
/// Unread is signalled WITHOUT colour alone: a "New" text badge, a bold title
/// and a thicker outline. Read cards fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isEnglish,
    required this.expanded,
    required this.onTap,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final bool isEnglish;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = theme.extension<AppTokens>()!;
    final unread = !notice.isRead;

    final title = isEnglish ? notice.titleEn : notice.titleBn;
    final body = isEnglish ? notice.bodyEn : notice.bodyBn;
    final meta =
        '${formatPublishedTime(notice.publishedAt, bangla: !isEnglish)}'
        ' · ${categoryLabel(notice.category)}';

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: unread ? 1 : 0.62,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: unread ? tokens.unreadSurface : tokens.readSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(
            color: unread ? scheme.primary : scheme.outlineVariant,
            width: unread ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: AppSpacing.tile,
                      height: AppSpacing.tile,
                      decoration: BoxDecoration(
                        color: tokens.iconTile,
                        borderRadius: BorderRadius.circular(AppSpacing.m),
                      ),
                      child: Icon(
                        categoryIcon(notice.category),
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w800
                                  : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            meta,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: tokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (unread) ...[
                      const SizedBox(width: AppSpacing.s),
                      _NewBadge(label: L10nKeys.newBadge.tr()),
                    ],
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.m),
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(
                              body,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                if (notice.attachmentUrl != null) ...[
                  const SizedBox(height: AppSpacing.s),
                  ActionChip(
                    avatar: Icon(
                      Icons.attach_file,
                      size: 18,
                      color: scheme.primary,
                    ),
                    label: Text(L10nKeys.attachment.tr()),
                    onPressed: onAttachmentTap,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.fiber_manual_record, size: 8, color: primary),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
