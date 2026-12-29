import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

const _stickyPersonnelColumnWidth = 260.0;
const _desktopRowHeight = 44.0;

class MatrixDesktopPersonnelColumn extends StatelessWidget {
  const MatrixDesktopPersonnelColumn({
    super.key,
    required this.members,
    required this.matrixData,
  });

  final List<PersonelTableData> members;
  final Map<int, Map<int, MatrixDayCell>> matrixData;

  @override
  Widget build(BuildContext context) {
    final headerStyle = TextStyle(
      color: context.dayHeaderTextColor(isToday: false),
      fontWeight: FontWeight.bold,
      fontSize: 11,
    );

    return SizedBox(
      width: _stickyPersonnelColumnWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _desktopRowHeight,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: context.headerBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      context.l10n.matrixOrderNumberShort,
                      style: headerStyle,
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: Text(context.l10n.personnelRank, style: headerStyle),
                  ),
                  Expanded(
                    child: Text(
                      context.l10n.personnelFullName,
                      style: headerStyle,
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      context.l10n.matrixTotalShort,
                      textAlign: TextAlign.center,
                      style: headerStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...members.asMap().entries.map((mEntry) {
            final rowNumber = mEntry.key + 1;
            final p = mEntry.value;
            final pStatusMap = matrixData[p.id] ?? const {};
            final dutyCount = pStatusMap.values
                .where((s) => s.displayCode == MatrixCellCode.duty)
                .length;

            return SizedBox(
              height: _desktopRowHeight,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: context.cardBorderColor, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: context.accentOrOlive,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$rowNumber',
                        style: TextStyle(
                          color: context.onAccentOrOlive,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 60,
                      child: Text(
                        p.rutbe,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: context.accentOrOlive,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        p.adSoyad,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 24,
                      decoration: BoxDecoration(
                        color: dutyCount > 0
                            ? context.accentOrOlive.withValues(alpha: 0.15)
                            : VisualPalette.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$dutyCount',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: context.accentOrOlive,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
