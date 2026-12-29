import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/matrix/presentation/widgets/matrix_toolbar_controls.dart';

PreferredSizeWidget buildDesktopMatrixAppBar({
  required BuildContext context,
  required DateTime selectedMonth,
  required TextEditingController searchController,
  required String searchQuery,
  required int totalPersonnelCount,
  required int visiblePersonnelCount,
  required VoidCallback? onExport,
  required ValueChanged<int> onChangeMonth,
  required VoidCallback onSelectMonthYear,
  required ValueChanged<String> onSearchChanged,
  required VoidCallback onClearSearch,
}) {
  final isCompact = MediaQuery.sizeOf(context).width < 680;
  final bottomHeight = isCompact ? 126.0 : 78.0;

  return AppBar(
    leading: const AppBackButton(),
    centerTitle: false,
    toolbarHeight: 64,
    titleSpacing: 0,
    title: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.matrixMonthlyTitle,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        Text(
          context.l10n.matrixMonthlySubtitle,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
        ),
      ],
    ),
    actions: [
      IconButton.filledTonal(
        key: const ValueKey('matrix-export-button'),
        tooltip: context.l10n.matrixExportExcel,
        onPressed: onExport,
        icon: const Icon(Icons.file_download_outlined),
        style: IconButton.styleFrom(
          backgroundColor: context.colorScheme.onSurface.withValues(alpha: 0.14),
          foregroundColor: context.colorScheme.onSurface,
          disabledForegroundColor:
              context.colorScheme.onSurface.withValues(alpha: .38),
        ),
      ),
      const SizedBox(width: 12),
    ],
    bottom: PreferredSize(
      preferredSize: Size.fromHeight(bottomHeight),
      child: Container(
        height: bottomHeight,
        padding: EdgeInsets.fromLTRB(16, 8, 16, isCompact ? 10 : 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final monthPicker = MatrixMonthPickerBar(
              label: DateFormat('MMMM yyyy', 'tr_TR').format(selectedMonth),
              onPrevious: () => onChangeMonth(-1),
              onNext: () => onChangeMonth(1),
              onSelect: onSelectMonthYear,
            );
            final search = MatrixPersonnelSearchField(
              controller: searchController,
              query: searchQuery,
              totalCount: totalPersonnelCount,
              visibleCount: visiblePersonnelCount,
              onChanged: onSearchChanged,
              onClear: onClearSearch,
            );

            if (constraints.maxWidth < 648) {
              return Column(
                children: [
                  monthPicker,
                  const SizedBox(height: 8),
                  Expanded(child: search),
                ],
              );
            }
            return Row(
              children: [
                SizedBox(width: 286, child: monthPicker),
                const SizedBox(width: 12),
                Expanded(child: search),
              ],
            );
          },
        ),
      ),
    ),
  );
}
