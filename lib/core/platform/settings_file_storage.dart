// 二改开始：设置配置的备份与导入导出
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../domain/app_failure.dart';
import '../../features/settings/domain/settings_backup.dart';
import 'file_access_service.dart';

/// 保存、选取设置配置文件的平台入口。
class SettingsFileStorage {
  const SettingsFileStorage({this.android, this.defaultDownloadDirectory});
  final bool? android;
  final Future<String> Function()? defaultDownloadDirectory;
  bool get _android => android ?? Platform.isAndroid;
  static const channel = MethodChannel('bilisail/settings_export');
  static final _namePattern = RegExp(r'^BiliSail-settings-[0-9]+\.json$');

  Future<String> save(Uint8List bytes, String name) async {
    if (!_namePattern.hasMatch(name)) {
      throw const AppFailure(AppFailureKind.storage, '配置文件名无效');
    }
    if (bytes.isEmpty || bytes.length > settingsImportMaxBytes) {
      throw const AppFailure(AppFailureKind.storage, '配置文件为空或超过 2 MB');
    }
    if (_android) {
      final String? location;
      try {
        location = await channel.invokeMethod<String>('save', {
          'bytes': bytes,
          'name': name,
        });
      } on PlatformException catch (error) {
        throw AppFailure(AppFailureKind.storage, switch (error.code) {
          'permission_denied' => '保存配置需要存储权限，请授权后重试',
          'invalid_settings' => '配置文件内容无效',
          'busy' => '正在导出配置，请稍候重试',
          _ => '配置导出失败，请检查保存位置或存储权限后重试',
        });
      } on MissingPluginException {
        throw const AppFailure(AppFailureKind.storage, '当前平台不支持导出配置');
      }
      if (location == null || location.isEmpty) {
        throw const AppFailure(AppFailureKind.storage, '未取得配置保存位置');
      }
      return location;
    }
    final downloads =
        await (defaultDownloadDirectory ??
            const FileAccessService().defaultDownloadDirectory)();
    final directory = Directory(
      p.join(p.dirname(downloads), 'exported_settings'),
    );
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, name));
    final temporary = File('${file.path}.partial');
    try {
      await temporary.writeAsBytes(bytes, flush: true);
      await temporary.rename(file.path);
      return file.path;
    } on FileSystemException {
      throw const AppFailure(AppFailureKind.storage, '配置导出失败，请检查存储空间和目录权限后重试');
    } finally {
      if (await temporary.exists()) await temporary.delete();
    }
  }

  /// 选择已导出的配置文件；用户取消时返回 null。
  Future<String?> pickJsonText() async {
    final XFile? file;
    try {
      file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'BiliSail 配置文件',
            extensions: ['json'],
            mimeTypes: ['application/json', 'text/json', 'text/plain'],
          ),
        ],
        confirmButtonText: '选择',
      );
    } on PlatformException {
      throw const AppFailure(AppFailureKind.storage, '无法打开文件选择器，请重试');
    } on MissingPluginException {
      throw const AppFailure(AppFailureKind.storage, '当前平台不支持导入配置');
    }
    if (file == null) return null;
    try {
      if (await file.length() > settingsImportMaxBytes) {
        throw const AppFailure(AppFailureKind.storage, '配置文件不能超过 2 MB');
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw const AppFailure(AppFailureKind.storage, '配置文件为空');
      }
      if (bytes.length > settingsImportMaxBytes) {
        throw const AppFailure(AppFailureKind.storage, '配置文件不能超过 2 MB');
      }
      return utf8.decode(bytes);
    } on AppFailure {
      rethrow;
    } on FormatException {
      throw const AppFailure(AppFailureKind.storage, '配置文件不是有效的 UTF-8 文本');
    } on FileSystemException {
      throw const AppFailure(AppFailureKind.storage, '无法读取所选配置文件，请重试');
    }
  }
}
// 二改结束
