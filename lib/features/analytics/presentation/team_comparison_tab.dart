import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import '../domain/period_duty_ledger.dart';
import 'widgets/team_comparison_card.dart';

class TeamComparisonTab extends StatelessWidget {
  const TeamComparisonTab({super.key, required this.ledger});

  final PeriodDutyLedger ledger;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (ledger.teams.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: Text(l10n.analyticsTeamComparisonEmpty)),
      );
    }

    final membersByTeam = <int, List<LedgerPersonRow>>{};
    for (final person in ledger.personnel) {
      if (person.teamId != null) {
        membersByTeam.putIfAbsent(person.teamId!, () => []).add(person);
      }
    }

    final globalMaxX = ledger.teams.fold<int>(
      1,
      (m, t) => math.max(m, math.max(t.maxX, ledger.unitAverageX.ceil())),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaled = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
        final twoCols = !scaled && constraints.maxWidth >= 900;
        if (!twoCols) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final team in ledger.teams)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TeamComparisonCard(
                    team: team,
                    members: membersByTeam[team.teamId] ?? const [],
                    globalMaxX: globalMaxX,
                    unitAverageX: ledger.unitAverageX,
                    periodStart: ledger.start,
                  ),
                ),
            ],
          );
        }

        final colWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final team in ledger.teams)
              SizedBox(
                width: colWidth,
                child: TeamComparisonCard(
                  team: team,
                  members: membersByTeam[team.teamId] ?? const [],
                  globalMaxX: globalMaxX,
                  unitAverageX: ledger.unitAverageX,
                  periodStart: ledger.start,
                ),
              ),
          ],
        );
      },
    );
  }
}
