import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_searchable_picker_sheet.dart';
import 'package:personelapp2/features/temgundrap/services/device_contact_picker.dart';

class TemgundrapCommanderOption {
  const TemgundrapCommanderOption({
    required this.id,
    required this.name,
    required this.rank,
    this.phone = '',
  });

  final int id;
  final String name;
  final String rank;
  final String phone;
}

Future<TemgundrapCommanderOption?> searchCommanderOption(
  BuildContext context, {
  required List<TemgundrapCommanderOption> options,
  required int? selectedId,
}) async {
  final pickedId = await showTemgundrapSearchSheet<int>(
    context: context,
    title: context.l10n.temgundrapOperationCommander,
    selectedValue: selectedId,
    options: [
      for (final item in options)
        TemgundrapSearchOption(
          value: item.id,
          label: '${item.rank} ${item.name}',
          subtitle: TemgundrapFormatters.phone(item.phone),
        ),
    ],
  );
  if (pickedId == null) return null;
  return options.where((item) => item.id == pickedId).firstOrNull;
}

/// Opens device contacts and returns a validated Turkish mobile phone string,
/// or `null` if cancelled or invalid.
Future<String?> pickCommanderPhoneFromContacts(
  BuildContext context, {
  required DeviceContactPicker contactPicker,
}) async {
  final phones = await contactPicker.pickPhoneNumbers();
  if (phones.isEmpty || !context.mounted) return null;
  final rawPhone = phones.length == 1
      ? phones.single
      : await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          builder: (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    sheetContext.l10n.temgundrapSelectNumberToUse,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...phones.map(
                  (phone) => ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: Text(TemgundrapFormatters.phone(phone)),
                    onTap: () => Navigator.pop(sheetContext, phone),
                  ),
                ),
              ],
            ),
          ),
        );
  if (rawPhone == null || !context.mounted) return null;
  final phone = TemgundrapFormatters.phone(rawPhone);
  if (!TemgundrapFormatters.isValidTurkishMobile(phone)) {
    AppNotifications.warning(context.l10n.temgundrapNoValidPhoneFound);
    return null;
  }
  return phone;
}
