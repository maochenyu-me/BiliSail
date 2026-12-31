// 二改开始：设置配置导出存储测试
import 'dart:io';

import 'package:bilisail/core/platform/settings_file_storage.dart';
import 'package:bilisail/domain/app_failure.dart';
import 'package:bilisail/features/settings/domain/settings_backup.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('settings_save_');
  });
  tearDown(() async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SettingsFileStorage.channel,
      null,
    );
    await directory.delete(recursive: true);
  });
  final bytes = Uint8List.fromList('{"schemaVersion":104}'.codeUnits);
  const name = 'BiliSail-settings-123.json';

  test('desktop fallback writes beside the offline directory', () async {
    final downloads = p.join(directory.path, 'BiliSail', 'offline');
    final storage = SettingsFileStorage(
      android: false,
      defaultDownloadDirectory: () async => downloads,
    );
    final saved = await storage.save(bytes, name);
    expect(
      saved,
      p.join(directory.path, 'BiliSail', 'exported_settings', name),
    );
    expect(await File(saved).readAsBytes(), bytes);
    expect(await File('$saved.partial').exists(), isFalse);
  });

  test(
    'Android delegates JSON export to the public Downloads channel',
    () async {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SettingsFileStorage.channel,
        (call) async {
          expect(call.method, 'save');
          expect(call.arguments, {'bytes': bytes, 'name': name});
          return 'Download/BiliSail/settings/$name';
        },
      );
      final saved = await const SettingsFileStorage(android: true)
          .save(bytes, name);
      expect(saved, 'Download/BiliSail/settings/$name');
    },
  );

  test('Android permission denial maps to a clear failure', () async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SettingsFileStorage.channel,
      (_) async {
        throw PlatformException(code: 'permission_denied');
      },
    );
    await expectLater(
      const SettingsFileStorage(android: true).save(bytes, name),
      throwsA(
        isA<AppFailure>().having((e) => e.message, 'message', contains('存储权限')),
      ),
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SettingsFileStorage.channel,
      (_) async => null,
    );
    await expectLater(
      const SettingsFileStorage(android: true).save(bytes, name),
      throwsA(isA<AppFailure>()),
    );
  });

  test('rejects invalid names and oversized payloads before storage', () async {
    var called = false;
    final storage = SettingsFileStorage(
      android: false,
      defaultDownloadDirectory: () async {
        called = true;
        return directory.path;
      },
    );
    await expectLater(
      storage.save(bytes, '../secret.json'),
      throwsA(isA<AppFailure>()),
    );
    await expectLater(
      storage.save(Uint8List(settingsImportMaxBytes + 1), name),
      throwsA(isA<AppFailure>()),
    );
    await expectLater(
      storage.save(Uint8List(0), name),
      throwsA(isA<AppFailure>()),
    );
    expect(called, isFalse);
  });
}
// 二改结束
