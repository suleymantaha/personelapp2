import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

Widget buildMobileMatrixAppBar({
  required BuildContext context,
  required DateTime selectedMonth,
  required TextEditingController searchController,
  required String searchQuery,
  required bool isMobileSearchOpen,
  required int totalPersonnelCount,
  required int visiblePersonnelCount,
  required VoidCallback? onExport,
  required ValueChanged<int> onChangeMonth,
  required VoidCallback onSelectMonthYear,
  required ValueChanged<String> onSearchChanged,
  required VoidCallback onToggleMobileSearch,
  required VoidCallback onClearSearch,
}) {
  final compactMonth = MediaQuery.sizeOf(context).width < 360;
  final monthLabel =
      DateFormat(compactMonth ? 'MM\nyyyy' : 'MMM yyyy', 'tr_TR')
          .format(selectedMonth);

  return SliverAppBar(
    floating: true,
    snap: true,
    toolbarHeight: 56,
    titleSpacing: 4,
    leading: const AppBackButton(),
    title: isMobileSearchOpen
        ? TextField(
            key: const ValueKey('matrix-personnel-search'),
            controller: searchController,
            autofocus: true,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: context.l10n.matrixSearchHint,
              hintStyle: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: context.l10n.matrixClearSearchTooltip,
                      onPressed: onClearSearch,
                      icon: Icon(
                        Icons.close_rounded,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
              filled: true,
              fillColor: context.colorScheme.onSurface.withValues(alpha: 0.14),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          )
        : Row(
            children: [
              IconButton(
                tooltip: context.l10n.matrixPreviousMonth,
                onPressed: () => onChangeMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: InkWell(
                  onTap: onSelectMonthYear,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!compactMonth) ...[
                          const Icon(Icons.calendar_month_outlined, size: 18),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            monthLabel,
                            semanticsLabel: DateFormat('MMMM yyyy', 'tr_TR')
                                .format(selectedMonth),
                            maxLines: compactMonth ? 2 : 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compactMonth ? 12 : 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.matrixNextMonth,
                onPressed: () => onChangeMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
    actions: [
      IconButton(
        key: const ValueKey('matrix-mobile-search-button'),
        tooltip: isMobileSearchOpen
            ? context.l10n.matrixCloseSearchTooltip
            : context.l10n.matrixSearchPersonnelTooltip,
        onPressed: onToggleMobileSearch,
        icon: Icon(
          isMobileSearchOpen ? Icons.arrow_back_rounded : Icons.search_rounded,
        ),
      ),
      if (!isMobileSearchOpen)
        PopupMenuButton<String>(
          key: const ValueKey('matrix-export-menu'),
          tooltip: context.l10n.matrixExportExcel,
          enabled: onExport != null,
          onSelected: (value) {
            if (value == 'excel') onExport?.call();
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: 'excel',
              child: Row(
                children: [
                  const Icon(Icons.file_download_outlined, size: 20),
                  const SizedBox(width: 10),
                  Text(context.l10n.matrixExportExcel),
                ],
              ),
            ),
          ],
          icon: const Icon(Icons.more_vert_rounded),
        ),
      const SizedBox(width: 4),
    ],
    bottom: searchQuery.trim().isEmpty
        ? null
        : PreferredSize(
            preferredSize: const Size.fromHeight(36),
            child: Container(
              width: double.infinity,
              height: 36,
              padding: const EdgeInsets.only(left: 16, right: 4),
              alignment: Alignment.centerLeft,
              color: Theme.of(context).colorScheme.surface,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.matrixSearchPersonnelResult(
                        searchQuery,
                        visiblePersonnelCount,
                        totalPersonnelCount,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.matrixClearSearchTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: onClearSearch,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ),
  );
}
