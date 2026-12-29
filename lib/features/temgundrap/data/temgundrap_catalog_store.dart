import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_presets.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TemgundrapCatalogData {
  const TemgundrapCatalogData({
    required this.vehicles,
    required this.operationAreas,
    required this.purposes,
    required this.customPresets,
  });

  final Map<String, List<String>> vehicles;
  final List<String> operationAreas;
  final List<String> purposes;
  final List<TemgundrapMissionPreset> customPresets;

  List<TemgundrapMissionPreset> get allPresets => [
        ...customPresets,
        ...builtInTemgundrapPresets,
      ];

  List<String> get areaOptionsWithCustom => [
        ...operationAreas.where((a) => a != customTemgundrapOperationArea),
        customTemgundrapOperationArea,
      ];

  TemgundrapCatalogData copyWith({
    Map<String, List<String>>? vehicles,
    List<String>? operationAreas,
    List<String>? purposes,
    List<TemgundrapMissionPreset>? customPresets,
  }) =>
      TemgundrapCatalogData(
        vehicles: vehicles ?? this.vehicles,
        operationAreas: operationAreas ?? this.operationAreas,
        purposes: purposes ?? this.purposes,
        customPresets: customPresets ?? this.customPresets,
      );

  static TemgundrapCatalogData defaults() => TemgundrapCatalogData(
        vehicles: {
          for (final entry in defaultTemgundrapVehicleCatalog.entries)
            entry.key: [...entry.value],
        },
        operationAreas: defaultTemgundrapOperationAreas
            .where((a) => a != customTemgundrapOperationArea)
            .toList(),
        purposes: [...defaultTemgundrapPurposes],
        customPresets: const [],
      );

  static const int currentDefaultsVersion = 2;

  Map<String, Object?> toJson() => {
        'defaultsVersion': currentDefaultsVersion,
        'vehicles': vehicles,
        'operationAreas': operationAreas,
        'purposes': purposes,
        'customPresets': customPresets.map((p) => p.toJson()).toList(),
      };

  factory TemgundrapCatalogData.fromJson(Map<String, dynamic> json) {
    final fallback = TemgundrapCatalogData.defaults();
    final savedVersion = (json['defaultsVersion'] as num?)?.toInt() ?? 1;
    final rawVehicles = json['vehicles'];
    final vehicles = <String, List<String>>{...fallback.vehicles};
    if (rawVehicles is Map) {
      vehicles.clear();
      for (final entry in rawVehicles.entries) {
        final key =
            TurkishStringNormalizer.toUpperTr(entry.key.toString().trim());
        if (key.isEmpty) continue;
        final plates = ((entry.value as List?) ?? const [])
            .map((p) => TurkishStringNormalizer.toUpperTr(p.toString().trim()))
            .where((p) => p.isNotEmpty)
            .toSet()
            .toList();
        vehicles[key] = plates;
      }
      if (vehicles.isEmpty) vehicles.addAll(fallback.vehicles);
    }

    List<String> readList(String key, List<String> defaultList) {
      final raw = json[key];
      if (raw is! List) return defaultList;
      final items = raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty && e != customTemgundrapOperationArea)
          .toSet()
          .toList();
      if (items.isEmpty) return defaultList;
      if (savedVersion < currentDefaultsVersion) {
        for (final entry in defaultList) {
          if (!items.contains(entry)) items.add(entry);
        }
      }
      return items;
    }

    final rawPresets = json['customPresets'];
    final presets = <TemgundrapMissionPreset>[];
    if (rawPresets is List) {
      for (final item in rawPresets) {
        if (item is Map) {
          final parsed = TemgundrapMissionPreset.fromJson(
            item.cast<String, Object?>(),
          );
          if (parsed.name.trim().isNotEmpty) presets.add(parsed);
        }
      }
    }

    return TemgundrapCatalogData(
      vehicles: vehicles,
      operationAreas: readList('operationAreas', fallback.operationAreas),
      purposes: readList('purposes', fallback.purposes),
      customPresets: presets,
    );
  }
}

class TemgundrapCatalogStore {
  static const _storageKey = 'temgundrap_catalog_v1';
  static Future<void> _pendingWrite = Future.value();

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _pendingWrite.then((_) => action());
    _pendingWrite = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return result;
  }

  Future<TemgundrapCatalogData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return TemgundrapCatalogData.defaults();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return TemgundrapCatalogData.defaults();
      }
      return TemgundrapCatalogData.fromJson(decoded);
    } catch (error) {
      debugPrint('TemgundrapCatalogStore load failed: ${error.runtimeType}');
      return TemgundrapCatalogData.defaults();
    }
  }

  Future<void> save(TemgundrapCatalogData data) =>
      _serialized(() => _write(data));

  Future<void> _write(TemgundrapCatalogData data) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_storageKey, jsonEncode(data.toJson()));
    if (!ok) {
      throw StateError('Failed to save TEMGÜNDRAP catalog data');
    }
  }

  Future<TemgundrapCatalogData> addVehiclePlate(
    String model,
    String plate,
  ) =>
      _serialized(() async {
        final m = TurkishStringNormalizer.toUpperTr(model.trim());
        final p = TurkishStringNormalizer.toUpperTr(plate.trim());
        if (m.isEmpty) return load();
        final current = await load();
        final updated = <String, List<String>>{
          for (final entry in current.vehicles.entries)
            entry.key: [...entry.value],
        };
        final list = updated.putIfAbsent(m, () => []);
        if (p.isNotEmpty && !list.contains(p)) list.add(p);
        final next = current.copyWith(vehicles: updated);
        await _write(next);
        return next;
      });

  Future<TemgundrapCatalogData> removeVehiclePlate(
    String model,
    String plate,
  ) =>
      _serialized(() async {
        final m = TurkishStringNormalizer.toUpperTr(model.trim());
        final p = TurkishStringNormalizer.toUpperTr(plate.trim());
        final current = await load();
        final updated = <String, List<String>>{
          for (final entry in current.vehicles.entries)
            entry.key: [...entry.value],
        };
        final list = updated[m];
        if (list != null) {
          list.remove(p);
          if (list.isEmpty && !defaultTemgundrapVehicleCatalog.containsKey(m)) {
            updated.remove(m);
          }
        }
        final next = current.copyWith(vehicles: updated);
        await _write(next);
        return next;
      });

  Future<TemgundrapCatalogData> savePreset(
    TemgundrapMissionPreset preset,
  ) =>
      _serialized(() async {
        final current = await load();
        final nextPresets = [...current.customPresets];
        final targetKey = TurkishStringNormalizer.toLowerTr(preset.name);
        final idx = nextPresets.indexWhere(
          (p) => TurkishStringNormalizer.toLowerTr(p.name) == targetKey,
        );
        if (idx == -1) {
          nextPresets.add(preset);
        } else {
          nextPresets[idx] = preset;
        }
        final next = current.copyWith(customPresets: nextPresets);
        await _write(next);
        return next;
      });

  Future<TemgundrapCatalogData> deletePreset(String presetId) =>
      _serialized(() async {
        final current = await load();
        final nextPresets =
            current.customPresets.where((p) => p.id != presetId).toList();
        final next = current.copyWith(customPresets: nextPresets);
        await _write(next);
        return next;
      });
}
