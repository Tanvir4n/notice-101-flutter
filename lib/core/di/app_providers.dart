import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/notices/domain/notices_repository.dart';

part 'app_providers.g.dart';

/// Abstract repository provider overridden in `main.dart` (and in tests).
///
/// Keeping this in `core/di` ensures the presentation layer never imports
/// anything from `features/notices/data`.
final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => throw UnimplementedError(
    'noticesRepositoryProvider must be overridden at app startup.',
  ),
);

/// Controls the active [ThemeMode] (system, light, or dark).
@riverpod
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  void toggle(Brightness currentBrightness) {
    state = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}
