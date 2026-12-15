part of 'monthly_matrix_screen.dart';

extension _MonthlyMatrixActions on _MonthlyMatrixScreenState {
  String _statusForColor(MatrixDayCell? cell) {
    if (cell == null) return '';
    if (cell.displayCode == 'B') return 'beklemede';
    if (cell.displayCode == 'X') return 'GÖREVLİ';
    return switch (cell.displayCode) {
      'İZ' => 'İZİN',
      'İST' => 'İSTİRAHAT',
      'RAP' => 'RAPOR',
      'SVK' => 'SEVK',
      _ => '',
    };
  }

  Future<void> _showTeamCalendarModal(
    BuildContext context,
    int? timId,
    String timAdi,
  ) async {
    if (timId == null) return;
    try {
      final session = ref.read(userSessionProvider);
      if (session?.isAdmin != true) {
        final team = session == null
            ? null
            : await ref
                .read(personnelRepositoryProvider)
                .currentCommanderTeam(session.username);
        if (team != timId) return;
      }
      if (!context.mounted) return;
      final repository = ref.read(matrixRepositoryProvider);
      final calendarData = await repository.getTeamMonthlyCalendar(
        timId: timId,
        timAdi: timAdi,
        year: _selectedMonth.year,
        month: _selectedMonth.month,
      );
      if (!context.mounted) return;
      await TeamDutyCalendarModal.show(
        context,
        calendarData: calendarData,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${context.l10n.commonError}: $e')),
        );
      }
    }
  }

  Future<void> _showCellDetails(
    BuildContext context,
    PersonelTableData person,
    int day,
    MatrixDayCell? cell, {
    Map<int, MatrixDayCell> statusByDay = const {},
  }) {
    final date = DateTime(_selectedMonth.year, _selectedMonth.month, day);
    final storedSession = ref.read(userSessionProvider);
    final authorizedTeam = storedSession?.isAdmin == false
        ? ref.read(commanderAuthorityProvider).valueOrNull
        : null;
    final session = storedSession != null && !storedSession.isAdmin
        ? UserSessionState(
            username: storedSession.username,
            role: storedSession.role,
            timId: authorizedTeam,
          )
        : storedSession;
    return MatrixDayManagementSheet.show(
      context,
      person: person,
      date: date,
      cell: cell,
      session: session,
      statusByDay: statusByDay,
    );
  }

  Future<void> _selectMonthYear(BuildContext context) async {
    var tempYear = _selectedMonth.year;
    var tempMonth = _selectedMonth.month;

    final months = List.generate(
      12,
      (i) => DateFormat('MMMM', 'tr_TR').format(DateTime(2024, i + 1)),
    );

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.matrixSelectDate,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: context.accentSubtleBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left, size: 20),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                          onPressed: () => setDialogState(() => tempYear--),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '$tempYear',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: context.accentOrOlive,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right, size: 20),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                          onPressed: () => setDialogState(() => tempYear++),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 320,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Divider(),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: 12,
                        itemBuilder: (context, index) {
                          final isSelected = (index + 1) == tempMonth;
                          return InkWell(
                            onTap: () {
                              setDialogState(() => tempMonth = index + 1);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? context.accentOrOlive
                                    : context
                                        .colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? context.accentOrOlive
                                      : context.colorScheme.outlineVariant,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: context.accentOrOlive
                                              .withValues(alpha: 0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Text(
                                months[index],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? context.onAccentOrOlive
                                      : context.textPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n.commonCancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    _updateState(() {
                      _selectedMonth = DateTime(tempYear, tempMonth);
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.accentOrOlive,
                    foregroundColor: context.onAccentOrOlive,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(context.l10n.commonOk),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
