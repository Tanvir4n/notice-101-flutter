import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';

/// Displays a single notice card with clear unread/read hierarchy,
/// in-place expansion for the full body, optional attachment chip,
/// and swipe-to-toggle read state.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    required this.onSwipeToggle,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onSwipeToggle;
  final ValueChanged<String> onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;
    final lang = context.locale.languageCode;
    final isUnread = !notice.isRead;

    final cardColor = isUnread ? tokens.unreadCardBg : tokens.surfaceCard;
    final borderColor = isUnread ? tokens.unreadBorder : tokens.readBorder;
    final titleColor = isUnread ? tokens.ink : tokens.mutedInk;
    final subtitleColor = tokens.mutedInk;

    return Dismissible(
      key: ValueKey('dismiss_${notice.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        onSwipeToggle();
        return false;
      },
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        isUnread: isUnread,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        isUnread: isUnread,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          border: Border.all(
            color: borderColor,
            width: isUnread ? 1.3 : 1.0,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(tokens.cardRadius),
            child: Padding(
              padding: EdgeInsets.all(tokens.spaceMd + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CategoryIcon(
                        category: notice.category,
                        isUnread: isUnread,
                      ),
                      SizedBox(width: tokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (isUnread) ...[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(top: 6, right: 6),
                                    decoration: BoxDecoration(
                                      color: tokens.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                                Expanded(
                                  child: Text(
                                    notice.localizedTitle(lang),
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      height: 1.3,
                                      fontWeight: isUnread
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: titleColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: tokens.spaceXs),
                            Text(
                              '${notice.publishedAt} · ${_categoryLabel(notice.category)}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: tokens.spaceSm),
                      if (isUnread)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.tint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'badge_new'.tr(),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.primary,
                            ),
                          ),
                        )
                      else
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: tokens.mutedInk,
                        ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topLeft,
                    child: isExpanded
                        ? Padding(
                            padding: EdgeInsets.only(
                              top: tokens.spaceMd,
                              left: 48 + tokens.spaceMd,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Divider(
                                  height: 1,
                                  color: tokens.readBorder,
                                ),
                                SizedBox(height: tokens.spaceSm + 2),
                                Text(
                                  notice.localizedBody(lang),
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: tokens.ink.withValues(
                                      alpha: isUnread ? 0.92 : 0.78,
                                    ),
                                  ),
                                ),
                                if (notice.hasAttachment) ...[
                                  SizedBox(height: tokens.spaceSm + 2),
                                  ActionChip(
                                    avatar: Icon(
                                      Icons.link_rounded,
                                      size: 16,
                                      color: tokens.primary,
                                    ),
                                    label: Text(
                                      notice.localizedAttachmentLabel(lang) ??
                                          'attachment_fallback'.tr(),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: tokens.primary,
                                      ),
                                    ),
                                    backgroundColor: tokens.tint,
                                    side: BorderSide(color: tokens.unreadBorder),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        tokens.chipRadius,
                                      ),
                                    ),
                                    onPressed: () =>
                                        onAttachmentTap(notice.attachmentUrl!),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _categoryLabel(NoticeCategory category) {
    return switch (category) {
      NoticeCategory.exams => 'category_exams'.tr(),
      NoticeCategory.classes => 'category_classes'.tr(),
      NoticeCategory.general => 'category_general'.tr(),
    };
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({
    required this.category,
    required this.isUnread,
  });

  final NoticeCategory category;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;
    final iconData = switch (category) {
      NoticeCategory.exams => Icons.campaign_rounded,
      NoticeCategory.classes => Icons.videocam_rounded,
      NoticeCategory.general => Icons.description_rounded,
    };

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isUnread ? tokens.tint : tokens.skeletonBase.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        size: 22,
        color: isUnread ? tokens.primary : tokens.mutedInk,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.isUnread,
  });

  final Alignment alignment;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;
    final label = isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr();
    final icon =
        isUnread ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined;

    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
      decoration: BoxDecoration(
        color: tokens.tint,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: tokens.primary, size: 20),
          SizedBox(width: tokens.spaceSm),
          Text(
            label,
            style: TextStyle(
              color: tokens.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
