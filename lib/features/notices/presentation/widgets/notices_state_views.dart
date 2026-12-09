import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Empty state view for both "No notices yet" and "You're all caught up".
class NoticesEmptyView extends StatelessWidget {
  const NoticesEmptyView({
    super.key,
    required this.isUnreadFilter,
  });

  final bool isUnreadFilter;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: tokens.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUnreadFilter
                    ? Icons.check_circle_outline_rounded
                    : Icons.campaign_outlined,
                size: 38,
                color: tokens.primary,
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            Text(
              isUnreadFilter ? 'empty_unread_title'.tr() : 'empty_title'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: tokens.ink,
              ),
            ),
            SizedBox(height: tokens.spaceSm),
            Text(
              isUnreadFilter
                  ? 'empty_unread_subtitle'.tr()
                  : 'empty_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: tokens.mutedInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error state view with a single friendly message and Retry button.
class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: tokens.errorSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                size: 38,
                color: tokens.error,
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            Text(
              'error_title'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: tokens.ink,
              ),
            ),
            SizedBox(height: tokens.spaceSm),
            Text(
              'error_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: tokens.mutedInk,
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: tokens.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'retry'.tr(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
