import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';
import 'notices_controller.dart';
import 'widgets/debug_controls_sheet.dart';
import 'widgets/notice_card.dart';
import 'widgets/notices_skeleton.dart';
import 'widgets/notices_state_views.dart';

/// Single-screen Notice 101 board.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final tokens = context.noticeTokens;

    ref.listen<NoticeSaveFailure?>(
      noticesControllerProvider.select((s) => s.lastFailure),
      (_, failure) {
        if (failure == null) return;
        final message = switch (failure.kind) {
          NoticeFailureKind.singleRead => 'save_failed_single'.tr(),
          NoticeFailureKind.singleUnread => 'save_failed_unread'.tr(),
          NoticeFailureKind.markAllRead => 'save_failed_all'.tr(),
        };

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              action: SnackBarAction(
                label: 'retry_caps'.tr(),
                textColor: tokens.primary,
                onPressed: () => controller.retryFailure(failure),
              ),
            ),
          );
        controller.clearFailure();
      },
    );

    ref.listen<NoticeUndoAction?>(
      noticesControllerProvider.select((s) => s.lastUndoAction),
      (_, action) {
        if (action == null) return;
        final message = action.markedAsRead
            ? 'marked_read_undo'.tr()
            : 'marked_unread_undo'.tr();

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              action: SnackBarAction(
                label: 'undo_caps'.tr(),
                textColor: tokens.primary,
                onPressed: () => controller.undoSwipe(action),
              ),
            ),
          );
        controller.clearUndo();
      },
    );

    final canMarkAllRead =
        !state.isLoading && !state.hasError && state.unreadCount > 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderBar(
              canMarkAllRead: canMarkAllRead,
              onMarkAllRead: controller.markAllAsRead,
              onOpenDebug: () {
                showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => const DebugControlsSheet(),
                );
              },
            ),
            if (!state.isLoading && !state.hasError)
              _FilterChipsBar(
                readFilter: state.readFilter,
                selectedCategory: state.selectedCategory,
                unreadCount: state.unreadCount,
                onSelectReadFilter: controller.setReadFilter,
                onToggleCategory: controller.toggleCategoryFilter,
              ),
            Expanded(
              child: _buildBody(context, state, controller, tokens),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NoticesUiState state,
    NoticesController controller,
    NoticeThemeTokens tokens,
  ) {
    if (state.isLoading) {
      return const NoticesSkeletonList();
    }

    if (state.hasError) {
      return NoticesErrorView(onRetry: controller.loadNotices);
    }

    final visible = state.filteredNotices;
    if (visible.isEmpty) {
      return RefreshIndicator(
        color: tokens.primary,
        onRefresh: controller.refresh,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: constraints.maxHeight,
                child: NoticesEmptyView(
                  isUnreadFilter: state.readFilter == NoticeReadFilter.unread &&
                      state.notices.isNotEmpty,
                ),
              ),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      color: tokens.primary,
      onRefresh: controller.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceSm,
          tokens.spaceLg,
          tokens.spaceXl,
        ),
        itemCount: visible.length,
        separatorBuilder: (_, __) => SizedBox(height: tokens.spaceMd),
        itemBuilder: (context, index) {
          final notice = visible[index];
          return NoticeCard(
            notice: notice,
            isExpanded: state.expandedIds.contains(notice.id),
            onTap: () => controller.toggleExpand(notice.id),
            onSwipeToggle: () => controller.swipeToggleRead(notice.id),
            onAttachmentTap: (url) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      'attachment_opened'.tr(namedArgs: {'url': url}),
                    ),
                  ),
                );
            },
          );
        },
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.canMarkAllRead,
    required this.onMarkAllRead,
    required this.onOpenDebug,
  });

  final bool canMarkAllRead;
  final VoidCallback onMarkAllRead;
  final VoidCallback onOpenDebug;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;
    final isBangla = context.locale.languageCode == 'bn';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceSm,
        tokens.spaceSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'app_title'.tr(),
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: tokens.ink,
              ),
            ),
          ),
          TextButton(
            onPressed: canMarkAllRead ? onMarkAllRead : null,
            style: TextButton.styleFrom(
              foregroundColor: tokens.primary,
              disabledForegroundColor: tokens.mutedInk.withValues(alpha: 0.45),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            child: Text(
              'mark_all_read'.tr(),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              context.setLocale(
                isBangla ? const Locale('en') : const Locale('bn'),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: tokens.ink,
              minimumSize: const Size(40, 36),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              'language_toggle'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          IconButton(
            onPressed: onOpenDebug,
            icon: Icon(
              Icons.tune_rounded,
              size: 20,
              color: tokens.mutedInk,
            ),
            tooltip: 'debug_menu_title'.tr(),
          ),
        ],
      ),
    );
  }
}

class _FilterChipsBar extends StatelessWidget {
  const _FilterChipsBar({
    required this.readFilter,
    required this.selectedCategory,
    required this.unreadCount,
    required this.onSelectReadFilter,
    required this.onToggleCategory,
  });

  final NoticeReadFilter readFilter;
  final NoticeCategory? selectedCategory;
  final int unreadCount;
  final ValueChanged<NoticeReadFilter> onSelectReadFilter;
  final ValueChanged<NoticeCategory> onToggleCategory;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceXs,
        tokens.spaceLg,
        tokens.spaceMd,
      ),
      child: Row(
        children: [
          _FilterPill(
            label: 'filter_all'.tr(),
            selected: readFilter == NoticeReadFilter.all,
            onTap: () => onSelectReadFilter(NoticeReadFilter.all),
          ),
          SizedBox(width: tokens.spaceSm),
          _FilterPill(
            label: 'filter_unread'.tr(),
            badgeCount: unreadCount,
            selected: readFilter == NoticeReadFilter.unread,
            onTap: () => onSelectReadFilter(NoticeReadFilter.unread),
          ),
          SizedBox(width: tokens.spaceSm),
          _FilterPill(
            label: 'category_exams'.tr(),
            selected: selectedCategory == NoticeCategory.exams,
            onTap: () => onToggleCategory(NoticeCategory.exams),
          ),
          SizedBox(width: tokens.spaceSm),
          _FilterPill(
            label: 'category_classes'.tr(),
            selected: selectedCategory == NoticeCategory.classes,
            onTap: () => onToggleCategory(NoticeCategory.classes),
          ),
          SizedBox(width: tokens.spaceSm),
          _FilterPill(
            label: 'category_general'.tr(),
            selected: selectedCategory == NoticeCategory.general,
            onTap: () => onToggleCategory(NoticeCategory.general),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.chipRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? tokens.primary : tokens.surfaceCard,
          borderRadius: BorderRadius.circular(tokens.chipRadius),
          border: Border.all(
            color: selected ? tokens.primary : tokens.readBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : tokens.ink,
              ),
            ),
            if (badgeCount != null && badgeCount! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : tokens.tint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : tokens.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
