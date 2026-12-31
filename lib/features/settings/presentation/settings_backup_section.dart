// 二改开始：设置配置的备份与导入导出
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/television_scope.dart';
import '../../../domain/app_failure.dart';
import '../../../shared/ui/app_dialog.dart';
import '../../../shared/ui/app_notice.dart';
import '../../../shared/ui/settings_group.dart';
import '../application/settings_backup_controller.dart';
import '../domain/settings_backup.dart';
import 'settings_search_anchor.dart';

String _formatBackupTime(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${time.year}-${two(time.month)}-${two(time.day)} '
      '${two(time.hour)}:${two(time.minute)}';
}

String _errorMessage(Object error, String fallback) =>
    error is AppFailure ? error.message : fallback;

final class SettingsBackupSection extends ConsumerStatefulWidget {
  const SettingsBackupSection({super.key});

  @override
  ConsumerState<SettingsBackupSection> createState() =>
      _SettingsBackupSectionState();
}

class _SettingsBackupSectionState extends ConsumerState<SettingsBackupSection> {
  bool _busy = false;

  Future<void> _createBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(settingsBackupControllerProvider.notifier).createBackup();
      if (!mounted) return;
      showAppNotice(context, '已备份当前设置');
    } catch (error) {
      if (mounted) {
        showAppNotice(context, _errorMessage(error, '备份失败，请重试'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup(SettingsBackup backup) async {
    if (_busy) return;
    final time = _formatBackupTime(backup.createdAt);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('恢复备份'),
        content: SingleChildScrollView(
          child: Text('将使用 $time 的备份覆盖当前全部设置，当前未备份的修改会丢失。是否继续？'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('覆盖并恢复'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(settingsBackupControllerProvider.notifier)
          .restoreBackup(backup.id);
      if (!mounted) return;
      showAppNotice(context, '已恢复备份');
    } catch (error) {
      if (mounted) {
        showAppNotice(context, _errorMessage(error, '恢复备份失败，请重试'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteBackup(SettingsBackup backup) async {
    if (_busy) return;
    final time = _formatBackupTime(backup.createdAt);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除备份'),
        content: Text('确定删除 $time 的备份吗？此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(settingsBackupControllerProvider.notifier)
          .deleteBackup(backup.id);
      if (!mounted) return;
      showAppNotice(context, '已删除备份');
    } catch (error) {
      if (mounted) {
        showAppNotice(context, _errorMessage(error, '删除备份失败，请重试'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    if (_busy) return;
    setState(() => _busy = true);
    final String path;
    try {
      path = await ref
          .read(settingsBackupControllerProvider.notifier)
          .exportSettings();
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showAppNotice(context, _errorMessage(error, '导出配置失败，请重试'));
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await showAppDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('配置已导出'),
        content: SingleChildScrollView(
          child: SelectableText('配置文件已保存到：\n$path'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: path));
              if (dialogContext.mounted) {
                showAppNotice(dialogContext, '已复制保存位置');
              }
            },
            child: const Text('复制位置'),
          ),
          FilledButton(
            autofocus: TelevisionScope.active(context),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('完成'),
          ),
        ],
      ),
    );
  }

  Future<void> _import() async {
    if (_busy) return;
    setState(() => _busy = true);
    final SettingsImportResult? result;
    try {
      result = await ref
          .read(settingsBackupControllerProvider.notifier)
          .pickImport();
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showAppNotice(context, _errorMessage(error, '读取配置文件失败，请重试'));
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final importResult = result;
    if (importResult == null) return;
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('导入配置'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('导入将覆盖当前全部设置，文件中未包含的项目会使用默认值。'),
              const SizedBox(height: 12),
              Text(
                importResult.differentItemCount > 0
                    ? '有 ${importResult.differentItemCount} 项设置与当前不同，将被覆盖。'
                    : '导入内容与当前设置没有差异。',
              ),
              if (importResult.hasIgnoredItems) ...[
                const SizedBox(height: 8),
                Text('将忽略 ${importResult.ignoredItemCount} 项无法识别的设置。'),
              ],
              if (importResult.futureVersion) ...[
                const SizedBox(height: 8),
                Text(
                  '该文件来自更高版本（版本 ${importResult.schemaVersion}），无法识别的设置项将被跳过。',
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('覆盖并导入'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(settingsBackupControllerProvider.notifier)
          .applyImport(importResult);
      if (!mounted) return;
      setState(() => _busy = false);
      if (importResult.hasIgnoredItems || importResult.futureVersion) {
        final buffer = StringBuffer('已导入配置');
        if (importResult.hasIgnoredItems) {
          buffer.write('，已忽略 ${importResult.ignoredItemCount} 项无法识别的设置');
        }
        if (importResult.futureVersion) {
          buffer.write('（文件版本 ${importResult.schemaVersion} 高于当前版本）');
        }
        await showAppDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('导入完成'),
            content: SingleChildScrollView(child: Text('$buffer。')),
            actions: [
              FilledButton(
                autofocus: TelevisionScope.active(context),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('完成'),
              ),
            ],
          ),
        );
      } else {
        showAppNotice(context, '已导入配置');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showAppNotice(context, _errorMessage(error, '导入配置失败，请重试'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final backups =
        ref.watch(settingsBackupControllerProvider).value ??
        const <SettingsBackup>[];
    final timeStyle = ListTileTheme.of(context).subtitleTextStyle;
    return SettingsGroup('备份与迁移', [
      SettingsSearchAnchor(
        id: 'about.backup',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingControlRow(
              title: '备份当前设置',
              subtitle: '将当前全部设置保存为应用内快照，最多保留 $settingsBackupLimit 份',
              child: FilledButton.tonalIcon(
                key: const ValueKey('settings-backup-create'),
                onPressed: _busy ? null : _createBackup,
                icon: const Icon(Icons.backup_outlined, size: 18),
                label: const Text('立即备份'),
              ),
            ),
            if (backups.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('暂无备份，点击「立即备份」保存当前设置', style: timeStyle),
              )
            else
              for (final backup in backups) ...[
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('备份于 ${_formatBackupTime(backup.createdAt)}'),
                  subtitle: Text('配置版本 ${backup.schemaVersion}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        key: ValueKey('settings-backup-restore-${backup.id}'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: _busy ? null : () => _restoreBackup(backup),
                        child: const Text('恢复'),
                      ),
                      TextButton(
                        key: ValueKey('settings-backup-delete-${backup.id}'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: _busy ? null : () => _deleteBackup(backup),
                        child: const Text('删除'),
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
      SettingsSearchAnchor(
        id: 'about.exportSettings',
        child: SettingControlRow(
          title: '导出配置',
          subtitle: '将全部设置导出为 JSON 文件并保存到手机下载目录',
          child: TextButton.icon(
            key: const ValueKey('settings-export'),
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.save_alt_outlined, size: 18),
            label: const Text('导出'),
          ),
        ),
      ),
      SettingsSearchAnchor(
        id: 'about.importSettings',
        child: SettingControlRow(
          title: '导入配置',
          subtitle: '选择导出的 JSON 配置文件，覆盖当前全部设置',
          child: TextButton.icon(
            key: const ValueKey('settings-import'),
            onPressed: _busy ? null : _import,
            icon: const Icon(Icons.file_open_outlined, size: 18),
            label: const Text('导入'),
          ),
        ),
      ),
    ]);
  }
}
// 二改结束
