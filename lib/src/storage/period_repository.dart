import 'dart:collection';
import 'dart:developer' show log;

import 'package:json_annotation/json_annotation.dart';
import 'package:yaml/yaml.dart';

import '../models/models.dart';
import 'file_slug.dart';
import 'period_load_problem.dart';
import 'period_yaml.dart';
import 'vault_workspace.dart';

/// A period file that could not be read back into a [Period].
///
/// The file is left untouched so the user can repair it.
class PeriodLoadFailure {
  /// The file's name within the vault, e.g. `2026-03-march.yaml`.
  final String fileName;

  /// Where the file lives, as the user should see it:
  /// the vault's display path plus the file name.
  final String location;

  /// Why the file could not be read.
  final PeriodLoadProblem problem;

  const PeriodLoadFailure({
    required this.fileName,
    required this.location,
    required this.problem,
  });

  @override
  bool operator ==(Object other) =>
      other is PeriodLoadFailure &&
      other.fileName == fileName &&
      other.location == location &&
      other.problem == problem;

  @override
  int get hashCode => Object.hash(fileName, location, problem);
}

/// The outcome of reading every period file in the vault:
/// the periods that loaded, plus the files that did not.
class PeriodLoadResult {
  final List<Period> periods;
  final List<PeriodLoadFailure> failures;

  const PeriodLoadResult({required this.periods, required this.failures});

  bool get hasFailures => failures.isNotEmpty;
}

/// Repository for YAML storage of tracking periods inside one vault.
class PeriodRepository {
  /// The vault's files. The repository never touches the filesystem directly.
  final VaultWorkspace workspace;

  /// Cache of period ID to its physical filename to preserve filenames on save.
  final Map<String, String> _idToFilename = {};

  /// Filenames that failed to load, reserved so [savePeriod] never overwrites
  /// a file the user may still be able to repair.
  final Set<String> _failedFilenames = {};

  /// The save in progress, if any. Saves run one at a time: a new period's
  /// save picks a free file name by looking at the vault, and two saves
  /// looking at once could both pick the same name.
  Future<void> _saves = Future.value();

  PeriodRepository({required this.workspace});

  /// The physical YAML filename for [periodId], or null if the period has
  /// not been loaded or saved by this repository instance yet.
  String? filenameForPeriod(String periodId) => _idToFilename[periodId];

  /// Loads all periods, discarding any files that could not be read.
  /// Use [loadAll] to also learn which files failed.
  Future<List<Period>> loadAllPeriods() async => (await loadAll()).periods;

  /// True for a conflict side file written by the sync engine. Such a file
  /// holds a copy of a period and must not load as a duplicate id.
  static bool isConflictFile(String name) => name.contains('.conflict-');

  /// Loads all periods, reporting unreadable files as [PeriodLoadFailure]s
  /// rather than silently dropping them.
  Future<PeriodLoadResult> loadAll() async {
    final periods = <Period>[];
    final failures = <PeriodLoadFailure>[];
    // Filled here and swapped in at the end: a save made while this runs
    // still finds its period's file instead of a half-built map.
    final idToFilename = <String, String>{};
    final failedFilenames = <String>{};

    void fail(String fileName, PeriodLoadProblem problem) {
      final location = '${workspace.displayPath}/$fileName';
      failedFilenames.add(fileName);
      failures.add(
        PeriodLoadFailure(
          fileName: fileName,
          location: location,
          problem: problem,
        ),
      );
      log(
        'Failed to load period from $location: $problem',
        name: 'flatplan.storage',
      );
    }

    for (final fileName in await workspace.listFiles()) {
      if (!fileName.endsWith('.yaml') || isConflictFile(fileName)) continue;
      final sources = Map<Map<String, dynamic>, YamlMap>.identity();
      try {
        final content = await workspace.readString(fileName);
        if (content.trim().isEmpty) continue;

        final yamlDoc = loadYaml(content);
        if (yamlDoc is! YamlMap) {
          fail(fileName, const PeriodNotAMapping());
          continue;
        }
        final map = _cloneYamlNode(yamlDoc, sources) as Map<String, dynamic>;
        final period = Period.fromJson(map);
        idToFilename[period.id] = fileName;
        periods.add(period);
      } catch (e) {
        fail(fileName, _problemOf(e, sources));
      }
    }

    _idToFilename
      ..clear()
      ..addAll(idToFilename);
    _failedFilenames
      ..clear()
      ..addAll(failedFilenames);

    failures.sort((a, b) => a.fileName.compareTo(b.fileName));
    return PeriodLoadResult(periods: periods, failures: failures);
  }

  /// The [error] that stopped a file from loading, as a typed problem.
  ///
  /// [sources] holds the YAML each map handed to the models was made from; it
  /// tells on which line a field is.
  static PeriodLoadProblem _problemOf(
    Object error,
    Map<Map<String, dynamic>, YamlMap> sources,
  ) {
    switch (error) {
      case YamlException(:final message, span: final span?):
        return PeriodYamlInvalid(
          line: span.start.line + 1,
          column: span.start.column + 1,
          detail: message,
        );
      case CheckedFromJsonException(:final map, key: final field?)
          when sources[map] != null:
        final entry = sources[map]!;
        final value = entry.nodes[field];
        final line = (value ?? entry).span.start.line + 1;
        return value?.value == null
            ? PeriodFieldMissing(field, line: line)
            : PeriodFieldInvalid(
                field,
                line: line,
                detail: error.message ?? '${error.innerError}',
              );
      case FormatException(:final message):
        return PeriodUnreadable(detail: message);
      default:
        return PeriodUnreadable(detail: '$error');
    }
  }

  /// Saves a period to its YAML file.
  ///
  /// A period keeps the file it was loaded from or first saved to. A period
  /// new to this repository gets a file name no other period holds, so it
  /// never overwrites another period's data.
  Future<void> savePeriod(Period period) {
    final save = _saves.then((_) => _save(period));
    // A failed save is reported to its caller and must not stop later saves.
    _saves = save.catchError((Object _) {});
    return save;
  }

  Future<void> _save(Period period) async {
    final filename = await _fileFor(period);

    final jsonMap = period.toJson();
    final sortedMap = _sortKeysAlphabetically(jsonMap);

    final yamlString = encodePeriodYaml(sortedMap);
    await workspace.writeString(filename, yamlString);
    _idToFilename[period.id] = filename;

    // The legacy file goes only once the data is safe under its new name.
    final legacyName = _legacyFilename(period.id);
    if (legacyName != filename && await workspace.exists(legacyName)) {
      await workspace.delete(legacyName);
    }
  }

  /// The pre-naming-scheme file of the period [periodId].
  static String _legacyFilename(String periodId) => '$periodId.yaml';

  /// The file [period] is saved to.
  ///
  /// That is the file this repository knows for it, unless another period's
  /// data has since replaced it (a sync pull can do that); then the file in
  /// the vault that holds [period]; and failing both, a free name.
  Future<String> _fileFor(Period period) async {
    final known = _idToFilename[period.id];
    if (known != null) {
      final holder = await _periodIdIn(known);
      if (holder == null || holder == period.id) return known;
      _idToFilename.remove(period.id);
    }
    return await _fileHolding(period.id) ?? await _newFilename(period);
  }

  /// The vault file that holds the period [periodId], if any. Conflict side
  /// files, files that failed to load and the legacy `<id>.yaml` are left out:
  /// the first two are not the period's to write, and the last is replaced by
  /// a file under the current naming scheme.
  ///
  /// Of two files holding one period, the last in vault order wins, as it
  /// does in [loadAll], so the copy saved is the copy the app shows.
  Future<String?> _fileHolding(String periodId) async {
    final legacyName = _legacyFilename(periodId);
    String? holding;
    for (final fileName in await workspace.listFiles()) {
      if (!fileName.endsWith('.yaml') ||
          isConflictFile(fileName) ||
          _failedFilenames.contains(fileName) ||
          fileName == legacyName) {
        continue;
      }
      if (await _periodIdIn(fileName) == periodId) holding = fileName;
    }
    return holding;
  }

  Future<String> _newFilename(Period period) async {
    var slug = asciiSlug(period.name);
    if (slug.isEmpty) slug = period.id;

    final String base;
    if (slug.contains('template')) {
      base = slug;
    } else {
      final yyyy = period.startDate.year.toString();
      final mm = period.startDate.month.toString().padLeft(2, '0');
      base = '$yyyy-$mm-$slug';
    }

    return _freeFilename(base);
  }

  /// The first of `$base.yaml`, `$base-2.yaml`, `$base-3.yaml`, … that no
  /// file in the vault has and no period in this repository holds.
  ///
  /// Called once [_fileHolding] found no file of the period's own, so any
  /// file under a candidate name is another period's, or one that failed to
  /// load and is left for the user to repair.
  Future<String> _freeFilename(String base) async {
    final claimed = {..._idToFilename.values, ..._failedFilenames};
    for (var suffix = 1; ; suffix++) {
      final candidate = suffix == 1 ? '$base.yaml' : '$base-$suffix.yaml';
      if (claimed.contains(candidate)) continue;
      if (!await workspace.exists(candidate)) return candidate;
    }
  }

  /// The id of the period stored in [fileName], or null when the file does
  /// not read as one.
  Future<String?> _periodIdIn(String fileName) async {
    try {
      final doc = loadYaml(await workspace.readString(fileName));
      if (doc is YamlMap) {
        final id = doc['id'];
        if (id is String) return id;
      }
    } catch (_) {
      // Missing or unreadable: it names no period.
    }
    return null;
  }

  /// Recursively converts YamlMap/YamlList to standard Dart Map/List, noting
  /// in [sources] which YamlMap each new map came from.
  dynamic _cloneYamlNode(
    dynamic node,
    Map<Map<String, dynamic>, YamlMap> sources,
  ) {
    if (node is YamlMap) {
      final map = <String, dynamic>{};
      node.forEach((key, value) {
        map[key.toString()] = _cloneYamlNode(value, sources);
      });
      sources[map] = node;
      return map;
    } else if (node is YamlList) {
      return node.map((e) => _cloneYamlNode(e, sources)).toList();
    } else {
      return node;
    }
  }

  /// Recursively sorts map keys alphabetically, leaving lists in original order.
  dynamic _sortKeysAlphabetically(dynamic node) {
    if (node is Map) {
      final sorted = SplayTreeMap<String, dynamic>();
      node.forEach((k, v) {
        if (v != null) {
          sorted[k.toString()] = _sortKeysAlphabetically(v);
        }
      });
      return sorted;
    } else if (node is List) {
      return node.map((e) => _sortKeysAlphabetically(e)).toList();
    }
    return node;
  }
}
