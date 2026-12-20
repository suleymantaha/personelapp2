import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';

class TemgundrapSearchOption<T> {
  const TemgundrapSearchOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final T value;
  final String label;
  final String? subtitle;
}

Future<T?> showTemgundrapSearchSheet<T>({
  required BuildContext context,
  required String title,
  required List<TemgundrapSearchOption<T>> options,
  T? selectedValue,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _SearchPickerSheet<T>(
        title: title,
        options: options,
        selectedValue: selectedValue,
      ),
    );

class _SearchPickerSheet<T> extends StatefulWidget {
  const _SearchPickerSheet({
    required this.title,
    required this.options,
    this.selectedValue,
  });

  final String title;
  final List<TemgundrapSearchOption<T>> options;
  final T? selectedValue;

  @override
  State<_SearchPickerSheet<T>> createState() => _SearchPickerSheetState<T>();
}

class _SearchPickerSheetState<T> extends State<_SearchPickerSheet<T>> {
  final _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normQuery = TurkishStringNormalizer.foldAscii(_query);
    final filtered = normQuery.isEmpty
        ? widget.options
        : widget.options.where((o) {
            final hay = TurkishStringNormalizer.foldAscii('${o.label} ${o.subtitle ?? ''}');
            return hay.contains(normQuery);
          }).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        maxWidth: 640,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
              child: Text(
                widget.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextField(
                controller: _queryController,
                autofocus: true,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: context.l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _queryController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final opt = filtered[index];
                  final selected = opt.value == widget.selectedValue;
                  return ListTile(
                    selected: selected,
                    title: Text(
                      opt.label.replaceAll('\n', ' '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: opt.subtitle == null || opt.subtitle!.isEmpty
                        ? null
                        : Text(opt.subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: selected ? const Icon(Icons.check_rounded) : null,
                    onTap: () => Navigator.pop(context, opt.value),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
