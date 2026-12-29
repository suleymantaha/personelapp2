import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';

Future<void> showMakeCommanderDialog(
  BuildContext context,
  WidgetRef ref,
  PersonelTableData personnel,
) async {
  final suggestedUser = TurkishStringNormalizer.foldAscii(personnel.adSoyad)
      .replaceAll(RegExp(r'\s+'), '.');
  final userCtrl = TextEditingController(text: suggestedUser);
  var selectedSquadId = personnel.timId;
  var saving = false;

  try {
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final squadsAsync = ref.watch(allSquadsProvider);
          return AlertDialog(
            title: Text(
              context.l10n.personnelMakeCommanderTitle(
                personnel.rutbe,
                personnel.adSoyad,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.personnelMakeCommanderDescription,
                    style: TextStyle(fontSize: 13, color: context.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: userCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.personnelUsernameLabel,
                      prefixIcon: const Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 12),
                  squadsAsync.when(
                    data: (squads) {
                      final validSquad =
                          squads.any((s) => s.id == selectedSquadId)
                              ? selectedSquadId
                              : null;
                      return DropdownButtonFormField<int?>(
                        menuMaxHeight: modernDropdownMenuMaxHeight(context),
                        borderRadius: modernDropdownBorderRadius,
                        dropdownColor: modernDropdownColor(context),
                        initialValue: validSquad,
                        decoration: InputDecoration(
                          labelText: context.l10n.personnelTargetSquadLabel,
                        ),
                    items: squads
                        .map((s) => DropdownMenuItem<int?>(
                              value: s.id,
                              child: Text(s.timAdi),
                            ))
                        .toList(),
                    onChanged: saving
                        ? null
                        : (val) => setDialogState(() => selectedSquadId = val),
                  );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (err, _) => Text(
                      context.l10n.commonErrorWithDetails(err.toString()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.personnelFirstLoginPasswordHint,
                    style:
                        TextStyle(fontSize: 12, color: context.textSecondary),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                child: Text(context.l10n.commonCancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.accentOrOlive,
                  foregroundColor: context.onAccentOrOlive,
                ),
                onPressed: saving
                    ? null
                    : () async {
                        final u = userCtrl.text.trim();
                        if (u.isEmpty || selectedSquadId == null) {
                          AppNotifications.warning(
                            context.l10n.personnelUsernameAndSquadWarning,
                          );
                          return;
                        }
                        setDialogState(() => saving = true);
                        try {
                          await ref
                              .read(personnelRepositoryProvider)
                              .assignPersonnelAsCommander(
                                kullaniciAdi: u,
                                timId: selectedSquadId!,
                                personnelId: personnel.id,
                              );
                          if (ctx.mounted) {
                            Navigator.of(ctx).pop();
                            AppNotifications.success(
                              context.l10n.personnelCommanderSuccess(personnel.adSoyad),
                            );
                          }
                        } catch (error) {
                          if (ctx.mounted) {
                            setDialogState(() => saving = false);
                            AppNotifications.error(context.l10n.personnelErrorSaveFailed('$error'));
                          }
                        }
                      },
                child: Text(context.l10n.personnelMakeCommanderAction),
              ),
            ],
          );
        },
      ),
    );
  } finally {
    userCtrl.dispose();
  }
}

Future<void> showCommanderDelegationDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.l10n.personnelCommanderDelegationTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: Consumer(
          builder: (context, ref, _) {
            final commandersAsync = ref.watch(allCommandersProvider);
            final squadsAsync = ref.watch(allSquadsProvider);
            return commandersAsync.when(
              data: (commanders) {
                if (commanders.isEmpty) {
                  return Text(context.l10n.personnelNoCommandersFound);
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: commanders.length,
                  itemBuilder: (context, index) {
                    final cmd = commanders[index];
                    return squadsAsync.when(
                      data: (squads) => _CommanderDelegationCard(
                        cmd: cmd,
                        squads: squads,
                        ref: ref,
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text(
                        context.l10n.commonErrorWithDetails(err.toString()),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Text(context.l10n.commonErrorWithDetails(err.toString())),
            );
          },
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(context.l10n.personnelAuthorizeNewCommander),
          onPressed: () => _showNewCommanderDialog(ctx, ref),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(context.l10n.commonClose),
        ),
      ],
    ),
  );
}

class _CommanderDelegationCard extends StatelessWidget {
  const _CommanderDelegationCard({
    required this.cmd,
    required this.squads,
    required this.ref,
  });

  final KullaniciTableData cmd;
  final List<TimTableData> squads;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.personnelCommanderLabel(cmd.kullaniciAdi),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<int?>(
              menuMaxHeight: modernDropdownMenuMaxHeight(context),
              borderRadius: modernDropdownBorderRadius,
              dropdownColor: modernDropdownColor(context),
              initialValue: cmd.timId,
              decoration: InputDecoration(
                labelText: context.l10n.personnelAssignedSquadLabel,
                isDense: true,
              ),
              items: [
                DropdownMenuItem<int?>(
                  child: Text(
                    context.l10n.personnelUnassignedOrUnauthorized,
                    style: TextStyle(color: context.rejectedColor),
                  ),
                ),
                ...squads.map((s) => DropdownMenuItem<int?>(value: s.id, child: Text(s.timAdi))),
              ],
              onChanged: (newTimId) async {
                try {
                  await ref
                      .read(personnelRepositoryProvider)
                      .assignCommanderToSquad(userId: cmd.id, timId: newTimId);
                } catch (error) {
                  if (context.mounted) {
                    AppNotifications.error(context.l10n.personnelErrorSaveFailed('$error'));
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showNewCommanderDialog(BuildContext ctx, WidgetRef ref) async {
  final userCtrl = TextEditingController();
  var saving = false;
  try {
    await showDialog<void>(
      context: ctx,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text(dialogCtx.l10n.personnelNewCommanderDialogTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: userCtrl,
                  decoration: InputDecoration(
                    labelText: dialogCtx.l10n.personnelUsernameExampleLabel,
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dialogCtx.l10n.personnelNoPasswordNeededHint,
                  style:
                      TextStyle(fontSize: 12, color: dialogCtx.textSecondary),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(dialogCtx).pop(),
              child: Text(dialogCtx.l10n.commonCancel),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final u = userCtrl.text.trim();
                      if (u.isEmpty) return;
                      setDialogState(() => saving = true);
                      try {
                        await ref
                            .read(personnelRepositoryProvider)
                            .createUserAccount(
                              kullaniciAdi: u,
                              rol: 'tim_komutani',
                            );
                        if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                      } catch (error) {
                        if (dialogCtx.mounted) {
                          setDialogState(() => saving = false);
                          AppNotifications.error(
                            dialogCtx.l10n.personnelErrorSaveFailed('$error'),
                          );
                        }
                      }
                    },
              child: Text(dialogCtx.l10n.personnelAuthorizeAction),
            ),
          ],
        ),
      ),
    );
  } finally {
    userCtrl.dispose();
  }
}
