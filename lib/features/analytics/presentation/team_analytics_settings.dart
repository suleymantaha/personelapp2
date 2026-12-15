import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import '../domain/team_analytics.dart';
import 'team_analytics_dates.dart';
import 'team_analytics_filters.dart';
import 'team_analytics_provider.dart';

class TeamAnalyticsSettings extends ConsumerStatefulWidget {
  const TeamAnalyticsSettings(
      {super.key, required this.initialFilter, required this.onChanged});
  final AnalyticsFilter initialFilter;
  final ValueChanged<AnalyticsFilter> onChanged;
  @override
  ConsumerState<TeamAnalyticsSettings> createState() =>
      _TeamAnalyticsSettingsState();
}

class _TeamAnalyticsSettingsState extends ConsumerState<TeamAnalyticsSettings> {
  late AnalyticsFilter filter = widget.initialFilter;
  bool expanded = true;

  void _change(AnalyticsFilter value) {
    setState(() => filter = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(teamAnalyticsProvider(filter));
    return FractionallySizedBox(
      heightFactor: .88,
      child: Column(children: [
        ListTile(
          title: Text(l10n.analyticsSettingsTooltip),
          trailing: IconButton(
              key: const ValueKey('analytics-settings-close'),
              tooltip: l10n.commonClose,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close)),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TeamAnalyticsDates(filter: filter, onChanged: _change),
            const Divider(),
            async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text(l10n.analyticsFiltersLoadFailed),
              data: (data) => TeamAnalyticsFilters(
                  data: data,
                  onChanged: _change,
                  expanded: expanded,
                  onToggle: () => setState(() => expanded = !expanded)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.analyticsMethodologyTitle),
              onTap: () => showAnalyticsMethodology(context),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: Text(l10n.analyticsToggleTheme),
              onTap: () => ref.read(themeModeProvider.notifier).state =
                  Theme.of(context).brightness == Brightness.dark
                      ? ThemeMode.light
                      : ThemeMode.dark,
            ),
            ListTile(
              leading: const Icon(Icons.refresh_rounded),
              title: Text(l10n.analyticsRefresh),
              onTap: () => ref.invalidate(teamAnalyticsProvider(filter)),
            ),
          ]),
        ),
      ]),
    );
  }
}

void showAnalyticsMethodology(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.analyticsMethodologyDialogTitle),
        content: SingleChildScrollView(
          child: Text(l10n.analyticsMethodologyDialogBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonClose),
          )
        ],
      );
    });
