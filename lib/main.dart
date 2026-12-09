import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/app_providers.dart';
import 'features/notices/data/local_read_store.dart';
import 'features/notices/data/mock_notices_adapter.dart';
import 'features/notices/data/notices_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final localReadStore = LocalReadStore(prefs);
  final initialOverrides = localReadStore.loadReadFlags();

  final adapter = MockNoticesAdapter(
    initialReadOverrides: initialOverrides,
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
    ..httpClientAdapter = adapter;

  final repository = NoticesRepositoryImpl(
    dio: dio,
    adapter: adapter,
    localReadStore: localReadStore,
  );

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          noticesRepositoryProvider.overrideWithValue(repository),
        ],
        child: const Notice101App(),
      ),
    ),
  );
}
