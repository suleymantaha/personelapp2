part of 'bulk_text_parser.dart';

BulkParseResult _parseBulkText(
  String rawText, {
  String? defaultDate,
}) {
  final issues = <BulkParseIssue>[];
  final blocks = <ParsedActivityBlock>[];
  final personnel = <ParsedPersonnelItem>[];
  final declaredTotals = <BulkDeclaredTotal>[];
  var ignoredLineCount = 0;

  final l10n = lookupAppLocalizations(const Locale('tr'));

  if (rawText.trim().isEmpty) {
    issues.add(BulkParseIssue(
      lineNumber: 0,
      rawLine: '',
      code: 'empty_input',
      message: l10n.bulkParseEmptyInput,
      severity: BulkParseIssueSeverity.error,
    ));
    return BulkParseResult(blocks: blocks, issues: issues);
  }

  String? currentTeam;
  String? currentDate = _validateDefaultDate(defaultDate);
  String? currentActivity;
  var currentActivityKnown = false;
  String? currentTimeRange;
  var currentTitle = '';
  var currentHeaderLine = 0;
  var currentHeaderRawLine = '';
  var nextIndex = 1;

  void addIssue({
    required int line,
    required String raw,
    required String code,
    required String message,
    required BulkParseIssueSeverity severity,
  }) {
    issues.add(BulkParseIssue(
      lineNumber: line,
      rawLine: raw,
      code: code,
      message: message,
      severity: severity,
    ));
  }

  void flushBlock() {
    if (personnel.isEmpty) return;
    final line = currentHeaderLine == 0 ? 1 : currentHeaderLine;
    final raw = currentHeaderRawLine;
    if (currentDate == null) {
      addIssue(
        line: line,
        raw: raw,
        code: 'missing_date',
        message: l10n.bulkParseMissingDate,
        severity: BulkParseIssueSeverity.error,
      );
    }
    if (currentTeam == null) {
      addIssue(
        line: line,
        raw: raw,
        code: 'unknown_team',
        message: l10n.bulkParseUnknownTeam,
        severity: BulkParseIssueSeverity.warning,
      );
    }
    if (!currentActivityKnown) {
      addIssue(
        line: line,
        raw: raw,
        code: 'unknown_activity',
        message: l10n.bulkParseUnknownActivity,
        severity: BulkParseIssueSeverity.warning,
      );
    }
    blocks.add(ParsedActivityBlock(
      rawTitle: currentTitle.isEmpty
          ? l10n.bulkImportParsedActivityFallback
          : currentTitle,
      parsedTimName: currentTeam ?? '',
      parsedActivityType: currentActivity ?? '',
      parsedDate: currentDate ?? '',
      parsedTimeRange: currentTimeRange,
      personnelList: List<ParsedPersonnelItem>.unmodifiable(personnel),
    ));
    personnel.clear();
    currentTeam = null;
    currentActivity = null;
    currentActivityKnown = false;
    nextIndex = 1;
  }

  for (final source in _personnelSourceLines(rawText)) {
    final rawLine = source.text;
    final lineNumber = source.lineNumber;
    final subLines = _splitLineIfMultiplePersonnel(rawLine);

    for (final rawSubLine in subLines) {
      var line = _normalizeLine(rawSubLine);
      if (line.isEmpty || _messageMetadataPattern.hasMatch(line)) continue;

      final dateMatch = _extractDateFromLine(line, currentDate);
      final looksLikeHeader = _isHeader(line);

      if (looksLikeHeader) {
        final title = _parseBulkTitle(line, currentDate);
        final newDate = dateMatch ?? currentDate;
        final newTeam = title.timName;
        final headerTimeMatch = _timeRangePattern.firstMatch(line);
        final newTimeRange =
            headerTimeMatch == null ? null : _parseTimeRange(headerTimeMatch);
        if (headerTimeMatch != null && newTimeRange == null) {
          addIssue(
            line: lineNumber,
            raw: rawSubLine,
            code: 'invalid_time',
            message: l10n.bulkParseInvalidTime,
            severity: BulkParseIssueSeverity.error,
          );
        }
        final newActivity = title.activityTypeKnown
            ? _mapBulkActivityTypeToDutyOrLeave(title.activityType)
            : (title.activityType.isNotEmpty ? title.activityType : null);

        // Check if this header line is at the bottom of personnel (bottom-labeled block)
        // or at the top of a new personnel block (top-labeled header).
        if (personnel.isNotEmpty) {
          final isSameBlock = (newDate == currentDate || dateMatch == null) &&
              (newActivity == null ||
                  currentActivity == null ||
                  heybetShift(currentActivity, currentTitle) ==
                      heybetShift(newActivity, line)) &&
              newTeam == currentTeam &&
              (currentActivity == null ||
                  newActivity == null ||
                  currentActivity == newActivity) &&
              (newTimeRange == null ||
                  currentTimeRange == null ||
                  currentTimeRange == newTimeRange);

          if (isSameBlock) {
            currentTeam = newTeam ?? currentTeam;
            currentActivityKnown =
                title.activityTypeKnown || currentActivityKnown;
            currentActivity = newActivity ?? currentActivity;
            currentDate = newDate;
            currentTimeRange = newTimeRange ?? currentTimeRange;
            if (currentTitle.isEmpty) currentTitle = line;
            continue;
          }

          // If current block had NO top header yet, this line is a bottom-labeled header
          // (e.g. "03 Ağustos heybet" after personnel list).
          if (currentTitle.isEmpty &&
              (title.activityTypeKnown ||
                  newTeam != null ||
                  dateMatch != null)) {
            currentTeam = newTeam ?? currentTeam;
            currentActivityKnown =
                title.activityTypeKnown || currentActivityKnown;
            currentActivity = newActivity ?? currentActivity;
            currentDate = newDate;
            currentTitle = line;
            currentTimeRange = newTimeRange ?? currentTimeRange;
            flushBlock();
            currentTitle = '';
            currentTimeRange = null;
            continue;
          }

          // Otherwise, flush current block and start a new block.
          flushBlock();
        }

        currentTitle = line;
        currentHeaderLine = lineNumber;
        currentHeaderRawLine = rawSubLine;
        currentTimeRange = newTimeRange;
        currentTeam = newTeam;
        currentActivityKnown = title.activityTypeKnown;
        currentActivity = newActivity;
        currentDate = newDate;
        continue;
      }

      if (_isDateOnlyLine(line, currentDate)) {
        final parsedDate = _extractDateFromLine(line, currentDate);
        if (parsedDate == null) {
          addIssue(
            line: lineNumber,
            raw: rawSubLine,
            code: 'invalid_date',
            message: l10n.bulkParseInvalidDate,
            severity: BulkParseIssueSeverity.error,
          );
        } else {
          if (personnel.isNotEmpty) {
            if (currentDate == null) {
              currentDate = parsedDate;
              flushBlock();
            } else {
              flushBlock();
              currentDate = parsedDate;
            }
          } else {
            currentDate = parsedDate;
          }
        }
        continue;
      }

      // Free-form lists commonly put the date and a name on the same line,
      // for example "5 Ağustos Hasan Akbaş". Apply the date to the block,
      // then continue parsing only the meaningful remainder as personnel.
      if (dateMatch != null) {
        final previousDate = currentDate;
        currentDate = dateMatch;
        line = _removeDateAndDayWords(line);
        if (line.isEmpty) {
          if (personnel.isNotEmpty &&
              previousDate != null &&
              previousDate != dateMatch) {
            flushBlock();
          }
          continue;
        }
      }

      if (_isShiftOnlyLine(line)) {
        ignoredLineCount++;
        continue;
      }

      line = _stripShiftWordsAtEdges(line);
      if (line.isEmpty) {
        ignoredLineCount++;
        continue;
      }

      final timeMatch = _timeRangePattern.firstMatch(line);
      if (timeMatch != null || _timeLikePattern.hasMatch(line)) {
        ignoredLineCount++;
        final parsedTime =
            timeMatch != null ? _parseTimeRange(timeMatch) : null;
        if (parsedTime == null) {
          addIssue(
            line: lineNumber,
            raw: rawSubLine,
            code: 'invalid_time',
            message: l10n.bulkParseInvalidTime,
            severity: BulkParseIssueSeverity.error,
          );
        } else {
          if (currentTimeRange == null) {
            currentTimeRange = parsedTime;
          } else if (currentTimeRange != parsedTime) {
            currentTimeRange = null;
          }
        }
        continue;
      }

      if (_singleTimePattern.hasMatch(line)) {
        ignoredLineCount++;
        continue;
      }

      if (_summaryPattern.hasMatch(line)) {
        ignoredLineCount++;
        final expected =
            int.tryParse(RegExp(r'\d+').firstMatch(line)?.group(0) ?? '');
        if (expected != null &&
            currentDate != null &&
            currentTeam != null &&
            currentActivity != null) {
          declaredTotals.add(
            BulkDeclaredTotal(
              lineNumber: lineNumber,
              expectedCount: expected,
              date: currentDate,
              teamName: currentTeam!,
              activityType: currentActivity!,
            ),
          );
        }
        continue;
      }

      if (_isCommentOrNoteLine(line)) {
        ignoredLineCount++;
        continue;
      }

      final personnelCandidate = _personnelCandidate(line);
      if (personnelCandidate != null) {
        final content = personnelCandidate.content
            .replaceAll(_fullDayAnnotationPattern, ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (content != personnelCandidate.content) ignoredLineCount++;
        final parsed = _parsePersonnelLine(
          content,
          personnelCandidate.index ?? nextIndex,
          lineNumber,
        );
        if (parsed == null) {
          addIssue(
            line: lineNumber,
            raw: rawSubLine,
            code: 'invalid_personnel',
            message: l10n.bulkParseInvalidPersonnel,
            severity: BulkParseIssueSeverity.error,
          );
        } else {
          personnel.add(parsed.item);
          nextIndex = parsed.item.rawIndex + 1;
          if (!parsed.rankKnown) {
            addIssue(
              line: lineNumber,
              raw: rawSubLine,
              code: 'unknown_rank',
              message: l10n.bulkParseUnknownRank,
              severity: BulkParseIssueSeverity.warning,
            );
          }
        }
        continue;
      }

      if (_looksLikeBrokenPersonnel(line)) {
        addIssue(
          line: lineNumber,
          raw: rawSubLine,
          code: 'invalid_personnel',
          message: l10n.bulkParseInvalidPersonnel,
          severity: BulkParseIssueSeverity.error,
        );
      }
    }
  }

  flushBlock();
  if (blocks.isEmpty &&
      !issues.any((issue) => issue.code == 'invalid_personnel')) {
    addIssue(
      line: 0,
      raw: '',
      code: 'no_blocks',
      message: l10n.bulkParseNoBlocks,
      severity: BulkParseIssueSeverity.error,
    );
  }
  return BulkParseResult(
    blocks: List<ParsedActivityBlock>.unmodifiable(blocks),
    issues: List<BulkParseIssue>.unmodifiable(issues),
    ignoredLineCount: ignoredLineCount,
    declaredTotals: List<BulkDeclaredTotal>.unmodifiable(declaredTotals),
  );
}

/// Parses a plain personnel roster without requiring activity, date or team
/// headers. It deliberately reuses the activity importer's line and rank
/// normalization so both paste flows interpret names consistently.
