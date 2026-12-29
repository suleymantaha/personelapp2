import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

class MatrixMonthPickerBar extends StatelessWidget {
  const MatrixMonthPickerBar({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: context.accentSubtleBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: context.l10n.matrixPreviousMonth,
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: InkWell(
              onTap: onSelect,
              borderRadius: BorderRadius.circular(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: context.accentOrOlive,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.matrixNextMonth,
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class MatrixPersonnelSearchField extends StatelessWidget {
  const MatrixPersonnelSearchField({
    super.key,
    required this.controller,
    required this.query,
    required this.totalCount,
    required this.visibleCount,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final int totalCount;
  final int visibleCount;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        key: const ValueKey('matrix-personnel-search'),
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: context.l10n.matrixSearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  tooltip: context.l10n.matrixClearSearchTooltip,
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                )
              : Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      '$visibleCount/$totalCount',
                      style: TextStyle(
                        color: context.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: context.cardBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: context.cardBorderColor),
          ),
        ),
      ),
    );
  }
}

class MatrixEmptyPersonnelState extends StatelessWidget {
  const MatrixEmptyPersonnelState({
    super.key,
    required this.hasQuery,
    required this.onClearSearch,
  });

  final bool hasQuery;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasQuery
                  ? Icons.person_search_outlined
                  : Icons.group_off_outlined,
              size: 46,
              color: context.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              hasQuery
                  ? context.l10n.matrixNoMatchingPersonnel
                  : context.l10n.matrixNoPersonnelToShow,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (hasQuery) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onClearSearch,
                icon: const Icon(Icons.close_rounded),
                label: Text(context.l10n.matrixClearSearchTooltip),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
