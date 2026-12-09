import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/app_providers.dart';
import '../domain/notice.dart';
import '../domain/notices_repository.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

/// Describes a failed save mutation so the UI can show a kind rollback snackbar
/// with a Retry action (no raw error details).
enum NoticeFailureKind { singleRead, singleUnread, markAllRead }

@freezed
class NoticeSaveFailure with _$NoticeSaveFailure {
  const factory NoticeSaveFailure({
    required NoticeFailureKind kind,
    required int nonce,
    String? noticeId,
  }) = _NoticeSaveFailure;
}

/// Describes a completed swipe read/unread toggle so the UI can offer Undo.
@freezed
class NoticeUndoAction with _$NoticeUndoAction {
  const factory NoticeUndoAction({
    required String noticeId,
    required bool markedAsRead,
    required int nonce,
  }) = _NoticeUndoAction;
}

/// Immutable UI state for the single-screen Notice 101 board.
@freezed
class NoticesUiState with _$NoticesUiState {
  const NoticesUiState._();

  const factory NoticesUiState({
    @Default(<Notice>[]) List<Notice> notices,
    @Default(true) bool isLoading,
    @Default(false) bool isRefreshing,
    @Default(false) bool hasError,
    @Default(NoticeReadFilter.all) NoticeReadFilter readFilter,
    NoticeCategory? selectedCategory,
    @Default(<String>{}) Set<String> expandedIds,
    @Default(<String>{}) Set<String> inFlightIds,
    @Default(false) bool isMarkingAllRead,
    NoticeSaveFailure? lastFailure,
    NoticeUndoAction? lastUndoAction,
  }) = _NoticesUiState;

  /// Total unread notices across all categories.
  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// Notices visible under the active read and category filters.
  List<Notice> get filteredNotices {
    return notices.where((notice) {
      if (readFilter == NoticeReadFilter.unread && notice.isRead) {
        return false;
      }
      if (selectedCategory != null && notice.category != selectedCategory) {
        return false;
      }
      return true;
    }).toList();
  }
}

/// Manages fetching, filtering, in-place expansion, optimistic mark-as-read,
/// rollback on failure, and swipe-to-toggle with undo.
@riverpod
class NoticesController extends _$NoticesController {
  int _eventNonce = 0;

  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  NoticesUiState build() {
    Future.microtask(loadNotices);
    return const NoticesUiState(isLoading: true);
  }

  /// Loads notices from the repository (initial load or retry).
  Future<void> loadNotices() async {
    state = state.copyWith(
      isLoading: true,
      hasError: false,
    );

    try {
      final items = await _repository.fetchNotices();
      state = state.copyWith(
        notices: items,
        isLoading: false,
        hasError: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
      );
    }
  }

  /// Pull-to-refresh handler.
  Future<void> refresh() async {
    if (state.isRefreshing) return;
    state = state.copyWith(isRefreshing: true, hasError: false);

    try {
      final items = await _repository.fetchNotices();
      state = state.copyWith(
        notices: items,
        isRefreshing: false,
        hasError: false,
      );
    } catch (_) {
      state = state.copyWith(
        isRefreshing: false,
        hasError: state.notices.isEmpty,
      );
    }
  }

  void setReadFilter(NoticeReadFilter filter) {
    state = state.copyWith(readFilter: filter);
  }

  void toggleCategoryFilter(NoticeCategory category) {
    final next = state.selectedCategory == category ? null : category;
    state = state.copyWith(selectedCategory: next);
  }

  /// Expands or collapses a notice in place.
  ///
  /// When opening an unread notice, marks it read optimistically right away
  /// and rolls back kindly if the repository call fails. Double taps are
  /// ignored while an operation for the same notice is in flight.
  Future<void> toggleExpand(String id) async {
    final expanded = Set<String>.from(state.expandedIds);
    final isOpening = !expanded.contains(id);
    if (isOpening) {
      expanded.add(id);
    } else {
      expanded.remove(id);
    }
    state = state.copyWith(expandedIds: expanded);

    if (!isOpening) return;

    final index = state.notices.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final target = state.notices[index];
    if (target.isRead || state.inFlightIds.contains(id)) {
      return;
    }

    await _optimisticSetRead(id: id, markRead: true, emitUndo: false);
  }

  /// Swipe action to toggle read/unread status with undo support.
  Future<void> swipeToggleRead(String id) async {
    if (state.inFlightIds.contains(id)) return;
    final index = state.notices.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final markRead = !state.notices[index].isRead;
    await _optimisticSetRead(id: id, markRead: markRead, emitUndo: true);
  }

  /// Undoes the most recent swipe read/unread toggle.
  Future<void> undoSwipe(NoticeUndoAction action) async {
    if (state.inFlightIds.contains(action.noticeId)) return;
    await _optimisticSetRead(
      id: action.noticeId,
      markRead: !action.markedAsRead,
      emitUndo: false,
    );
  }

  /// Retries a failed save mutation from the rollback snackbar.
  Future<void> retryFailure(NoticeSaveFailure failure) async {
    switch (failure.kind) {
      case NoticeFailureKind.singleRead:
        if (failure.noticeId != null) {
          await _optimisticSetRead(
            id: failure.noticeId!,
            markRead: true,
            emitUndo: false,
          );
        }
      case NoticeFailureKind.singleUnread:
        if (failure.noticeId != null) {
          await _optimisticSetRead(
            id: failure.noticeId!,
            markRead: false,
            emitUndo: false,
          );
        }
      case NoticeFailureKind.markAllRead:
        await markAllAsRead();
    }
  }

  Future<void> _optimisticSetRead({
    required String id,
    required bool markRead,
    required bool emitUndo,
  }) async {
    final index = state.notices.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final previous = state.notices[index];
    if (previous.isRead == markRead) return;

    final updatedList = List<Notice>.from(state.notices);
    updatedList[index] = previous.copyWith(isRead: markRead);

    final inFlight = Set<String>.from(state.inFlightIds)..add(id);

    state = state.copyWith(
      notices: updatedList,
      inFlightIds: inFlight,
      lastFailure: null,
    );

    try {
      if (markRead) {
        await _repository.markAsRead(id);
      } else {
        await _repository.markAsUnread(id);
      }

      final nextInFlight = Set<String>.from(state.inFlightIds)..remove(id);
      state = state.copyWith(
        inFlightIds: nextInFlight,
        lastUndoAction: emitUndo
            ? NoticeUndoAction(
                noticeId: id,
                markedAsRead: markRead,
                nonce: ++_eventNonce,
              )
            : state.lastUndoAction,
      );
    } catch (_) {
      // Roll back kindly to previous read state.
      final rollbackList = List<Notice>.from(state.notices);
      final currentIndex = rollbackList.indexWhere((n) => n.id == id);
      if (currentIndex != -1) {
        rollbackList[currentIndex] =
            rollbackList[currentIndex].copyWith(isRead: previous.isRead);
      }

      final nextInFlight = Set<String>.from(state.inFlightIds)..remove(id);
      state = state.copyWith(
        notices: rollbackList,
        inFlightIds: nextInFlight,
        lastFailure: NoticeSaveFailure(
          kind: markRead
              ? NoticeFailureKind.singleRead
              : NoticeFailureKind.singleUnread,
          noticeId: id,
          nonce: ++_eventNonce,
        ),
      );
    }
  }

  /// Optimistically marks all notices as read, rolling back on failure.
  Future<void> markAllAsRead() async {
    if (state.isMarkingAllRead || state.unreadCount == 0) return;

    final snapshot = List<Notice>.from(state.notices);
    final optimistic =
        snapshot.map((n) => n.copyWith(isRead: true)).toList(growable: false);

    state = state.copyWith(
      notices: optimistic,
      isMarkingAllRead: true,
      lastFailure: null,
    );

    try {
      await _repository.markAllAsRead();
      state = state.copyWith(isMarkingAllRead: false);
    } catch (_) {
      state = state.copyWith(
        notices: snapshot,
        isMarkingAllRead: false,
        lastFailure: NoticeSaveFailure(
          kind: NoticeFailureKind.markAllRead,
          nonce: ++_eventNonce,
        ),
      );
    }
  }

  void clearFailure() {
    if (state.lastFailure != null) {
      state = state.copyWith(lastFailure: null);
    }
  }

  void clearUndo() {
    if (state.lastUndoAction != null) {
      state = state.copyWith(lastUndoAction: null);
    }
  }

  // Deterministic demo/debug switches.
  bool get failNextLoadArmed => _repository.failNextLoadArmed;
  bool get failNextSaveArmed => _repository.failNextSaveArmed;
  bool get simulateEmptyArmed => _repository.simulateEmptyArmed;

  void armFailNextLoad(bool value) => _repository.armFailNextLoad(value);
  void armFailNextSave(bool value) => _repository.armFailNextSave(value);
  void armSimulateEmpty(bool value) => _repository.armSimulateEmpty(value);

  Future<void> resetReadStateAndReload() async {
    await _repository.resetReadState();
    state = state.copyWith(expandedIds: <String>{});
    await loadNotices();
  }
}
