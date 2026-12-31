import 'dart:convert';

import '../../../domain/app_failure.dart';
import '../../../domain/recommendation_settings.dart';
import '../../../domain/responsive_layout_settings.dart';

import '../../../core/storage/app_database.dart';
import '../domain/app_settings.dart';
import '../domain/settings_backup.dart';
import '../domain/settings_repository.dart';
import '../domain/shortcut_settings.dart';
import 'settings_snapshot_codec.dart';

DateTime _systemNow() => DateTime.now();

class SqliteSettingsRepository
    implements
        SettingsRepository,
        QuickSetupRepository,
        SettingsBackupRepository {
  static const _quickSetupKey = 'onboarding.quickSetup.v1';

  @override
  Future<QuickSetupEntry> quickSetupEntry() async {
    final value = await database.readSetting(_quickSetupKey);
    if (QuickSetupOutcome.values.any((status) => status.name == value)) {
      return QuickSetupEntry.handled;
    }
    return await database.readSetting(_snapshotKey) == null
        ? QuickSetupEntry.firstUse
        : QuickSetupEntry.upgrade;
  }

  @override
  Future<void> finishQuickSetup(
    QuickSetupOutcome outcome,
    AppSettings? changes,
  ) => database.transaction(() async {
    if (outcome == QuickSetupOutcome.completed && changes != null) {
      await save(changes);
    }
    await database.writeSetting(_quickSetupKey, outcome.name);
  });

  static const _snapshotKey = 'preferences.v1';
  // 二改开始：设置配置的备份与导入导出
  static const _backupsKey = 'settings_backups.v1';
  // 二改结束

  SqliteSettingsRepository(
    this.database, {
    this.defaultNavigationMode = AppSettings.defaultNavigationMode,
    this.defaultOrientation = AppOrientationPreference.automatic,
    this.defaultRecommendationSource = RecommendationSource.web,
    this.defaultMobileMiniPlayerMode = MobileMiniPlayerMode.inApp,
    this.defaultQuickFavorite = false,
    this.defaultHighEnergyProgressEnabled = false,
    this.defaultDanmakuArea = 0.75,
    this.defaultDanmakuFontScale = 1.0,
    this.androidDanmakuDefaults,
    this.defaultPlayerControlsMode = PlayerControlsMode.click,
    this.defaultPlayerDoubleTapAction = PlayerDoubleTapAction.toggleFullscreen,
    this.defaultVideoCardHoverPlayback = true,
    this.defaultFullTextTooltips = true,
    this.defaultShortcuts = const ShortcutSettings.defaults(),
    // 二改开始：设置配置的备份与导入导出
    this.defaultHomeCardCoverRatio = CardCoverRatio.widescreen,
    DateTime Function()? now,
    // 二改结束
  }) : now = now ?? _systemNow;

  final AppDatabase database;
  final WorkspaceNavigationMode defaultNavigationMode;
  final AppOrientationPreference defaultOrientation;
  final RecommendationSource defaultRecommendationSource;
  final MobileMiniPlayerMode defaultMobileMiniPlayerMode;
  final bool defaultQuickFavorite;
  final bool defaultHighEnergyProgressEnabled;
  final double defaultDanmakuArea;
  final double defaultDanmakuFontScale;
  final AndroidDanmakuDefaults? androidDanmakuDefaults;
  final PlayerControlsMode defaultPlayerControlsMode;
  final PlayerDoubleTapAction defaultPlayerDoubleTapAction;
  final bool defaultVideoCardHoverPlayback;
  final bool defaultFullTextTooltips;
  final ShortcutSettings defaultShortcuts;
  // 二改开始：设置配置的备份与导入导出
  final CardCoverRatio defaultHomeCardCoverRatio;
  final DateTime Function() now;

  late final SettingsSnapshotCodec _codec = SettingsSnapshotCodec(
    defaultNavigationMode: defaultNavigationMode,
    defaultOrientation: defaultOrientation,
    defaultRecommendationSource: defaultRecommendationSource,
    defaultMobileMiniPlayerMode: defaultMobileMiniPlayerMode,
    defaultQuickFavorite: defaultQuickFavorite,
    defaultHighEnergyProgressEnabled: defaultHighEnergyProgressEnabled,
    defaultDanmakuArea: defaultDanmakuArea,
    defaultDanmakuFontScale: defaultDanmakuFontScale,
    androidDanmakuDefaults: androidDanmakuDefaults,
    defaultPlayerControlsMode: defaultPlayerControlsMode,
    defaultPlayerDoubleTapAction: defaultPlayerDoubleTapAction,
    defaultVideoCardHoverPlayback: defaultVideoCardHoverPlayback,
    defaultFullTextTooltips: defaultFullTextTooltips,
    defaultShortcuts: defaultShortcuts,
    defaultHomeCardCoverRatio: defaultHomeCardCoverRatio,
  );
  // 二改结束

  // 二改开始：设置配置的备份与导入导出
  AppSettings get defaults => _codec.defaults;
  // 二改结束

  @override
  Future<AppSettings> load() => database.transaction(() async {
    final value = await database.readSetting(_snapshotKey);
    if (value == null) {
      return defaults;
    }
    final Object? decoded = jsonDecode(value);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid settings snapshot');
    }
    // 二改开始：设置配置的备份与导入导出
    final result = _codec.decodeStored(decoded);
    if (result.migratedSnapshot case final migrated?) {
      await database.writeSetting(_snapshotKey, jsonEncode(migrated));
    }
    // 二改结束
    return result.settings;
  });

  @override
  Future<void> save(AppSettings settings) {
    // 二改开始：设置配置的备份与导入导出
    return database.writeSetting(_snapshotKey, _codec.encode(settings));
    // 二改结束
  }

  // 二改开始：设置配置的备份与导入导出
  @override
  Future<List<SettingsBackup>> listBackups() async {
    final backups = await _readBackups();
    return List.unmodifiable(backups);
  }

  @override
  Future<SettingsBackup> createBackup(AppSettings settings) {
    return database.transaction(() async {
      final backups = await _readBackups();
      if (backups.length >= settingsBackupLimit) {
        throw const AppFailure(
          AppFailureKind.storage,
          '最多保留 $settingsBackupLimit 份备份，请先删除旧备份',
        );
      }
      final createdAt = now();
      final baseId = '${createdAt.microsecondsSinceEpoch}';
      var id = baseId;
      var suffix = 1;
      while (backups.any((item) => item.id == id)) {
        id = '$baseId-$suffix';
        suffix++;
      }
      final backup = SettingsBackup(
        id: id,
        createdAt: createdAt,
        schemaVersion: SettingsSnapshotCodec.currentVersion,
        snapshot: _codec.encodeMap(settings),
      );
      await _writeBackups([backup, ...backups]);
      return backup;
    });
  }

  @override
  Future<void> deleteBackup(String id) {
    return database.transaction(() async {
      final backups = await _readBackups();
      final remaining = backups.where((item) => item.id != id).toList();
      if (remaining.length != backups.length) {
        await _writeBackups(remaining);
      }
    });
  }

  @override
  Future<AppSettings> restoreBackup(String id) async {
    final backups = await _readBackups();
    final backup = backups.where((item) => item.id == id).firstOrNull;
    if (backup == null) {
      throw const AppFailure(AppFailureKind.storage, '备份不存在或已被删除');
    }
    try {
      return _codec.decodeStored(backup.snapshot).settings;
    } catch (_) {
      throw const AppFailure(AppFailureKind.storage, '备份已损坏，无法恢复');
    }
  }

  @override
  String exportJson(AppSettings settings) {
    const encoder = JsonEncoder.withIndent('  ');
    return '${encoder.convert(_codec.encodeMap(settings))}\n';
  }

  @override
  String exportFileName(DateTime createdAt) =>
      'BiliSail-settings-${createdAt.millisecondsSinceEpoch}.json';

  @override
  SettingsImportResult parseImport(
    String rawJson, {
    required AppSettings current,
  }) => _codec.parseImport(rawJson, current: current);

  Future<List<SettingsBackup>> _readBackups() async {
    final stored = await database.readSetting(_backupsKey);
    if (stored == null) return const [];
    final Object? decoded;
    try {
      decoded = jsonDecode(stored);
    } on FormatException {
      return const [];
    }
    if (decoded is! Map<String, Object?> || decoded['backups'] is! List) {
      return const [];
    }
    final result = <SettingsBackup>[];
    for (final item in decoded['backups'] as List) {
      if (item is! Map<String, Object?>) continue;
      final id = item['id'];
      final createdAtMs = item['createdAtMs'];
      final schemaVersion = item['schemaVersion'];
      final snapshot = item['snapshot'];
      if (id is! String ||
          id.isEmpty ||
          createdAtMs is! int ||
          schemaVersion is! int ||
          snapshot is! Map<String, Object?>) {
        continue;
      }
      result.add(
        SettingsBackup(
          id: id,
          createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
          schemaVersion: schemaVersion,
          snapshot: snapshot,
        ),
      );
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  Future<void> _writeBackups(List<SettingsBackup> backups) {
    return database.writeSetting(
      _backupsKey,
      jsonEncode({
        'backups': [
          for (final backup in backups)
            {
              'id': backup.id,
              'createdAtMs': backup.createdAt.millisecondsSinceEpoch,
              'schemaVersion': backup.schemaVersion,
              'snapshot': backup.snapshot,
            },
        ],
      }),
    );
  }
  // 二改结束

  // Keep frequent player changes separate from preference snapshots so a
  // concurrent settings save cannot overwrite the most recent volume.
  Future<double?> loadRememberedVolume() async {
    final stored = await database.readSetting('playback.volume.v1');
    final volume = stored == null ? null : double.tryParse(stored);
    return volume != null && volume.isFinite && volume >= 0 && volume <= 100
        ? volume
        : null;
  }

  Future<void> saveRememberedVolume(double volume) {
    if (!volume.isFinite || volume < 0 || volume > 100) {
      throw ArgumentError.value(volume, 'volume');
    }
    return database.writeSetting('playback.volume.v1', volume.toString());
  }
}
