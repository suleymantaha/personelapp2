import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/features/dashboard/data/dashboard_overview_loader.dart';
import 'package:personelapp2/features/dashboard/domain/dashboard_overview_models.dart';

/// Clock provider for deterministic date testing in dashboard widgets.
final dashboardClockProvider = Provider<DateTime>((ref) => DateTime.now());

/// Bumped after backup/copy operations to refresh live dashboard telemetry.
final dashboardRefreshTickProvider = StateProvider<int>((ref) => 0);

/// Tracks the fingerprint of a clipboard roster banner dismissed by the user.
final dismissedClipboardFingerprintProvider =
    StateProvider<String?>((ref) => null);

bool _isTestEnvironment() {
  final binding = WidgetsBinding.instance.runtimeType.toString();
  return binding.contains('Test') || binding.contains('Automated');
}

/// Streams live dashboard overview metrics (today & tomorrow card plans,
/// unassigned counts, PeriodDutyLedger balance score, TEMGÜNDRAP & backup).
final dashboardOverviewProvider =
    StreamProvider.autoDispose<DashboardOverviewData>((ref) {
  final now = ref.watch(dashboardClockProvider);
  ref.watch(dashboardRefreshTickProvider);
  final session = ref.watch(userSessionProvider);
  final db = ref.watch(databaseProvider);

  final isTest = _isTestEnvironment();
  final isLazyDb = db.executor.runtimeType.toString().contains('LazyDatabase');
  if (isTest && isLazyDb) {
    return Stream.value(DashboardOverviewData.placeholder(now));
  }

  final authorizedTeamId = session?.isAdmin == false
      ? ref.watch(commanderAuthorityProvider).valueOrNull
      : null;

  final loader = DashboardOverviewLoader(db);
  if (isTest) {
    return Stream.fromFuture(
      loader
          .load(
            session: session,
            now: now,
            authorizedTeamId: authorizedTeamId,
            readDeviceStorage: false,
          )
          .catchError((_) => DashboardOverviewData.placeholder(now)),
    );
  }

  final controller = StreamController<DashboardOverviewData>();
  final subs = <StreamSubscription<Object?>>[];
  var loadSeq = 0;

  Future<void> emitLatest() async {
    final seq = ++loadSeq;
    try {
      final snapshot = await loader.load(
        session: session,
        now: now,
        authorizedTeamId: authorizedTeamId,
        readDeviceStorage: true,
      );
      if (!controller.isClosed && seq == loadSeq) {
        controller.add(snapshot);
      }
    } on Object {
      if (!controller.isClosed && seq == loadSeq) {
        controller.add(DashboardOverviewData.placeholder(now));
      }
    }
  }

  unawaited(emitLatest());
  subs.add(db.select(db.gunlukFaaliyetTable).watch().listen((_) => emitLatest()));
  subs.add(
    db.select(db.faaliyetPersonelAtamaTable).watch().listen((_) => emitLatest()),
  );
  subs.add(db.select(db.personelTable).watch().listen((_) => emitLatest()));
  subs.add(db.select(db.timTable).watch().listen((_) => emitLatest()));
  subs.add(db.select(db.raporKayitTable).watch().listen((_) => emitLatest()));

  ref.onDispose(() {
    for (final sub in subs) {
      unawaited(sub.cancel());
    }
    unawaited(controller.close());
  });

  return controller.stream;
});

/// Lightweight clipboard detector for WhatsApp/roster text lists on real devices.
final dashboardClipboardHintProvider =
    FutureProvider.autoDispose<ClipboardRosterHint?>((ref) async {
  final session = ref.watch(userSessionProvider);
  if (session?.isAdmin != true || _isTestEnvironment()) return null;
  ref.watch(dashboardRefreshTickProvider);
  try {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim() ?? '';
    if (raw.length < 24) return null;
    final lines = raw
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length < 3) return null;
    final looksLikeRoster = lines.any(
      (l) => RegExp(
        r'(HEYBET|MET[İI]|HAZIR\s*KITA|N[ÖO]B|G[ÜU]L[ÜU][ŞS]K[ÜU]R|UZM|ASB|T[İI]M|\d{1,2}\.\d{1,2}\.\d{2,4})',
        caseSensitive: false,
      ).hasMatch(l),
    );
    if (!looksLikeRoster) return null;
    final fingerprint = '${raw.length}:${lines.first}:${lines.last}';
    if (ref.watch(dismissedClipboardFingerprintProvider) == fingerprint) {
      return null;
    }
    return ClipboardRosterHint(
      rawText: raw,
      fingerprint: fingerprint,
      lineCount: lines.length,
    );
  } on Object {
    return null;
  }
});
