import 'package:personelapp2/features/activity/domain/heybet_shift.dart';
import 'dart:async';
import 'bulk_import/staged_bulk_import.dart';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'bulk_import/staged_task_team_confirmation.dart';
import 'bulk_import/import_date_consent.dart';
import 'bulk_import/bulk_import_result_sheet.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/activity/domain/parser/personnel_fuzzy_matcher.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_confirm_section.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_header_banner.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_input_section.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_preview_section.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_problem_wizard.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_save_handler.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_stepper.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/edit_activity_block_dialog.dart';
import 'package:personelapp2/features/activity/presentation/widgets/personnel_picker_sheet.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/learned_aliases_dialog.dart';
import 'package:personelapp2/features/activity/services/bulk_import_preferences.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';

export 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/smart_save_bar.dart'
    show BulkImportSaveButton;

part 'bulk_import_dialog_actions.dart';

enum _BulkPreviewFilter { problems, all, ready }

class BulkImportDialog extends ConsumerStatefulWidget {
  const BulkImportDialog({
    required this.database,
    required this.activityRepository,
    this.initialText,
    this.isImageImport = false,
    this.targetActivity,
    super.key,
  });
  final AppDatabase database;
  final ActivityRepository activityRepository;
  final String? initialText;
  final bool isImageImport;
  final GunlukFaaliyetTableData? targetActivity;

  @override
  ConsumerState<BulkImportDialog> createState() => _BulkImportDialogState();
}

class _BulkImportDialogState extends ConsumerState<BulkImportDialog> {
  static const _preferences = BulkImportPreferences();
  final TextEditingController _textController = TextEditingController();
  final FocusNode _textFocusNode =
      FocusNode(debugLabel: 'bulkImportSourceText');
  final _staged = StagedBulkImport();
  StreamSubscription<dynamic>? _authoritySubscription;
  Object? _authorityKey;
  bool _personnelPickerOpen = false;
  List<ParsedActivityBlock> _parsedBlocks = [];
  List<BulkParseIssue> _parseIssues = [];
  // Preserve source rows that never became editable card fields until reparse.
  List<BulkParseIssue> _sourceParseIssues = [];
  List<PersonelTableData> _allPersonnel = [];
  List<TimTableData> _allSquads = [];
  bool _isParsing = false;
  bool _isSaving = false;
  bool _saveInProgress = false;
  int _deduplicatedPersonnelCount = 0;
  int _ignoredLineCount = 0;
  bool _keepAuditText = false;
  bool _keepAuditTextChanged = false;
  bool _parseIssuesExpanded = false;
  _BulkPreviewFilter _previewFilter = _BulkPreviewFilter.all;
  final ScrollController _previewScrollController = ScrollController();
  int _currentStep = 0; // 0: paste, 1: preview, 2: confirm
  int _activeIssueFocusIndex = -1;
  BulkIssueFocus? _focusedIssue;
  final _cardKeys = <int, GlobalKey>{};
  final _personKeys = <String, GlobalKey>{};

  List<ProblemLocation> _getProblemLocations() {
    return BulkImportProblemWizard.getProblemLocations(
      blocks: _parsedBlocks,
      duplicates: _duplicateAssignments(),
      l10n: mounted ? context.l10n : null,
    );
  }

  void _focusProblemAtIndex(List<ProblemLocation> locs, int index) {
    final target = locs[index];
    setState(() {
      _cardKeys.clear();
      _personKeys.clear();
      _previewFilter = _BulkPreviewFilter.problems;
      _parseIssuesExpanded = true;
      _activeIssueFocusIndex = index;
      _focusedIssue = target.toFocus();
    });
    _scrollToProblemLocation(target.blockIndex, target.personIndex);
  }

  void _focusCurrentProblem() {
    final locs = _getProblemLocations();
    if (locs.isEmpty) {
      if (_parseIssues.isNotEmpty) {
        _openSourceText();
        return;
      }
      setState(() {
        _activeIssueFocusIndex = -1;
        _focusedIssue = null;
        _parseIssuesExpanded = true;
      });
      return;
    }
    final index =
        _activeIssueFocusIndex < 0 ? 0 : _activeIssueFocusIndex % locs.length;
    _focusProblemAtIndex(locs, index);
  }

  void _focusNextProblem() {
    final locs = _getProblemLocations();
    if (locs.isEmpty) {
      if (_parseIssues.isNotEmpty) {
        _openSourceText();
        return;
      }
      setState(() {
        _activeIssueFocusIndex = -1;
        _focusedIssue = null;
        _parseIssuesExpanded = true;
      });
      return;
    }
    final index =
        _activeIssueFocusIndex < 0 || _activeIssueFocusIndex >= locs.length
            ? 0
            : (_activeIssueFocusIndex + 1) % locs.length;
    _focusProblemAtIndex(locs, index);
  }

  void _focusPreviousProblem() {
    final locs = _getProblemLocations();
    if (locs.isEmpty) {
      if (_parseIssues.isNotEmpty) {
        _openSourceText();
        return;
      }
      setState(() {
        _activeIssueFocusIndex = -1;
        _focusedIssue = null;
        _parseIssuesExpanded = true;
      });
      return;
    }
    final index =
        _activeIssueFocusIndex < 0 || _activeIssueFocusIndex >= locs.length
            ? locs.length - 1
            : (_activeIssueFocusIndex - 1 + locs.length) % locs.length;
    _focusProblemAtIndex(locs, index);
  }

  void _scrollToProblemLocation(int blockIndex, [int? personIndex]) {
    BulkImportProblemWizard.scrollToProblemLocation(
      blockIndex: blockIndex,
      personIndex: personIndex,
      scrollController: _previewScrollController,
      cardKeys: _cardKeys,
      personKeys: _personKeys,
      blocks: _parsedBlocks,
      duplicates: _duplicateAssignments(),
      filterIsProblems: _previewFilter == _BulkPreviewFilter.problems,
    );
  }

  @override
  void initState() {
    super.initState();
    final initialText = widget.initialText?.trim();
    if (initialText != null && initialText.isNotEmpty) {
      _textController.text = initialText;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_processText());
      });
    }
    unawaited(_loadPersonnel());
    _authoritySubscription = widget.database.tableUpdates().listen((_) {
      if (_personnelPickerOpen && mounted) Navigator.pop(context);
      if (mounted) unawaited(_loadPersonnel());
    });
    unawaited(_loadPreferences());
  }

  @override
  void dispose() {
    unawaited(_authoritySubscription?.cancel());
    _textController.dispose();
    _textFocusNode.dispose();
    _previewScrollController.dispose();
    super.dispose();
  }

  void _updateState(VoidCallback callback) {
    final focus = _focusedIssue;
    final focusedBlock =
        focus != null && focus.blockIndex < _parsedBlocks.length
            ? _parsedBlocks[focus.blockIndex]
            : null;
    final personIndex = focus?.personIndex;
    final focusedPersonOrder = focusedBlock != null &&
            personIndex != null &&
            personIndex < focusedBlock.personnelList.length
        ? focusedBlock.personnelList[personIndex].stableOrder
        : null;
    setState(() {
      callback();
      _syncParseIssuesWithBlocks();
      _syncIssueFocus(focusedBlock?.identity, focusedPersonOrder);
    });
  }

  void _syncIssueFocus(Object? blockIdentity, int? personOrder) {
    final focus = _focusedIssue;
    if (focus == null) return;
    final locations = _getProblemLocations();
    final index = locations.indexWhere((location) {
      final block = _parsedBlocks[location.blockIndex];
      if (!identical(block.identity, blockIdentity)) return false;
      if (focus.isCard) return location.personIndex == null;
      final personIndex = location.personIndex;
      return personIndex != null &&
          block.personnelList[personIndex].stableOrder == personOrder;
    });
    if (index < 0) {
      _focusedIssue = null;
      _activeIssueFocusIndex = -1;
      if (locations.isEmpty && _previewFilter == _BulkPreviewFilter.problems) {
        _previewFilter = _BulkPreviewFilter.all;
      }
      return;
    }
    final location = locations[index];
    _activeIssueFocusIndex = index;
    if (focus.blockIndex != location.blockIndex ||
        focus.personIndex != location.personIndex ||
        focus.isCritical != location.isCritical) {
      _focusedIssue = location.toFocus();
    }
  }

  void _syncParseIssuesWithBlocks() {
    final newIssues = _sourceParseIssues.where((issue) {
      if (issue.code == 'no_blocks' || issue.code == 'empty_input') {
        return _parsedBlocks.isEmpty;
      }
      if (issue.code == 'unknown_rank') {
        // An identified personnel record supplies the missing/unknown rank.
        return !_parsedBlocks.any(
          (block) => block.personnelList.any(
            (person) =>
                person.sourceLineNumber == issue.lineNumber &&
                person.isMatched &&
                (person.matchedRutbe?.trim().isNotEmpty ?? false),
          ),
        );
      }
      return true;
    }).toList();

    for (var i = 0; i < _parsedBlocks.length; i++) {
      final block = _parsedBlocks[i];
      final blockNum = i + 1;

      if (block.personnelList.isEmpty) {
        newIssues.add(
          BulkParseIssue(
            lineNumber: i + 1,
            rawLine: block.rawTitle,
            code: 'empty_block',
            message: context.l10n.bulkImportIssueEmptyBlock(blockNum),
            severity: BulkParseIssueSeverity.error,
          ),
        );
      }

      if (block.parsedDate.trim().isEmpty) {
        newIssues.add(
          BulkParseIssue(
            lineNumber: i + 1,
            rawLine: block.rawTitle,
            code: 'missing_date',
            message: context.l10n.bulkImportIssueMissingDate(blockNum),
            severity: BulkParseIssueSeverity.error,
          ),
        );
      }

      if (block.parsedTimName.trim().isEmpty) {
        newIssues.add(
          BulkParseIssue(
            lineNumber: i + 1,
            rawLine: block.rawTitle,
            code: 'unknown_team',
            message: context.l10n.bulkImportIssueUnknownTeam(blockNum),
            severity: BulkParseIssueSeverity.warning,
          ),
        );
      }

      if (block.parsedActivityType.trim().isEmpty) {
        newIssues.add(
          BulkParseIssue(
            lineNumber: i + 1,
            rawLine: block.rawTitle,
            code: 'unknown_activity',
            message: context.l10n.bulkImportIssueUnknownActivity(blockNum),
            severity: BulkParseIssueSeverity.warning,
          ),
        );
      }

      for (var pIdx = 0; pIdx < block.personnelList.length; pIdx++) {
        final p = block.personnelList[pIdx];
        if (!p.isMatched) {
          newIssues.add(
            BulkParseIssue(
              lineNumber: p.sourceLineNumber ?? (i + 1),
              rawLine: '${p.rawRank} ${p.rawName}',
              code: 'unmatched_personnel',
              message: context.l10n.bulkImportIssueUnmatchedPersonnel(
                p.rawRank,
                p.rawName,
              ),
              severity: BulkParseIssueSeverity.error,
            ),
          );
        }
      }
    }

    _parseIssues = newIssues;
  }

  void _setPreviewFilter(_BulkPreviewFilter filter) {
    setState(() {
      _cardKeys.clear();
      _personKeys.clear();
      _previewFilter = filter;
      _focusedIssue = null;
      _activeIssueFocusIndex = -1;
      if (filter == _BulkPreviewFilter.problems &&
          _parseIssues.any((issue) => issue.isBlocking)) {
        _parseIssuesExpanded = true;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_previewScrollController.hasClients) return;
      _previewScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _loadPersonnel() async {
    final actor = ref.read(userSessionProvider);
    var canRead = actor != null;
    if (actor?.isAdmin == true) {
      try {
        await StagedBulkImport.requireActor(widget.database, actor);
      } on StateError {
        canRead = false;
      }
    }
    final teamId =
        await StagedBulkImport.authorizedTeam(widget.database, actor);
    final list = await (widget.database.select(widget.database.personelTable)
          ..where((p) => p.aktif.equals(true))
          ..where((p) => p.isDemo.equals(false)))
        .get();
    final squads = await widget.database.select(widget.database.timTable).get();
    if (actor != ref.read(userSessionProvider)) return;
    if (!mounted) return;
    final authorizedPersonnel = list
        .where((p) =>
            canRead &&
            actor != null &&
            (actor.isAdmin || (teamId != null && p.timId == teamId)))
        .toList();
    final authorizedIds = authorizedPersonnel.map((p) => p.id).toSet();
    final hasRevokedPerson = _parsedBlocks.expand((b) => b.personnelList).any(
        (p) =>
            p.matchedPersonnelId != null &&
            p.matchedPersonnelId! > 0 &&
            !authorizedIds.contains(p.matchedPersonnelId));
    final key = (actor, teamId, canRead);
    if ((_authorityKey != null && _authorityKey != key) || hasRevokedPerson) {
      if (_personnelPickerOpen) Navigator.pop(context);
      _parsedBlocks.clear();
      _staged.people.clear();
      _currentStep = 0;
    }
    _authorityKey = key;
    setState(() {
      _allPersonnel = authorizedPersonnel;
      _allSquads = squads
          .where((t) =>
              canRead && actor != null && (actor.isAdmin || t.id == teamId))
          .toList();
    });
  }

  Future<void> _loadPreferences() async {
    final keepAuditText = await _preferences.loadKeepAuditText();
    if (!mounted) return;
    if (!_keepAuditTextChanged) {
      setState(() => _keepAuditText = keepAuditText);
    }
  }

  void _setKeepAuditText(bool value) {
    setState(() {
      _keepAuditText = value;
      _keepAuditTextChanged = true;
    });
    unawaited(_preferences.saveKeepAuditText(value));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(userSessionProvider, (previous, next) {
      if (previous == next) return;
      if (_personnelPickerOpen) Navigator.pop(context);
      setState(() {
        _parsedBlocks.clear();
        _allPersonnel.clear();
        _allSquads.clear();
        _staged.people.clear();
        _currentStep = 0;
      });
      unawaited(_loadPersonnel());
    });
    final mediaQuery = MediaQuery.of(context);
    final isKeyboardVisible = mediaQuery.viewInsets.bottom > 0;

    return PopScope(
      canPop: !_isSaving && _currentStep == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_isSaving && _currentStep > 0) {
          _updateState(() => _currentStep--);
        }
      },
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;
            final borderRadius = isMobile ? 0.0 : 20.0;
            return Dialog(
              insetPadding: isMobile
                  ? EdgeInsets.zero
                  : EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: isKeyboardVisible ? 8 : 32,
                    ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isMobile ? mediaQuery.size.width : 1180,
                    maxHeight: isMobile
                        ? mediaQuery.size.height
                        : mediaQuery.size.height * 0.9,
                  ),
                  child: SizedBox(
                    width: isMobile
                        ? mediaQuery.size.width
                        : constraints.maxWidth * 0.85,
                    height: isMobile ? mediaQuery.size.height : double.infinity,
                    child: SafeArea(
                      top: isMobile,
                      bottom: isMobile,
                      child: ColoredBox(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: TurkishFlagWatermarkBackground(
                          child: Column(
                            children: [
                              BulkImportHeaderBanner(
                                isKeyboardVisible: isKeyboardVisible,
                                isImageImport: widget.isImageImport,
                                onOpenMemory: () => LearnedAliasesDialog.show(
                                  context,
                                  widget.database,
                                ),
                                onBack: _isSaving
                                    ? null
                                    : () {
                                        if (_currentStep == 0) {
                                          Navigator.pop(context);
                                        } else {
                                          setState(() => _currentStep--);
                                        }
                                      },
                                onClose: _isSaving
                                    ? null
                                    : () => Navigator.pop(context),
                              ),
                              BulkImportStepper(
                                currentStep: _currentStep,
                                hasBlocks: _parsedBlocks.isNotEmpty,
                                canProceedToSave: _canProceedToSave,
                                onStepTapped: (int step) {
                                  if (step <= _currentStep ||
                                      (step == 1 && _parsedBlocks.isNotEmpty) ||
                                      (step == 2 && _canProceedToSave)) {
                                    setState(() => _currentStep = step);
                                  }
                                },
                              ),
                              Expanded(
                                child: isMobile
                                    ? _buildMobileBody(isKeyboardVisible)
                                    : _buildDesktopBody(isKeyboardVisible),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMobileBody(bool isKeyboardVisible) {
    return switch (_currentStep) {
      0 => _buildInputSection(
          isMobile: true,
          isKeyboardVisible: isKeyboardVisible,
        ),
      1 => _buildPreviewSection(isMobile: true),
      _ => _buildConfirmStep(isMobile: true),
    };
  }

  Widget _buildDesktopBody(bool isKeyboardVisible) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_currentStep == 0)
            Expanded(
              flex: 4,
              child: _buildInputSection(
                isMobile: false,
                isKeyboardVisible: isKeyboardVisible,
              ),
            ),
          if (_currentStep == 0) ...[
            const SizedBox(width: 20),
            const VerticalDivider(width: 1),
            const SizedBox(width: 20),
          ],
          Expanded(
            flex: _currentStep == 0 ? 6 : 10,
            child: _currentStep == 2
                ? _buildConfirmStep(isMobile: false)
                : _buildPreviewSection(isMobile: false),
          ),
        ],
      ),
    );
  }

  void _openSourceText() {
    setState(() {
      _currentStep = 0;
      _focusedIssue = null;
      _activeIssueFocusIndex = -1;
    });
  }

  void _proceedToConfirmation() {
    if (!_canProceedToSave || _isSaving) return;
    setState(() => _currentStep = 2);
  }

  bool get _canProceedToSave {
    if (_parsedBlocks.isEmpty) return false;
    final problemLocs = _getProblemLocations();
    final hasCritical = problemLocs.any((loc) => loc.isCritical);
    final hasUnresolvedPersonnel = _unresolvedPersonnelCount > 0;
    final hasEmptyBlocks = _parsedBlocks.any((b) => b.personnelList.isEmpty);
    final hasBlockingParseIssues = _parseIssues.any((i) => i.isBlocking);
    return !hasCritical &&
        !hasUnresolvedPersonnel &&
        !hasEmptyBlocks &&
        !hasBlockingParseIssues;
  }

  bool get _hasReviewableSuggestions => _parsedBlocks
      .expand((b) => b.personnelList)
      .any((p) => p.hasWarning && p.isMatched && p.matchedPersonnelId != null);

  Future<void> _confirmPersonnelSuggestion(
    int blockIndex,
    int personIndex,
  ) async {
    final currentBlock = _parsedBlocks[blockIndex];
    final item = currentBlock.personnelList[personIndex];
    if (!item.isMatched || item.matchedPersonnelId == null) return;

    _updateState(() {
      final updatedList = List<ParsedPersonnelItem>.from(
        currentBlock.personnelList,
      );
      updatedList[personIndex] = updatedList[personIndex].copyWith(
        matchConfidence: 1.0,
        teamMismatch: false,
        reviewConfirmed: true,
      );
      _parsedBlocks[blockIndex] = currentBlock.copyWith(
        personnelList: updatedList,
      );
    });
  }

  Widget _buildPreviewSection({required bool isMobile}) {
    final duplicates = _duplicateAssignments();
    final problemLocs = _getProblemLocations();
    return BulkImportPreviewSection(
      blocks: _parsedBlocks,
      ignoredLineCount: _ignoredLineCount,
      issues: _parseIssues,
      duplicates: duplicates,
      allSquads: _allSquads,
      cardKeys: _cardKeys,
      personKeys: _personKeys,
      scrollController: _previewScrollController,
      isMobile: isMobile,
      previewFilterIsProblems: _previewFilter == _BulkPreviewFilter.problems,
      previewFilterIsReady: _previewFilter == _BulkPreviewFilter.ready,
      parseIssuesExpanded: _parseIssuesExpanded,
      activeIssueFocusIndex: _activeIssueFocusIndex,
      focusedIssue: _focusedIssue,
      unresolvedPersonnelCount: _unresolvedPersonnelCount,
      isSaving: _isSaving,
      problemLocations: problemLocs,
      onClearAll: _confirmClearAll,
      onToggleParseIssues: () =>
          setState(() => _parseIssuesExpanded = !_parseIssuesExpanded),
      onStartWizard: problemLocs.isEmpty && _parseIssues.isEmpty
          ? null
          : _focusCurrentProblem,
      onFocusPrevious: _focusPreviousProblem,
      onFocusNext: _focusNextProblem,
      onShowAll: () => _setPreviewFilter(_BulkPreviewFilter.all),
      onShowProblems: () => _setPreviewFilter(_BulkPreviewFilter.problems),
      onShowReady: () => _setPreviewFilter(_BulkPreviewFilter.ready),
      onEditBlock: _editBlock,
      onRemoveBlock: _removeBlock,
      onSelectPersonnel: _selectPersonnel,
      onRemovePerson: _removePerson,
      onConfirmPersonnelSuggestion: _confirmPersonnelSuggestion,
      onAddNewPersonnel: _quickAddNewPersonnelToTim,
      onConfirmAllSuggestions:
          _hasReviewableSuggestions ? _confirmAllSuggestions : null,
      onSave: _proceedToConfirmation,
    );
  }

  Widget _buildConfirmStep({required bool isMobile}) {
    return BulkImportConfirmSection(
      blocks: _parsedBlocks,
      issues: _parseIssues,
      unresolvedPersonnelCount: _unresolvedPersonnelCount,
      isSaving: _isSaving,
      isMobile: isMobile,
      targetActivityName: widget.targetActivity?.faaliyetAdi,
      isImageImport: widget.isImageImport,
      targetActivityDate: widget.targetActivity?.tarih,
      onSave: _saveAllToFaaliyet,
      onReturnToPreview: () {
        // Back-navigation must not activate the next issue implicitly.
        setState(() => _currentStep = 1);
      },
    );
  }

  Widget _buildInputSection({
    required bool isMobile,
    required bool isKeyboardVisible,
  }) {
    return BulkImportInputSection(
      textController: _textController,
      textFocusNode: _textFocusNode,
      keepAuditText: _keepAuditText,
      onKeepAuditTextChanged: _setKeepAuditText,
      isMobile: isMobile,
      isKeyboardVisible: isKeyboardVisible,
      isParsing: _isParsing,
      onProcessText: _processText,
    );
  }
}
