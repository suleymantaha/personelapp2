import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';

class EditActivityBlockDialog extends StatefulWidget {
  const EditActivityBlockDialog({
    required this.block,
    this.availableSquads = const [],
    super.key,
  });

  final ParsedActivityBlock block;
  final List<TimTableData> availableSquads;

  static Future<ParsedActivityBlock?> show(
    BuildContext context,
    ParsedActivityBlock block, {
    List<TimTableData> availableSquads = const [],
  }) {
    return showModalBottomSheet<ParsedActivityBlock>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => EditActivityBlockDialog(
        block: block,
        availableSquads: availableSquads,
      ),
    );
  }

  @override
  State<EditActivityBlockDialog> createState() =>
      _EditActivityBlockDialogState();
}

class _EditActivityBlockDialogState extends State<EditActivityBlockDialog> {
  late final TextEditingController _activityController;
  late final TextEditingController _teamController;
  late final TextEditingController _timeController;
  DateTime? _selectedDate;
  String? _selectedDuty;
  bool _teamWasEdited = false;

  static const List<String> _quickDuties = [
    DutyOrLeaveType.heybet,
    DutyOrLeaveType.hazirKita,
    DutyOrLeaveType.guluskur,
    DutyOrLeaveType.gorevli,
    DutyOrLeaveType.heybetKomutani,
  ];

  static final List<String> _standardDuties = DutyOrLeaveType.allDuties
      .where(DutyOrLeaveType.isOperationalDuty)
      .toList(growable: false);

  late final List<String> _dropdownOptions;

  static const String _defaultTeamOption = '__DEFAULT_TEAM__';
  static const String _customTeamOption = '__CUSTOM_TEAM__';

  late String _selectedTeamOption;
  late final List<String> _teamDropdownOptions;

  @override
  void initState() {
    super.initState();
    final initialActivity = widget.block.parsedActivityType.trim();
    final initialTeam = widget.block.parsedTimName.trim();
    _activityController = TextEditingController(text: initialActivity);
    _teamController = TextEditingController(text: initialTeam);
    _timeController = TextEditingController(text: widget.block.parsedTimeRange);
    _selectedDate = DateTime.tryParse(widget.block.parsedDate);

    final options = <String>[..._standardDuties];
    if (initialActivity.isNotEmpty &&
        !options.contains(initialActivity) &&
        initialActivity != DutyOrLeaveType.diger) {
      options.insert(0, initialActivity);
    }
    _dropdownOptions = options;

    if (options.contains(initialActivity)) {
      _selectedDuty = initialActivity;
    } else if (initialActivity.isEmpty) {
      _selectedDuty = null;
    } else {
      _selectedDuty = DutyOrLeaveType.diger;
    }

    final teamOpts = <String>[_defaultTeamOption];
    for (final squad in widget.availableSquads) {
      final name = squad.timAdi.trim();
      if (name.isNotEmpty && !teamOpts.contains(name)) {
        teamOpts.add(name);
      }
    }
    if (initialTeam.isNotEmpty && !teamOpts.contains(initialTeam)) {
      teamOpts.add(initialTeam);
    }
    teamOpts.add(_customTeamOption);
    _teamDropdownOptions = teamOpts;

    if (initialTeam.isEmpty) {
      _selectedTeamOption = _defaultTeamOption;
    } else if (teamOpts.contains(initialTeam)) {
      _selectedTeamOption = initialTeam;
    } else {
      _selectedTeamOption = _customTeamOption;
    }
  }

  @override
  void dispose() {
    _activityController.dispose();
    _teamController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _selectTeam(String option) {
    setState(() {
      _teamWasEdited = true;
      _selectedTeamOption = option;
      if (option == _defaultTeamOption) {
        _teamController.text = '';
      } else if (option != _customTeamOption) {
        _teamController.text = option;
      }
    });
  }

  void _selectDuty(String duty) {
    setState(() {
      _selectedDuty = duty;
      if (duty == DutyOrLeaveType.diger) {
        // Keep existing text or clear for custom entry
      } else {
        _activityController.text = duty;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = _selectedDate;
    final canSave =
        selectedDate != null && _activityController.text.trim().isNotEmpty;
    final suggestedTeam = !_teamWasEdited && widget.block.taskTeamId == null
        ? widget.availableSquads
            .where((team) =>
                BulkImportLearningService.normalizeTeam(team.timAdi) ==
                BulkImportLearningService.normalizeTeam(_teamController.text))
            .singleOrNull
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded,
                  color: context.accentOrOlive, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.bulkImportEditBlockTitle,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hızlı Seçim Çipleri (Quick Select Chips)
          Text(
            context.l10n.bulkImportQuickDutySelection,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickDuties.map((duty) {
                final isSelected = _activityController.text.trim() == duty;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(
                      duty,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected
                            ? context.onAccentOrOlive
                            : context.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: context.accentOrOlive,
                    backgroundColor: Theme.of(context).cardColor,
                    onSelected: (selected) {
                      if (selected) _selectDuty(duty);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Görev / Faaliyet Türü Dropdown
          DropdownButtonFormField<String>(
            initialValue: _selectedDuty != null &&
                    _dropdownOptions.contains(_selectedDuty)
                ? _selectedDuty
                : null,
            hint: Text(context.l10n.bulkImportSelectDutyHint),
            isExpanded: true,
            menuMaxHeight: modernDropdownMenuMaxHeight(context),
            borderRadius: modernDropdownBorderRadius,
            dropdownColor: modernDropdownColor(context),
            decoration: InputDecoration(
              labelText: context.l10n.bulkImportSelectDutyType,
              prefixIcon: const Icon(Icons.list_alt_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            items: _dropdownOptions.map((d) {
              final label = d == DutyOrLeaveType.diger
                  ? context.l10n.bulkImportCustomTeamOption
                  : d;
              return DropdownMenuItem(
                value: d,
                child: Text(label),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) _selectDuty(val);
            },
          ),
          const SizedBox(height: 12),

          // Görev / Faaliyet Adı TextField
          TextField(
            key: const Key('bulk-edit-activity'),
            controller: _activityController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: context.l10n.bulkImportCustomDutyName,
              prefixIcon: const Icon(Icons.edit_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          // Takım / Tim Seçin Dropdown
          if (suggestedTeam != null) ...[
            Text(
              context.l10n.bulkImportSuggestedTeamNotice(suggestedTeam.timAdi),
              style: TextStyle(color: context.pendingColor),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('bulk-edit-confirm-team'),
                onPressed: () => _selectTeam(suggestedTeam.timAdi),
                icon: const Icon(Icons.check_rounded),
                label: Text(context.l10n.bulkImportConfirmTeamForDuty),
              ),
            ),
            const SizedBox(height: 6),
          ],
          DropdownButtonFormField<String>(
            key: const Key('bulk-edit-team-dropdown'),
            initialValue: _teamDropdownOptions.contains(_selectedTeamOption)
                ? _selectedTeamOption
                : _customTeamOption,
            isExpanded: true,
            menuMaxHeight: modernDropdownMenuMaxHeight(context),
            borderRadius: modernDropdownBorderRadius,
            dropdownColor: modernDropdownColor(context),
            decoration: InputDecoration(
              labelText: context.l10n.bulkImportSelectTeam,
              prefixIcon: const Icon(Icons.groups_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            items: _teamDropdownOptions.map((t) {
              final label = t == _defaultTeamOption
                  ? context.l10n.bulkImportSelectTeam
                  : (t == _customTeamOption ? context.l10n.bulkImportCustomTeamName : t);
              return DropdownMenuItem(value: t, child: Text(label));
            }).toList(),
            onChanged: (val) {
              if (val != null) _selectTeam(val);
            },
          ),
          const SizedBox(height: 12),

          // Takım / Tim Adı TextField
          TextField(
            key: const Key('bulk-edit-team'),
            controller: _teamController,
            onChanged: (_) => setState(() => _teamWasEdited = true),
            decoration: InputDecoration(
              labelText: context.l10n.bulkImportCustomTeamName,
              prefixIcon: const Icon(Icons.edit_note_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            key: const Key('bulk-edit-time'),
            controller: _timeController,
            decoration: InputDecoration(
              labelText: context.l10n.bulkImportBlockTimeRange,
              hintText: context.l10n.bulkImportTimeRangeSampleHint,
              prefixIcon: const Icon(Icons.schedule_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final initialDate = _selectedDate ?? DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null && mounted) {
                setState(() => _selectedDate = picked);
              }
            },
            icon: const Icon(Icons.calendar_today_rounded),
            label: Text(
              selectedDate == null
                  ? context.l10n.bulkImportSelectDate
                  : '${selectedDate.day.toString().padLeft(2, '0')}.'
                      '${selectedDate.month.toString().padLeft(2, '0')}.'
                      '${selectedDate.year}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),

          FilledButton.icon(
            key: const Key('bulk-edit-save'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: canSave
                ? () {
                    final activity = _activityController.text.trim();
                    final team = _teamController.text.trim();
                    final time = _timeController.text.trim();
                    final date = _selectedDate!;
                    Navigator.pop(
                      context,
                      widget.block.copyWith(
                        parsedTimName: team,
                        taskTeamId: !_teamWasEdited
                            ? widget.block.taskTeamId
                            : widget.availableSquads
                                    .where((squad) =>
                                        BulkImportLearningService.normalizeTeam(
                                            squad.timAdi) ==
                                        BulkImportLearningService.normalizeTeam(
                                            team))
                                    .singleOrNull
                                    ?.id ??
                                (BulkImportLearningService.normalizeTeam(
                                            team) ==
                                        BulkImportLearningService.normalizeTeam(
                                            widget.block.parsedTimName)
                                    ? widget.block.taskTeamId
                                    : null),
                        parsedActivityType: activity,
                        parsedDate:
                            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                        parsedTimeRange: time.isEmpty ? null : time,
                        clearParsedTimeRange: time.isEmpty,
                        personnelList: widget.block.personnelList
                            .map((person) => person.copyWith(
                                    sourceTimeRanges: {
                                  for (final range in person.sourceTimeRanges)
                                    if (range != widget.block.parsedTimeRange)
                                      range,
                                  if (time.isNotEmpty) time,
                                }.toList()))
                            .toList(),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.check_rounded),
            label: Text(context.l10n.bulkImportApplyChanges),
          ),
        ],
      ),
    );
  }
}
