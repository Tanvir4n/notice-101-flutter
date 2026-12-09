import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import 'local_read_store.dart';
import 'mock_notices_adapter.dart';
import 'notice_dto.dart';

/// Concrete [NoticesRepository] backed by a [Dio] client with
/// [MockNoticesAdapter] and [LocalReadStore] for restart-safe read persistence.
class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    required Dio dio,
    required MockNoticesAdapter adapter,
    required LocalReadStore localReadStore,
  })  : _dio = dio,
        _adapter = adapter,
        _localReadStore = localReadStore;

  final Dio _dio;
  final MockNoticesAdapter _adapter;
  final LocalReadStore _localReadStore;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );

    final data = response.data ?? <String, dynamic>{};
    final dto = NoticesResponseDto.fromJson(data);
    final persisted = _localReadStore.loadReadFlags();

    return dto.notices.map((item) {
      final domain = item.toDomain();
      if (persisted.containsKey(domain.id)) {
        return domain.copyWith(isRead: persisted[domain.id]!);
      }
      return domain;
    }).toList();
  }

  @override
  Future<void> markAsRead(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/read');
    await _localReadStore.setReadFlag(id, true);
  }

  @override
  Future<void> markAsUnread(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
    await _localReadStore.setReadFlag(id, false);
  }

  @override
  Future<int> markAllAsRead() async {
    final response =
        await _dio.post<Map<String, dynamic>>('/notices/read-all');
    final data = response.data ?? <String, dynamic>{};
    final updated = (data['updated'] as int?) ?? 0;
    final ids = (data['ids'] as List<dynamic>?)?.cast<String>() ?? const [];

    if (ids.isNotEmpty) {
      await _localReadStore.setAllReadFlags(ids, true);
    }

    return updated;
  }

  @override
  void armFailNextLoad(bool value) {
    _adapter.failNextLoadOnce = value;
  }

  @override
  void armFailNextSave(bool value) {
    _adapter.failNextSaveOnce = value;
  }

  @override
  void armSimulateEmpty(bool value) {
    _adapter.simulateEmptyOnce = value;
  }

  @override
  Future<void> resetReadState() async {
    await _localReadStore.clear();
    await _adapter.reset();
  }

  @override
  bool get failNextLoadArmed => _adapter.failNextLoadOnce;

  @override
  bool get failNextSaveArmed => _adapter.failNextSaveOnce;

  @override
  bool get simulateEmptyArmed => _adapter.simulateEmptyOnce;
}
