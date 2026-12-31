// 二改开始：设置配置的备份与导入导出测试
import 'dart:convert';

import 'package:bilisail/core/storage/app_database.dart';
import 'package:bilisail/domain/app_failure.dart';
import 'package:bilisail/domain/content_filter.dart';
import 'package:bilisail/features/settings/data/settings_snapshot_codec.dart';
import 'package:bilisail/features/settings/data/sqlite_settings_repository.dart';
import 'package:bilisail/features/settings/domain/app_settings.dart';
import 'package:bilisail/features/settings/domain/settings_backup.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DateTime now;
  late SqliteSettingsRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 31, 10, 30);
    repository = SqliteSettingsRepository(database, now: () => now);
  });

  tearDown(() => database.close());

  test('creates, lists, persists and deletes backups', () async {
    final first = repository.defaults.copyWith(
      theme: AppThemePreference.dark,
      autoPlay: false,
      danmakuBlockedWords: const ['剧透', '引战'],
    );
    final created = await repository.createBackup(first);
    expect(created.schemaVersion, SettingsSnapshotCodec.currentVersion);
    expect(created.createdAt, now);
    expect(created.snapshot['theme'], 'dark');
    expect(created.snapshot['autoPlay'], false);

    now = DateTime(2026, 12, 31, 11, 45);
    final second = await repository.createBackup(
      repository.defaults.copyWith(theme: AppThemePreference.light),
    );
    expect(second.snapshot['theme'], 'light');

    final listed = await repository.listBackups();
    expect(listed.map((item) => item.id), [second.id, created.id]);
    expect(listed.first.createdAt, now);

    final reloaded = await SqliteSettingsRepository(database).listBackups();
    expect(reloaded.map((item) => item.id), [second.id, created.id]);

    final restored = await repository.restoreBackup(created.id);
    expect(restored.theme, AppThemePreference.dark);
    expect(restored.autoPlay, isFalse);
    expect(restored.danmakuBlockedWords, ['剧透', '引战']);

    await repository.deleteBackup(created.id);
    expect((await repository.listBackups()).map((item) => item.id), [
      second.id,
    ]);
    await expectLater(
      repository.restoreBackup(created.id),
      throwsA(
        isA<AppFailure>().having((e) => e.message, 'message', contains('不存在')),
      ),
    );
  });

  test('keeps at most ten backups and allows new ones after delete', () async {
    for (var i = 0; i < settingsBackupLimit; i++) {
      now = DateTime(2026, 12, 31, 10, i);
      await repository.createBackup(repository.defaults);
    }
    now = DateTime(2026, 12, 31, 12);
    await expectLater(
      repository.createBackup(repository.defaults),
      throwsA(
        isA<AppFailure>().having((e) => e.message, 'message', contains('10')),
      ),
    );
    final backups = await repository.listBackups();
    expect(backups, hasLength(settingsBackupLimit));
    await repository.deleteBackup(backups.last.id);
    final created = await repository.createBackup(repository.defaults);
    expect((await repository.listBackups()).first.id, created.id);
  });

  test('duplicate ids at the same timestamp remain distinct', () async {
    final a = await repository.createBackup(repository.defaults);
    final b = await repository.createBackup(repository.defaults);
    expect(a.id, isNot(b.id));
    await repository.deleteBackup(a.id);
    final remaining = await repository.restoreBackup(b.id);
    expect(remaining.theme, repository.defaults.theme);
    expect(remaining.autoPlay, repository.defaults.autoPlay);
    expect((await repository.listBackups()).map((item) => item.id), [b.id]);
  });

  test('exports pretty JSON and a platform-safe file name', () async {
    final settings = repository.defaults.copyWith(
      theme: AppThemePreference.darkNeutral,
      autoPlay: false,
      hiddenHomeTabs: {HomeTab.popular},
      updateMirror: 'https://mirror.example.com/',
    );
    final json = repository.exportJson(settings);
    expect(json.endsWith('\n'), isTrue);
    expect(json, contains('\n  "schemaVersion": 104'));
    final decoded = jsonDecode(json) as Map<String, Object?>;
    expect(decoded['schemaVersion'], 104);
    expect(decoded['theme'], 'darkNeutral');
    expect(decoded['autoPlay'], false);
    expect(decoded['hiddenHomeTabs'], ['popular']);
    expect(decoded['updateMirror'], 'https://mirror.example.com/');
    expect(
      repository.exportFileName(now),
      'BiliSail-settings-${now.millisecondsSinceEpoch}.json',
    );
    expect(
      RegExp(r'^BiliSail-settings-[0-9]+\.json$')
          .hasMatch(repository.exportFileName(now)),
      isTrue,
    );
  });

  test('import replaces all settings and counts differing items', () async {
    final current = repository.defaults.copyWith(
      theme: AppThemePreference.light,
      danmakuBlockedWords: const ['旧词'],
    );
    final exported = repository.exportJson(
      repository.defaults.copyWith(
        theme: AppThemePreference.dark,
        autoPlay: false,
        danmakuBlockedWords: const ['新词'],
        commentFilter: ContentFilter(keywords: ['广告']),
        recommendations: repository.defaults.recommendations.copyWith(
          titleKeywords: const ['新闻'],
        ),
        updateMirror: 'https://mirror.example.com/',
      ),
    );
    final result = repository.parseImport(exported, current: current);
    expect(result.futureVersion, isFalse);
    expect(result.ignoredItemCount, 0);
    expect(result.settings.theme, AppThemePreference.dark);
    expect(result.settings.autoPlay, isFalse);
    expect(result.settings.danmakuBlockedWords, ['新词']);
    expect(result.settings.commentFilter.keywords, ['广告']);
    expect(result.settings.recommendations.titleKeywords, ['新闻']);
    expect(result.settings.updateMirror, 'https://mirror.example.com/');
    expect(result.differentItemCount, greaterThanOrEqualTo(5));
  });

  test('import fills missing items with defaults', () async {
    final result = repository.parseImport(
      jsonEncode({'schemaVersion': 104, 'autoPlay': false}),
      current: repository.defaults,
    );
    expect(result.settings.autoPlay, isFalse);
    expect(result.settings.theme, AppThemePreference.system);
    expect(result.settings.danmakuOpacity, 0.8);
    expect(result.differentItemCount, 1);
    expect(result.ignoredItemCount, 0);
  });

  test('import skips and reports unknown and invalid items', () async {
    final result = repository.parseImport(
      jsonEncode({
        'schemaVersion': 104,
        'autoPlay': false,
        'theme': 'dark',
        'unknownSetting': 1,
        'webhook': 'https://example.com',
        'danmakuOpacity': 'not-a-number',
        'hiddenHomeTabs': ['popular', 'bogus'],
        'updateMirror': 'http://insecure.example.com',
        'preferredVideoCodec': 'vp9',
        'maxVolume': 101,
      }),
      current: repository.defaults,
    );
    expect(result.settings.autoPlay, isFalse);
    expect(result.settings.theme, AppThemePreference.dark);
    expect(result.settings.danmakuOpacity, 0.8);
    expect(result.settings.hiddenHomeTabs, isEmpty);
    expect(result.settings.updateMirror, '');
    expect(result.settings.preferredVideoCodec, VideoCodecPreference.h264);
    expect(
      result.unknownFields,
      unorderedEquals(['unknownSetting', 'webhook', 'maxVolume']),
    );
    expect(
      result.invalidFields,
      unorderedEquals([
        'danmakuOpacity',
        'hiddenHomeTabs',
        'updateMirror',
        'preferredVideoCodec',
      ]),
    );
    expect(result.ignoredItemCount, 7);
    expect(result.hasIgnoredItems, isTrue);
  });

  test('future schema version skips unknown items and reports', () async {
    final result = repository.parseImport(
      jsonEncode({
        'schemaVersion': 105,
        'theme': 'light',
        'futureToggle': true,
      }),
      current: repository.defaults.copyWith(theme: AppThemePreference.dark),
    );
    expect(result.futureVersion, isTrue);
    expect(result.schemaVersion, 105);
    expect(result.settings.theme, AppThemePreference.light);
    expect(result.unknownFields, ['futureToggle']);
    expect(result.ignoredItemCount, 1);
  });

  test('rejects malformed, non-config and invalid-version files', () async {
    Future<void> rejects(String raw, String messagePart) async {
      await expectLater(
        Future.sync(
          () => repository.parseImport(raw, current: repository.defaults),
        ),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.message,
            'message',
            contains(messagePart),
          ),
        ),
      );
    }

    await rejects('{not json', 'JSON');
    await rejects('[1, 2, 3]', '不是 BiliSail 配置文件');
    await rejects('{"foo": "bar"}', '不是 BiliSail 配置文件');
    await rejects('{"schemaVersion": 104, "foo": 1}', '不是 BiliSail 配置文件');
    await rejects('{"schemaVersion": "104", "autoPlay": false}', '版本信息无效');
    await rejects('{"schemaVersion": -1, "autoPlay": false}', '版本信息无效');
    await rejects(
      jsonEncode({'schemaVersion': 104, 'padding': 'x' * (2 * 1024 * 1024)}),
      '2 MB',
    );
  });

  test('codec recognizes every key it exports', () {
    final codec = SettingsSnapshotCodec();
    final keys = codec
        .encodeMap(codec.defaults)
        .keys
        .where((key) => key != 'schemaVersion')
        .toSet();
    expect(SettingsSnapshotCodec.knownKeys, containsAll(keys));
    expect(SettingsSnapshotCodec.knownKeys.length, keys.length);
  });

  test('import migrates legacy theme and font snapshots', () async {
    final result = repository.parseImport(
      jsonEncode({
        'schemaVersion': 61,
        'theme': 'darkAmoled',
        'font': 'harmonyOsSans',
        'autoPlay': false,
      }),
      current: repository.defaults,
    );
    expect(result.settings.theme, AppThemePreference.darkNeutral);
    expect(result.settings.font, AppFontPreference.douyinSans);
    expect(result.settings.autoPlay, isFalse);
  });
}
// 二改结束
