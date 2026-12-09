import 'notice.dart';

/// Contract for fetching notices and persisting read status.
///
/// The presentation layer depends only on this abstraction and never imports
/// the data layer directly.
abstract interface class NoticesRepository {
  /// Fetches notices from the API, optionally filtered to unread items.
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  /// Marks a single notice [id] as read on the server and local storage.
  Future<void> markAsRead(String id);

  /// Marks a single notice [id] as unread on the server and local storage.
  Future<void> markAsUnread(String id);

  /// Marks all notices as read and returns the count of updated items.
  Future<int> markAllAsRead();

  /// Arms a one-shot failure on the next load request (for testing/demo).
  void armFailNextLoad(bool value);

  /// Arms a one-shot failure on the next save request (for testing/demo).
  void armFailNextSave(bool value);

  /// Arms a one-shot empty response on the next load request (for testing/demo).
  void armSimulateEmpty(bool value);

  /// Clears locally persisted read overrides and resets mock state.
  Future<void> resetReadState();

  bool get failNextLoadArmed;
  bool get failNextSaveArmed;
  bool get simulateEmptyArmed;
}
