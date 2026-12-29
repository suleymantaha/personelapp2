import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_contact_phone_sheet.dart';
import 'package:personelapp2/features/temgundrap/services/device_contact_picker.dart';

export 'temgundrap_contact_phone_sheet.dart' show TemgundrapCommanderOption;

class TemgundrapCommanderPicker extends StatefulWidget {
  const TemgundrapCommanderPicker({
    required this.options,
    required this.onChanged,
    this.initialValue,
    this.onPhoneLearned,
    this.contactPicker = const FlutterDeviceContactPicker(),
    this.embedded = false,
    super.key,
  });

  final List<TemgundrapCommanderOption> options;
  final ValueChanged<CommanderSnapshot> onChanged;
  final CommanderSnapshot? initialValue;
  final Future<void> Function(int personnelId, String phone)? onPhoneLearned;
  final DeviceContactPicker contactPicker;
  final bool embedded;

  @override
  State<TemgundrapCommanderPicker> createState() =>
      _TemgundrapCommanderPickerState();
}

class _TemgundrapCommanderPickerState extends State<TemgundrapCommanderPicker> {
  final _phoneController = TextEditingController();
  TemgundrapCommanderOption? _selected;
  bool _pickingContact = false;

  @override
  void initState() {
    super.initState();
    _syncFromInitial(widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant TemgundrapCommanderPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final prev = oldWidget.initialValue;
    final next = widget.initialValue;
    final initialChanged = prev?.personnelId != next?.personnelId ||
        prev?.name != next?.name ||
        prev?.rank != next?.rank ||
        prev?.phone != next?.phone;
    if (initialChanged || oldWidget.options != widget.options) {
      _syncFromInitial(next);
    }
  }

  void _syncFromInitial(CommanderSnapshot? initial) {
    _selected = null;
    if (initial != null) {
      for (final option in widget.options) {
        if (option.id == initial.personnelId) {
          _selected = option;
          break;
        }
      }
      final formatted = TemgundrapFormatters.phone(initial.phone);
      if (_phoneController.text != formatted) {
        _phoneController.text = formatted;
      }
    } else if (_phoneController.text.isNotEmpty) {
      _phoneController.clear();
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _emit() {
    final selected = _selected;
    final phone = TemgundrapFormatters.phone(_phoneController.text);
    if (selected != null) {
      widget.onChanged(CommanderSnapshot(
        personnelId: selected.id,
        name: selected.name,
        rank: selected.rank,
        phone: phone,
      ));
      return;
    }
    final fallback = widget.initialValue;
    if (fallback != null && fallback.name.trim().isNotEmpty) {
      widget.onChanged(CommanderSnapshot(
        personnelId: fallback.personnelId,
        name: fallback.name,
        rank: fallback.rank,
        phone: phone,
      ));
    }
  }

  Future<void> _rememberPhone(String value) async {
    final selected = _selected;
    final phone = TemgundrapFormatters.phone(value);
    if (selected != null && TemgundrapFormatters.isValidTurkishMobile(phone)) {
      try {
        await widget.onPhoneLearned?.call(selected.id, phone);
      } catch (error) {
        debugPrint(
          'TemgundrapCommanderPicker onPhoneLearned failed: ${error.runtimeType}',
        );
      }
    }
  }

  Future<void> _pickFromContacts() async {
    if (_selected == null) {
      AppNotifications.warning(context.l10n.temgundrapSelectCommanderFirst);
      return;
    }
    setState(() => _pickingContact = true);
    try {
      final phone = await pickCommanderPhoneFromContacts(
        context,
        contactPicker: widget.contactPicker,
      );
      if (phone == null || !mounted) return;
      _phoneController.text = phone;
      _emit();
      await _rememberPhone(phone);
      if (mounted) {
        AppNotifications.success(
          context.l10n.temgundrapPhoneMatchedWithPersonnel,
        );
      }
    } finally {
      if (mounted) setState(() => _pickingContact = false);
    }
  }

  Future<void> _searchCommander() async {
    final selected = await searchCommanderOption(
      context,
      options: widget.options,
      selectedId: _selected?.id,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selected = selected;
      _phoneController.text = TemgundrapFormatters.phone(selected.phone);
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.temgundrapOperationCommander,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              key: const Key('search-commander-button'),
              tooltip: context.l10n.commonSearch,
              visualDensity: VisualDensity.compact,
              onPressed: widget.options.isEmpty ? null : _searchCommander,
              icon: const Icon(Icons.search_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        KeyedSubtree(
          key: ValueKey('commander-dd-${_selected?.id}'),
          child: DropdownButtonFormField<int>(
            key: const Key('commander-picker'),
            initialValue: _selected?.id,
            isExpanded: true,
            decoration: InputDecoration(
              isDense: true,
              labelText: context.l10n.temgundrapSelectFromPersonnelList,
            ),
            items: widget.options
                .map((item) => DropdownMenuItem(
                      value: item.id,
                      child: Text('${item.rank} ${item.name}', overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              final selected =
                  widget.options.where((item) => item.id == id).firstOrNull;
              if (selected == null) return;
              setState(() {
                _selected = selected;
                _phoneController.text = TemgundrapFormatters.phone(selected.phone);
              });
              _emit();
            },
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: const Key('commander-phone'),
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            isDense: true,
            labelText: context.l10n.temgundrapPhoneToUse,
            hintText: context.l10n.commonPhoneHint,
            helperText: context.l10n.temgundrapPhoneAutoMatchesNextTime,
            suffixIcon: IconButton(
              key: const Key('pick-commander-contact'),
              tooltip: context.l10n.temgundrapSelectFromContacts,
              onPressed: kIsWeb || _pickingContact ? null : _pickFromContacts,
              icon: _pickingContact
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.contact_phone_outlined),
            ),
          ),
          validator: (value) => TemgundrapFormatters.isValidTurkishMobile(value ?? '')
              ? null
              : context.l10n.temgundrapEnterValidPhone,
          onChanged: (value) {
            _emit();
            _rememberPhone(value);
          },
        ),
      ],
    );
    if (widget.embedded) return content;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: content));
  }
}
