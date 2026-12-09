import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/di/app_providers.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notices_controller_test.dart';

Future<Widget> _buildTestableApp(FakeNoticesRepository repo) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();

  return EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('bn')],
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    startLocale: const Locale('en'),
    child: ProviderScope(
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
      child: Builder(
        builder: (context) => MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: const NoticesScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('tapping an unread notice expands body and decrements unread badge',
      (tester) async {
    final repo = FakeNoticesRepository();
    await tester.pumpWidget(await _buildTestableApp(repo));
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Tomorrow Math class moves to 5 PM.'), findsNothing);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text('Tomorrow Math class moves to 5 PM.'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('failed mark-as-read rolls back and shows Retry snackbar',
      (tester) async {
    final repo = FakeNoticesRepository()..armFailNextSave(true);
    await tester.pumpWidget(await _buildTestableApp(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
}
