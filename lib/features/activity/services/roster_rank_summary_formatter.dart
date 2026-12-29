import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

/// Formats non-zero rank bucket counts using localized military abbreviations.
List<String> formatRankCountLines(
  RankSummaryCounts counts,
  AppLocalizations l10n,
) =>
    [
      if (counts.subayCount > 0)
        l10n.rosterShortRankCountOfficer(counts.subayCount),
      if (counts.astsubayCount > 0)
        l10n.rosterShortRankCountNco(counts.astsubayCount),
      if (counts.uzmanJandarmaCount > 0)
        l10n.rosterShortRankCountSpecialistGendarmerie(
          counts.uzmanJandarmaCount,
        ),
      if (counts.uzmanErbasCount > 0)
        l10n.rosterShortRankCountSpecialistSergeant(counts.uzmanErbasCount),
      if (counts.erCount > 0)
        l10n.rosterShortRankCountEnlisted(counts.erCount),
    ];
