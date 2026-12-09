import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../notices_controller.dart';

/// Deterministic one-shot demo/debug controls for demonstrating the Error state,
/// Empty state, Save-failed rollback, Read-state reset, and Light/Dark theme.
class DebugControlsSheet extends ConsumerStatefulWidget {
  const DebugControlsSheet({super.key});

  @override
  ConsumerState<DebugControlsSheet> createState() => _DebugControlsSheetState();
}

class _DebugControlsSheetState extends ConsumerState<DebugControlsSheet> {
  @override
  Widget build(BuildContext context) {
    final tokens = context.noticeTokens;
    final controller = ref.read(noticesControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceMd,
          tokens.spaceLg,
          tokens.spaceLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.mutedInk.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Text(
              'debug_menu_title'.tr(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: tokens.ink,
              ),
            ),
            SizedBox(height: tokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('debug_fail_next_load'.tr()),
              value: controller.failNextLoadArmed,
              activeColor: tokens.primary,
              onChanged: (value) {
                setState(() => controller.armFailNextLoad(value));
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('debug_fail_next_save'.tr()),
              value: controller.failNextSaveArmed,
              activeColor: tokens.primary,
              onChanged: (value) {
                setState(() => controller.armFailNextSave(value));
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('debug_simulate_empty'.tr()),
              value: controller.simulateEmptyArmed,
              activeColor: tokens.primary,
              onChanged: (value) {
                setState(() => controller.armSimulateEmpty(value));
              },
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.translate_rounded, color: tokens.primary),
              title: Text('language_toggle'.tr()),
              onTap: () {
                final isBangla = context.locale.languageCode == 'bn';
                context.setLocale(
                  isBangla ? const Locale('en') : const Locale('bn'),
                );
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.brightness_6_outlined, color: tokens.primary),
              title: Text('debug_toggle_theme'.tr()),
              onTap: () {
                ref
                    .read(themeModeControllerProvider.notifier)
                    .toggle(Theme.of(context).brightness);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.restart_alt_rounded, color: tokens.error),
              title: Text('debug_reset_read_state'.tr()),
              onTap: () {
                Navigator.of(context).pop();
                controller.resetReadStateAndReload();
              },
            ),
          ],
        ),
      ),
    );
  }
}
