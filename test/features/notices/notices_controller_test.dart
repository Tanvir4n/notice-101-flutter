import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/di/app_providers.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';

class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository({
    List<Notice>? seed,
  }) : _items = seed ?? _defaultNotices();

  final List<Notice> _items;
  bool failNextLoad = false;
  bool failNextSave = false;
  bool simulateEmpty = false;
  int markAsReadCalls = 0;
  Completer<void>? pendingSaveCompleter;

  static List<Notice> _defaultNotices() => const [
        Notice(
          id: 'n_001',
          category: NoticeCategory.classes,
          titleEn: 'Class rescheduled',
          titleBn: 'ক্লাসের সময় পরিবর্তন',
          bodyEn: 'Tomorrow Math class moves to 5 PM.',
          bodyBn: 'আগামীকাল গণিত ক্লাস ৫টায়।',
          publishedAt: '09:45:00',
          isRead: false,
        ),
        Notice(
          id: 'n_002',
          category: NoticeCategory.exams,
          titleEn: 'Exam reminder',
          titleBn: 'পরীক্ষার অনুস্মারক',
          bodyEn: 'Model Test 2 starts at 10 AM.',
          bodyBn: 'মডেল টেস্ট ২ সকাল ১০টায়।',
          publishedAt: '16:00:01',
          isRead: false,
        ),
        Notice(
          id: 'n_003',
          category: NoticeCategory.general,
          titleEn: 'Holiday notice',
          titleBn: 'ছুটির বিজ্ঞপ্তি',
          bodyEn: 'Classes will be off on Monday.',
          bodyBn: 'সোমবার ক্লাস বন্ধ থাকবে।',
          publishedAt: '11:59:59',
          isRead: true,
        ),
      ];

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('Simulated load failure');
    }
    if (simulateEmpty) {
      simulateEmpty = false;
      return const [];
    }
    return _items
        .where((n) => !unreadOnly || !n.isRead)
        .toList(growable: false);
  }

  @override
  Future<void> markAsRead(String id) async {
    markAsReadCalls++;
    if (pendingSaveCompleter != null) {
      await pendingSaveCompleter!.future;
    }
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Simulated save failure');
    }
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAsUnread(String id) async {
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Simulated save failure');
    }
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isRead: false);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Simulated save all failure');
    }
    var count = 0;
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        count++;
      }
    }
    return count;
  }

  @override
  void armFailNextLoad(bool value) => failNextLoad = value;

  @override
  void armFailNextSave(bool value) => failNextSave = value;

  @override
  void armSimulateEmpty(bool value) => simulateEmpty = value;

  @override
  bool get failNextLoadArmed => failNextLoad;

  @override
  bool get failNextSaveArmed => failNextSave;

  @override
  bool get simulateEmptyArmed => simulateEmpty;

  @override
  Future<void> resetReadState() async {}
}

void main() {
  group('NoticesController', () {
    late FakeNoticesRepository repo;
    late ProviderContainer container;

    setUp(() {
      repo = FakeNoticesRepository();
      container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('loads notices and computes unreadCount', () async {
      container.read(noticesControllerProvider);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(noticesControllerProvider);
      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
      expect(state.notices.length, 3);
      expect(state.unreadCount, 2);
    });

    test('sets hasError on load failure and recovers on retry', () async {
      repo.armFailNextLoad(true);
      container.read(noticesControllerProvider);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(noticesControllerProvider).hasError, isTrue);

      await container.read(noticesControllerProvider.notifier).loadNotices();
      final recovered = container.read(noticesControllerProvider);
      expect(recovered.hasError, isFalse);
      expect(recovered.notices.length, 3);
    });

    test('optimistically marks read on open and rolls back on save failure', () async {
      container.read(noticesControllerProvider);
      await Future<void>.delayed(Duration.zero);

      repo.armFailNextSave(true);
      final notifier = container.read(noticesControllerProvider.notifier);

      await notifier.toggleExpand('n_001');

      final state = container.read(noticesControllerProvider);
      final n1 = state.notices.firstWhere((n) => n.id == 'n_001');
      expect(n1.isRead, isFalse);
      expect(state.unreadCount, 2);
      expect(state.lastFailure?.kind, NoticeFailureKind.singleRead);
      expect(state.lastFailure?.noticeId, 'n_001');
    });

    test('protects against double taps while markAsRead is in flight', () async {
      container.read(noticesControllerProvider);
      await Future<void>.delayed(Duration.zero);

      repo.pendingSaveCompleter = Completer<void>();
      final notifier = container.read(noticesControllerProvider.notifier);

      final first = notifier.toggleExpand('n_001');
      // Collapse and re-open while first save is still in flight.
      await notifier.toggleExpand('n_001');
      await notifier.toggleExpand('n_001');

      repo.pendingSaveCompleter!.complete();
      await first;

      expect(repo.markAsReadCalls, 1);
    });

    test('markAllAsRead rolls back all items if save fails', () async {
      container.read(noticesControllerProvider);
      await Future<void>.delayed(Duration.zero);

      repo.armFailNextSave(true);
      await container.read(noticesControllerProvider.notifier).markAllAsRead();

      final state = container.read(noticesControllerProvider);
      expect(state.unreadCount, 2);
      expect(state.lastFailure?.kind, NoticeFailureKind.markAllRead);
    });
  });
}
