import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapMissionPreset {
  const TemgundrapMissionPreset({
    required this.id,
    required this.name,
    required this.issuingUnit,
    required this.operationArea,
    required this.purpose,
    required this.description,
    this.commander,
    this.strength = const TemgundrapStrength(),
    this.vehicles = const [],
    this.startHour = 8,
    this.startMinute = 0,
    this.endHour = 17,
    this.endMinute = 0,
    this.daySpan = 0,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;
  final String issuingUnit;
  final String operationArea;
  final String purpose;
  final String description;
  final CommanderSnapshot? commander;
  final TemgundrapStrength strength;
  final List<TemgundrapVehicleAssignment> vehicles;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int daySpan;
  final bool isBuiltIn;

  ({DateTime startAt, DateTime endAt}) resolveWindow(DateTime baseDate) {
    final day = TemgundrapScheduleShifter.dateOnly(baseDate);
    final start = DateTime(day.year, day.month, day.day, startHour, startMinute);
    var end = DateTime(day.year, day.month, day.day, endHour, endMinute)
        .add(Duration(days: daySpan < 0 ? 0 : daySpan));
    if (!end.isAfter(start)) end = start.add(const Duration(hours: 1));
    return (startAt: start, endAt: end);
  }

  factory TemgundrapMissionPreset.fromOperation({
    required String id,
    required String name,
    required TemgundrapOperation operation,
  }) {
    final startDay = TemgundrapScheduleShifter.dateOnly(operation.startAt);
    final endDay = TemgundrapScheduleShifter.dateOnly(operation.endAt);
    final span = endDay.difference(startDay).inDays;
    return TemgundrapMissionPreset(
      id: id,
      name: name.trim(),
      issuingUnit: operation.issuingUnit,
      operationArea: operation.operationArea,
      purpose: operation.purpose,
      description: operation.description,
      commander: operation.commander.name.trim().isEmpty
          ? null
          : operation.commander,
      strength: operation.strength,
      vehicles: List<TemgundrapVehicleAssignment>.unmodifiable(
        operation.vehicles,
      ),
      startHour: operation.startAt.hour,
      startMinute: operation.startAt.minute,
      endHour: operation.endAt.hour,
      endMinute: operation.endAt.minute,
      daySpan: span < 0 ? 0 : span,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'issuingUnit': issuingUnit,
        'operationArea': operationArea,
        'purpose': purpose,
        'description': description,
        'commander': commander?.toJson(),
        'strength': strength.toJson(),
        'vehicles': vehicles.map((v) => v.toJson()).toList(),
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
        'daySpan': daySpan,
      };

  factory TemgundrapMissionPreset.fromJson(Map<String, Object?> json) {
    final rawCommander = json['commander'];
    final rawStrength =
        (json['strength'] as Map?)?.cast<String, Object?>() ?? const {};
    return TemgundrapMissionPreset(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      issuingUnit:
          json['issuingUnit'] as String? ?? defaultTemgundrapIssuingUnit,
      operationArea: json['operationArea'] as String? ?? '',
      purpose: json['purpose'] as String? ?? defaultTemgundrapPurposes.first,
      description: json['description'] as String? ?? '',
      commander: rawCommander is Map
          ? CommanderSnapshot.fromJson(rawCommander.cast<String, Object?>())
          : null,
      strength: TemgundrapStrength.fromJson(rawStrength),
      vehicles: ((json['vehicles'] as List?) ?? const [])
          .map((item) => TemgundrapVehicleAssignment.fromJson(
              (item as Map).cast<String, Object?>()))
          .toList(),
      startHour: (json['startHour'] as num?)?.toInt() ?? 8,
      startMinute: (json['startMinute'] as num?)?.toInt() ?? 0,
      endHour: (json['endHour'] as num?)?.toInt() ?? 17,
      endMinute: (json['endMinute'] as num?)?.toInt() ?? 0,
      daySpan: (json['daySpan'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Built-in mission presets mirroring the VBA TEMGUNDRAP workflow.
const builtInTemgundrapPresets = <TemgundrapMissionPreset>[
  TemgundrapMissionPreset(
    id: 'builtin_guluskur_basyurt_eyp',
    name: 'Gülüşkür - Bingöl/Başyurt (Mayın/EYP)',
    issuingUnit: defaultTemgundrapIssuingUnit,
    operationArea: 'GÜLÜŞKÜR J.KRK.K.LIĞI\nBİNGÖL/BAŞYURT J.KRK.K.LIĞI ARASI',
    purpose: 'GÖREVLENDİRME',
    description:
        'GÜLÜŞKÜR J.KRK.K.LIĞI BİNGÖL/BAŞYURT J.KRK.K.LIĞI ARASI\nŞÜPHELİ CİSİM VE MAYIN/EYP KONTROLÜ YAPMAK ÜZERE GÖREVLENDİRİLDİLER.',
    startHour: 7,
    endHour: 10,
    isBuiltIn: true,
  ),
  TemgundrapMissionPreset(
    id: 'builtin_heybet_tepe',
    name: 'Heybet Tepe (Keşif/Gözetleme - Pusu/Dinleme)',
    issuingUnit: defaultTemgundrapIssuingUnit,
    operationArea: 'KOVANCILAR-HEYBET TEPE BÖLGESİ',
    purpose: 'TERÖRLE MÜCADELE HAREKATI KAPSAMINDA\nKEŞİF/GÖZETLEME',
    description:
        'ELAZIĞ J.KOMD.ÖZ.HRK.TB.K.LIĞI HEYBET TEPE BÖLGESİNDE PUSU/DİNLEME VE YAKIN EMNİYET GÖREVİ İCRA EDECEKTİR.',
    startHour: 6,
    endHour: 8,
    isBuiltIn: true,
  ),
  TemgundrapMissionPreset(
    id: 'builtin_kisla_emniyeti',
    name: 'Kovancılar AÜB. (Kışla Emniyeti / Hazır Kıta)',
    issuingUnit: defaultTemgundrapIssuingUnit,
    operationArea: 'KOVANCILAR AÜB.',
    purpose: 'KIŞLA EMNİYETİ',
    description:
        'ANA ÜS BÖLGESİNİN GÜVENLİĞİ VE BÖLGEMİZDE MEYDANA GELEBİLECEK OLAYLARA MÜDAHALE AMACI İLE KIŞLA EMNİYETİ (HAZIR KITA) OLARAK GÖREVLENDİRİLMİŞTİR.',
    startHour: 9,
    endHour: 9,
    daySpan: 1,
    isBuiltIn: true,
  ),
  TemgundrapMissionPreset(
    id: 'builtin_guluskur_takviye',
    name: 'Gülüşkür J.Krk. (1 JÖH Timi Takviye)',
    issuingUnit: defaultTemgundrapIssuingUnit,
    operationArea: 'GÜLÜŞKÜR J.KRK.K.LIĞI',
    purpose: 'GÖREVLENDİRME',
    description:
        'GÜLÜŞKÜR J.KRK.K.LIĞINA 1 JÖH TİM UNSURU TAKVİYE İÇİN GÖREVLENDİRİLMİŞTİR.',
    startHour: 8,
    endHour: 20,
    isBuiltIn: true,
  ),
  TemgundrapMissionPreset(
    id: 'builtin_guluskur_elmalik_eyp',
    name: 'Gülüşkür - Tunceli/Elmalık (Mayın/EYP)',
    issuingUnit: defaultTemgundrapIssuingUnit,
    operationArea:
        'GÜLÜŞKÜR J.KRK.K.LIĞI TUNCELİ/ELMALIK J.KRK.K.LIĞI ARASI',
    purpose: 'GÖREVLENDİRME',
    description:
        'GÜLÜŞKÜR J.KRK.K.LIĞI TUNCELİ/ELMALIK J.KRK.K.LIĞI ARASI\nŞÜPHELİ CİSİM VE MAYIN/EYP KONTROLÜ YAPMAK ÜZERE GÖREVLENDİRİLDİLER.',
    startHour: 7,
    endHour: 10,
    isBuiltIn: true,
  ),
];
