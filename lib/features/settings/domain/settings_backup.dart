// 二改开始：设置配置的备份与导入导出
import 'app_settings.dart';

const int settingsBackupLimit = 10;
const int settingsImportMaxBytes = 2 * 1024 * 1024;

/// 应用内保存的一份设置快照，snapshot 与 preferences.v1 的编码结构一致。
class SettingsBackup {
  const SettingsBackup({
    required this.id,
    required this.createdAt,
    required this.schemaVersion,
    required this.snapshot,
  });

  final String id;
  final DateTime createdAt;
  final int schemaVersion;
  final Map<String, Object?> snapshot;
}

/// 导入文件的解析结果，包含完整替换后的设置与诊断信息。
class SettingsImportResult {
  const SettingsImportResult({
    required this.settings,
    required this.schemaVersion,
    required this.differentItemCount,
    required this.unknownFields,
    required this.invalidFields,
    required this.futureVersion,
  });

  final AppSettings settings;
  final int schemaVersion;
  final int differentItemCount;
  final List<String> unknownFields;
  final List<String> invalidFields;

  /// 文件版本高于当前应用支持的版本。
  final bool futureVersion;

  int get ignoredItemCount => unknownFields.length + invalidFields.length;
  bool get hasIgnoredItems => ignoredItemCount > 0;
}

abstract interface class SettingsBackupRepository {
  Future<List<SettingsBackup>> listBackups();
  Future<SettingsBackup> createBackup(AppSettings settings);
  Future<void> deleteBackup(String id);
  Future<AppSettings> restoreBackup(String id);

  String exportJson(AppSettings settings);
  String exportFileName(DateTime createdAt);

  /// 解析导入文件；文件格式无效时抛出 [AppFailure]。
  SettingsImportResult parseImport(
    String rawJson, {
    required AppSettings current,
  });
}
// 二改结束
