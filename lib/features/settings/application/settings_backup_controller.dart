// 二改开始：设置配置的备份与导入导出
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/settings_file_storage.dart';
import '../domain/settings_backup.dart';
import 'settings_controller.dart';

final settingsBackupRepositoryProvider = Provider<SettingsBackupRepository>((
  ref,
) {
  final repository = ref.watch(settingsRepositoryProvider);
  if (repository is SettingsBackupRepository) {
    return repository as SettingsBackupRepository;
  }
  throw StateError('SettingsBackupRepository must be provided by app');
});

final settingsFileStorageProvider = Provider<SettingsFileStorage>(
  (ref) =>
      throw UnimplementedError('SettingsFileStorage must be provided by app'),
);

final settingsBackupControllerProvider =
    AsyncNotifierProvider<SettingsBackupController, List<SettingsBackup>>(
      SettingsBackupController.new,
    );

final class SettingsBackupController
    extends AsyncNotifier<List<SettingsBackup>> {
  SettingsBackupRepository get _repository =>
      ref.read(settingsBackupRepositoryProvider);

  @override
  Future<List<SettingsBackup>> build() =>
      ref.watch(settingsBackupRepositoryProvider).listBackups();

  Future<void> _reload() async {
    final backups = await _repository.listBackups();
    if (ref.mounted) state = AsyncData(backups);
  }

  Future<SettingsBackup> createBackup() async {
    final settings = await ref.read(settingsControllerProvider.future);
    final backup = await _repository.createBackup(settings);
    await _reload();
    return backup;
  }

  Future<void> deleteBackup(String id) async {
    await _repository.deleteBackup(id);
    await _reload();
  }

  Future<void> restoreBackup(String id) async {
    final settings = await _repository.restoreBackup(id);
    await ref.read(settingsControllerProvider.notifier).replaceAll(settings);
  }

  Future<String> exportSettings() async {
    final settings = await ref.read(settingsControllerProvider.future);
    final json = _repository.exportJson(settings);
    final name = _repository.exportFileName(DateTime.now());
    final bytes = Uint8List.fromList(utf8.encode(json));
    return ref.read(settingsFileStorageProvider).save(bytes, name);
  }

  /// 选择并解析导入文件；用户取消时返回 null。
  Future<SettingsImportResult?> pickImport() async {
    final storage = ref.read(settingsFileStorageProvider);
    final raw = await storage.pickJsonText();
    if (raw == null) return null;
    final current = await ref.read(settingsControllerProvider.future);
    return _repository.parseImport(raw, current: current);
  }

  Future<void> applyImport(SettingsImportResult result) async {
    await ref
        .read(settingsControllerProvider.notifier)
        .replaceAll(result.settings);
  }
}
// 二改结束
