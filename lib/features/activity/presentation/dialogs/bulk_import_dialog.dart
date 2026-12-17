import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/activity/data/activity_repository.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_issue_sync.dart';
import 'package:personelapp2/features/activity/domain/bulk_import_learning_service.dart';
import 'package:personelapp2/features/activity/domain/heybet_shift.dart';
import 'package:personelapp2/features/activity/domain/models/parsed_activity_block.dart';
import 'package:personelapp2/features/activity/domain/parser/bulk_text_parser.dart';
import 'package:personelapp2/features/activity/domain/parser/personnel_fuzzy_matcher.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_authority_loader.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_confirm_section.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_dialog_shell.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_focus_state.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_input_section.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_preview_section.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_problem_wizard.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_result_sheet.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_save_handler.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/edit_activity_block_dialog.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/import_date_consent.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/learned_aliases_dialog.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/staged_bulk_import.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/staged_task_team_confirmation.dart';
import 'package:personelapp2/features/activity/presentation/widgets/personnel_picker_sheet.dart';
import 'package:personelapp2/features/activity/services/bulk_import_preferences.dart';

export 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/smart_save_bar.dart'
    show BulkImportSaveButton;

part 'bulk_import_dialog_actions.dart';

typedef _BulkPreviewFilter = BulkPreviewFilter;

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
  final FocusNode _textFocusNode = FocusNode(debugLabel: 'bulkImportSourceText');
  final ScrollController _previewScrollController = ScrollController();
  final _staged = StagedBulkImport();
  final _focus = BulkImportFocusState();
  StreamSubscription<dynamic>? _authoritySubscription;
  Object? _authorityKey;
  bool _personnelPickerOpen = false;
  List<ParsedActivityBlock> _parsedBlocks = [];
  List<BulkParseIssue> _parseIssues = [];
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
  int _currentStep = 0;

  // Bridge setters/maps for bulk_import_dialog_actions.dart part file.
  set _previewFilter(_BulkPreviewFilter v) => _focus.previewFilter = v;
  set _parseIssuesExpanded(bool v) => _focus.parseIssuesExpanded = v;
  set _activeIssueFocusIndex(int v) => _focus.activeIssueFocusIndex = v;
  set _focusedIssue(BulkIssueFocus? v) => _focus.focusedIssue = v;
  Map<int, GlobalKey> get _cardKeys => _focus.cardKeys;
  Map<String, GlobalKey> get _personKeys => _focus.personKeys;

  List<ProblemLocation> _getProblemLocations() =>
      BulkImportProblemWizard.getProblemLocations(
        blocks: _parsedBlocks,
        duplicates: _duplicateAssignments(),
        l10n: mounted ? context.l10n : null,
      );

  void _focusProblemByResolver(int Function(int length) resolveIndex) {
    final locs = _getProblemLocations();
    if (locs.isEmpty) {
      if (_parseIssues.isNotEmpty) return _openSourceText();
      return setState(_focus.clearFocusAndExpandIssues);
    }
    late final ProblemLocation target;
    setState(() => target = _focus.focusAt(locs, resolveIndex(locs.length)));
    BulkImportProblemWizard.scrollToProblemLocation(
      blockIndex: target.blockIndex,
      personIndex: target.personIndex,
      scrollController: _previewScrollController,
      cardKeys: _focus.cardKeys,
      personKeys: _focus.personKeys,
      blocks: _parsedBlocks,
      duplicates: _duplicateAssignments(),
      filterIsProblems: _focus.isProblemsFilter,
    );
  }

  @override
  void initState() {
    super.initState();
    final initialText = widget.initialText?.trim();
    if (initialText != null && initialText.isNotEmpty) {
      _textController.text = initialText;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => mounted ? unawaited(_processText()) : null);
    }
    unawaited(_loadPersonnel());
    _authoritySubscription = widget.database.tableUpdates().listen((_) {
      _closePersonnelPicker();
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
    final focus = _focus.focusedIssue;
    final focusedBlock = focus != null && focus.blockIndex < _parsedBlocks.length
        ? _parsedBlocks[focus.blockIndex]
        : null;
    final pIdx = focus?.personIndex;
    final focusedPersonOrder = focusedBlock != null &&
            pIdx != null &&
            pIdx < focusedBlock.personnelList.length
        ? focusedBlock.personnelList[pIdx].stableOrder
        : null;
    setState(() {
      callback();
      _syncParseIssuesWithBlocks();
      _focus.syncAfterMutation(
        blocks: _parsedBlocks,
        locations: _getProblemLocations(),
        blockIdentity: focusedBlock?.identity,
        personOrder: focusedPersonOrder,
      );
    });
  }

  void _syncParseIssuesWithBlocks() => _parseIssues = syncBulkImportParseIssues(
        sourceParseIssues: _sourceParseIssues,
        blocks: _parsedBlocks,
        l10n: context.l10n,
      );

  void _setPreviewFilter(BulkPreviewFilter filter) {
    setState(() => _focus.setFilter(filter, issues: _parseIssues));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _previewScrollController.hasClients) {
        _previewScrollController.animateTo(0,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _loadPersonnel() async {
    final actor = ref.read(userSessionProvider);
    final scope = await loadBulkImportAuthorityScope(widget.database, actor);
    if (actor != ref.read(userSessionProvider) || !mounted) return;
    if ((_authorityKey != null && _authorityKey != scope.authorityKey) ||
        scope.hasRevokedMatchedPersonnel(_parsedBlocks)) {
      _closePersonnelPicker();
      _parsedBlocks.clear();
      _staged.people.clear();
      _currentStep = 0;
    }
    _authorityKey = scope.authorityKey;
    setState(() {
      _allPersonnel = scope.personnel;
      _allSquads = scope.squads;
    });
  }

  Future<void> _loadPreferences() async {
    final keepAuditText = await _preferences.loadKeepAuditText();
    if (mounted && !_keepAuditTextChanged) {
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

  void _openSourceText() => setState(() {
        _currentStep = 0;
        _focus.resetFocus();
      });

  void _proceedToConfirmation() {
    if (_canProceedToSave && !_isSaving) setState(() => _currentStep = 2);
  }

  bool get _canProceedToSave =>
      _parsedBlocks.isNotEmpty &&
      !_getProblemLocations().any((loc) => loc.isCritical) &&
      _unresolvedPersonnelCount == 0 &&
      !_parsedBlocks.any((b) => b.personnelList.isEmpty) &&
      !_parseIssues.any((i) => i.isBlocking);

  bool get _hasReviewableSuggestions => _parsedBlocks
      .expand((b) => b.personnelList)
      .any((p) => p.hasWarning && p.isMatched && p.matchedPersonnelId != null);

  Future<void> _confirmPersonnelSuggestion(int blockIdx, int personIdx) async {
    final next =
        confirmBulkImportPersonnelSuggestion(_parsedBlocks, blockIdx, personIdx);
    if (next != null) _updateState(() => _parsedBlocks = next);
  }

  void _closePersonnelPicker() {
    if (!_personnelPickerOpen || !mounted) return;
    _personnelPickerOpen = false; Navigator.pop(context);
  }
  void _resetForSessionChange() {
    _closePersonnelPicker();
    setState(() {
      _parsedBlocks.clear(); _allPersonnel.clear(); _allSquads.clear();
      _staged.people.clear(); _currentStep = 0;
    });
    unawaited(_loadPersonnel());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(userSessionProvider, (prev, next) {
      if (prev != next) _resetForSessionChange();
    });

    return BulkImportDialogShell(
      isSaving: _isSaving,
      currentStep: _currentStep,
      isImageImport: widget.isImageImport,
      hasBlocks: _parsedBlocks.isNotEmpty,
      canProceedToSave: _canProceedToSave,
      onStepBack: () => _updateState(() => _currentStep--),
      onOpenMemory: () => LearnedAliasesDialog.show(context, widget.database),
      onClose: () => Navigator.pop(context),
      onStepTapped: (step) {
        if (step <= _currentStep ||
            (step == 1 && _parsedBlocks.isNotEmpty) ||
            (step == 2 && _canProceedToSave)) {
          setState(() => _currentStep = step);
        }
      },
      inputBuilder: ({required isMobile, required isKeyboardVisible}) =>
          BulkImportInputSection(
        textController: _textController,
        textFocusNode: _textFocusNode,
        keepAuditText: _keepAuditText,
        onKeepAuditTextChanged: _setKeepAuditText,
        isMobile: isMobile,
        isKeyboardVisible: isKeyboardVisible,
        isParsing: _isParsing,
        onProcessText: _processText,
      ),
      previewBuilder: ({required isMobile}) {
        final locs = _getProblemLocations();
        return BulkImportPreviewSection(
          blocks: _parsedBlocks,
          ignoredLineCount: _ignoredLineCount,
          issues: _parseIssues,
          duplicates: _duplicateAssignments(),
          allSquads: _allSquads,
          cardKeys: _focus.cardKeys,
          personKeys: _focus.personKeys,
          scrollController: _previewScrollController,
          isMobile: isMobile,
          previewFilterIsProblems: _focus.isProblemsFilter,
          previewFilterIsReady: _focus.isReadyFilter,
          parseIssuesExpanded: _focus.parseIssuesExpanded,
          activeIssueFocusIndex: _focus.activeIssueFocusIndex,
          focusedIssue: _focus.focusedIssue,
          unresolvedPersonnelCount: _unresolvedPersonnelCount,
          isSaving: _isSaving,
          problemLocations: locs,
          onClearAll: _confirmClearAll,
          onToggleParseIssues: () => setState(
              () => _focus.parseIssuesExpanded = !_focus.parseIssuesExpanded),
          onStartWizard: locs.isEmpty && _parseIssues.isEmpty
              ? null
              : () => _focusProblemByResolver(_focus.resolveCurrentIndex),
          onFocusPrevious: () =>
              _focusProblemByResolver(_focus.resolvePreviousIndex),
          onFocusNext: () => _focusProblemByResolver(_focus.resolveNextIndex),
          onShowAll: () => _setPreviewFilter(BulkPreviewFilter.all),
          onShowProblems: () => _setPreviewFilter(BulkPreviewFilter.problems),
          onShowReady: () => _setPreviewFilter(BulkPreviewFilter.ready),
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
      },
      confirmBuilder: ({required isMobile}) => BulkImportConfirmSection(
        blocks: _parsedBlocks,
        issues: _parseIssues,
        unresolvedPersonnelCount: _unresolvedPersonnelCount,
        isSaving: _isSaving,
        isMobile: isMobile,
        targetActivityName: widget.targetActivity?.faaliyetAdi,
        isImageImport: widget.isImageImport,
        targetActivityDate: widget.targetActivity?.tarih,
        onSave: _saveAllToFaaliyet,
        onReturnToPreview: () => setState(() => _currentStep = 1),
      ),
    );
  }
}
