import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/services/session_storage.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/backup_restore_dialog.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/task_team_repair_dialog.dart';

class DashboardSettings {
  const DashboardSettings._();

  static void showSettingsBottomSheet(
    BuildContext context,
    WidgetRef ref,
    String username,
    bool isAdmin,
  ) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (ctx) {
          return Consumer(
            builder: (ctx, sheetRef, _) {
              final themeMode = sheetRef.watch(themeModeProvider);
              final compactTheme = MediaQuery.sizeOf(ctx).width < 360;

              return SafeArea(
                child: ResponsiveCenter(
                  maxWidth: 600,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: context.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: context.accentOrOlive,
                            child: Icon(
                              Icons.person,
                              color: context.onAccentOrOlive,
                            ),
                          ),
                          title: Text(
                            context.l10n.settingsUserAccount(username),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            isAdmin
                                ? context.l10n.settingsRoleAdmin
                                : context.l10n.settingsRoleCommander,
                          ),
                        ),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    themeMode == ThemeMode.dark
                                        ? Icons.dark_mode
                                        : (themeMode == ThemeMode.light
                                            ? Icons.light_mode
                                            : Icons.brightness_auto),
                                    color: context.accentOrOlive,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    context.l10n.settingsAppTheme,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<ThemeMode>(
                                  showSelectedIcon: !compactTheme,
                                  segments: [
                                    ButtonSegment<ThemeMode>(
                                      value: ThemeMode.light,
                                      label: Text(
                                          context.l10n.settingsThemeLight,
                                          maxLines: 1,
                                          softWrap: false),
                                      icon: compactTheme
                                          ? null
                                          : const Icon(
                                              Icons.light_mode_outlined),
                                    ),
                                    ButtonSegment<ThemeMode>(
                                      value: ThemeMode.dark,
                                      label: Text(
                                          context.l10n.settingsThemeDark,
                                          maxLines: 1,
                                          softWrap: false),
                                      icon: compactTheme
                                          ? null
                                          : const Icon(
                                              Icons.dark_mode_outlined),
                                    ),
                                    ButtonSegment<ThemeMode>(
                                      value: ThemeMode.system,
                                      label: Text(
                                          context.l10n.settingsThemeSystem,
                                          maxLines: 1,
                                          softWrap: false),
                                      icon: compactTheme
                                          ? null
                                          : const Icon(Icons.brightness_auto),
                                    ),
                                  ],
                                  selected: {themeMode},
                                  onSelectionChanged: (
                                    Set<ThemeMode> selection,
                                  ) async {
                                    final newMode = selection.first;
                                    sheetRef.read(themeModeProvider.notifier).state =
                                        newMode;
                                    await SessionStorage.saveThemeMode(newMode);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (sheetRef.watch(userSessionProvider)?.isAdmin ??
                            false) ...[
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              Icons.history_rounded,
                              color: context.accentOrOlive,
                            ),
                            title: Text(context.l10n.dashboardRepairTaskTeamTitle),
                            subtitle: Text(
                              context.l10n.dashboardRepairTaskTeamSubtitle,
                            ),
                            onTap: () async {
                              if (!(ref.read(userSessionProvider)?.isAdmin ??
                                  false)) {
                                return;
                              }
                              Navigator.pop(ctx);
                              await showTaskTeamRepairDialog(
                                context: context,
                                database: ref.read(databaseProvider),
                              );
                            },
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.storage_rounded,
                              color: context.accentOrOlive,
                            ),
                            title: Text(context.l10n.settingsFullBackup),
                            subtitle: Text(
                              context.l10n.settingsFullBackupSubtitle,
                            ),
                            onTap: () async {
                              Navigator.pop(ctx);
                              final restored = await showBackupRestoreSurface(
                                context: context,
                                database: ref.read(databaseProvider),
                              );
                              if (restored && context.mounted) {
                                ref.invalidate(allPersonnelProvider);
                                ref.invalidate(allSquadsProvider);
                                ref.invalidate(allCommandersProvider);
                                ref.invalidate(filteredActivitiesProvider);
                                ref.invalidate(pendingAssignmentsProvider);
                              }
                            },
                          ),
                          if (kDebugMode)
                            ListTile(
                              leading: Icon(
                                Icons.group_add,
                                color: context.accentOrOlive,
                              ),
                              title: Text(
                                  context.l10n.settingsAddTestPersonnelTitle),
                              subtitle: Text(
                                context.l10n.settingsAddTestPersonnelSubtitle,
                              ),
                              onTap: () async {
                                Navigator.pop(ctx);
                                final repo = ref.read(
                                  personnelRepositoryProvider,
                                );
                                final count =
                                    await repo.seedTestPersonnelPerSquad();
                                if (context.mounted) {
                                  AppNotifications.success(
                                    context.l10n
                                        .settingsTestPersonnelAddedSuccess(
                                            count),
                                  );
                                }
                              },
                            ),
                          if (kDebugMode)
                            ListTile(
                              leading: Icon(
                                Icons.delete_sweep,
                                color: context.rejectedColor,
                              ),
                              title: Text(
                                context.l10n.settingsClearTestPersonnelTitle,
                                style: TextStyle(color: context.rejectedColor),
                              ),
                              subtitle: Text(
                                context.l10n.settingsClearTestPersonnelSubtitle,
                              ),
                              onTap: () async {
                                Navigator.pop(ctx);
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (dCtx) => AlertDialog(
                                    title: Text(context.l10n
                                        .settingsDeletePersonnelConfirmTitle),
                                    content: Text(
                                      context.l10n
                                          .settingsDeleteTestPersonnelConfirmMessage,
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dCtx, false),
                                        child: Text(context.l10n.commonCancel
                                            .toUpperCase()),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              context.colorScheme.error,
                                          foregroundColor:
                                              context.colorScheme.onError,
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(dCtx, true),
                                        child: Text(context.l10n.commonDelete
                                            .toUpperCase()),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true && context.mounted) {
                                  final repo = ref.read(
                                    personnelRepositoryProvider,
                                  );
                                  await repo.deleteAllPersonnel();
                                  if (context.mounted) {
                                    AppNotifications.info(
                                      context.l10n.settingsTestPersonnelCleared,
                                    );
                                  }
                                }
                              },
                            ),
                        ],
                      ],
                    ),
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
