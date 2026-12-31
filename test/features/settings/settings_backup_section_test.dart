// 二改开始：设置配置的备份与导入导出界面测试
import 'dart:convert';

import 'package:bilisail/core/platform/settings_file_storage.dart';
import 'package:bilisail/core/presentation/television_scope.dart';
import 'package:bilisail/domain/app_failure.dart';
import 'package:bilisail/features/settings/application/app_update_controller.dart';
import 'package:bilisail/features/settings/application/settings_backup_controller.dart';
import 'package:bilisail/features/settings/application/settings_controller.dart';
import 'package:bilisail/features/settings/domain/app_settings.dart';
import 'package:bilisail/features/settings/domain/app_update.dart';
import 'package:bilisail/features/settings/domain/settings_backup.dart';
import 'package:bilisail/features/settings/domain/settings_category.dart';
import 'package:bilisail/features/settings/presentation/settings_backup_section.dart';
import 'package:bilisail/features/settings/presentation/settings_screen.dart';
import 'package:bilisail/features/settings/presentation/settings_search_index.dart';
import 'package:bilisail/shared/ui/app_notice.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/memory_settings_repository.dart';

class _FakeBackupRepository implements SettingsBackupRepository {
  final List<SettingsBackup> backups = [];
  var _nextId = 1;
  AppSettings? restoreTarget;
  SettingsImportResult? importResult;
  Object? createError;
  Object? importError;
  String? restoreId;
  String? exportedForTheme;
  String? parseRaw;

  @override
  Future<List<SettingsBackup>> listBackups() async =>
      List.unmodifiable(backups);

  @override
  Future<SettingsBackup> createBackup(AppSettings settings) async {
    if (createError case final error?) throw error;
    final createdAt = DateTime(2026, 12, 31, 10, _nextId);
    final backup = SettingsBackup(
      id: 'b${_nextId++}',
      createdAt: createdAt,
      schemaVersion: 104,
      snapshot: const {},
    );
    backups.insert(0, backup);
    return backup;
  }

  @override
  Future<void> deleteBackup(String id) async {
    backups.removeWhere((item) => item.id == id);
  }

  @override
  Future<AppSettings> restoreBackup(String id) async {
    restoreId = id;
    final target = restoreTarget;
    if (target == null) {
      throw const AppFailure(AppFailureKind.storage, '备份不存在或已被删除');
    }
    return target;
  }

  @override
  String exportJson(AppSettings settings) {
    exportedForTheme = settings.theme.name;
    return jsonEncode({'schemaVersion': 104, 'theme': settings.theme.name});
  }

  @override
  String exportFileName(DateTime createdAt) =>
      'BiliSail-settings-${createdAt.millisecondsSinceEpoch}.json';

  @override
  SettingsImportResult parseImport(
    String rawJson, {
    required AppSettings current,
  }) {
    parseRaw = rawJson;
    if (importError case final error?) throw error;
    return importResult!;
  }
}

class _FakeFileStorage extends SettingsFileStorage {
  _FakeFileStorage();
  String? pickText;
  bool pickCalled = false;
  String saveResult = 'Download/BiliSail/settings/BiliSail-settings-123.json';
  Uint8List? savedBytes;
  String? savedName;

  @override
  Future<String?> pickJsonText() async {
    pickCalled = true;
    return pickText;
  }

  @override
  Future<String> save(Uint8List bytes, String name) async {
    savedBytes = bytes;
    savedName = name;
    return saveResult;
  }
}

void main() {
  Future<
    ({
      MemorySettingsRepository settings,
      _FakeBackupRepository backups,
      _FakeFileStorage files,
    })
  >
  pumpSection(WidgetTester tester, {AppSettings? initial}) async {
    final settings = MemorySettingsRepository()
      ..value = initial ?? const AppSettings.defaults();
    final backups = _FakeBackupRepository();
    final files = _FakeFileStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          settingsBackupRepositoryProvider.overrideWithValue(backups),
          settingsFileStorageProvider.overrideWithValue(files),
        ],
        child: MaterialApp(
          builder: AppNoticeHost.builder,
          home: const Scaffold(
            body: SingleChildScrollView(child: SettingsBackupSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (settings: settings, backups: backups, files: files);
  }

  Future<void> pumpAbout(
    WidgetTester tester, {
    required TargetPlatform platform,
    bool tv = false,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = MemorySettingsRepository();
    final backups = _FakeBackupRepository();
    final files = _FakeFileStorage();
    Widget app = MaterialApp(
      builder: AppNoticeHost.builder,
      home: const Scaffold(
        body: SettingsScreen(category: SettingsCategory.about),
      ),
    );
    if (tv) {
      app = TelevisionScope(
        enabled: true,
        economy: false,
        safeInsetPercent: 4,
        abis: const ['arm64-v8a'],
        chooseMode: () {},
        offerMode: null,
        child: app,
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          settingsBackupRepositoryProvider.overrideWithValue(backups),
          settingsFileStorageProvider.overrideWithValue(files),
          installedAppVersionProvider.overrideWith(
            (_) async => AppVersion.tryParse('1.0.0+7')!,
          ),
        ],
        child: app,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('creates, lists, restores and deletes backups', (tester) async {
    final ctx = await pumpSection(tester);
    expect(find.text('暂无备份，点击「立即备份」保存当前设置'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-backup-create')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(ctx.backups.backups, hasLength(1));
    expect(find.text('已备份当前设置'), findsOneWidget);
    expect(find.text('备份于 2026-12-31 10:01'), findsOneWidget);
    expect(find.text('配置版本 104'), findsOneWidget);
    await tester.pumpAndSettle();

    ctx.backups.restoreTarget = const AppSettings.defaults().copyWith(
      autoPlay: false,
      theme: AppThemePreference.dark,
    );
    await tester.tap(find.byKey(const ValueKey('settings-backup-restore-b1')));
    await tester.pumpAndSettle();
    expect(find.text('恢复备份'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '覆盖并恢复'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(ctx.backups.restoreId, 'b1');
    expect(ctx.settings.value.autoPlay, isFalse);
    expect(ctx.settings.value.theme, AppThemePreference.dark);
    expect(find.text('已恢复备份'), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings-backup-delete-b1')));
    await tester.pumpAndSettle();
    expect(find.text('删除备份'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(ctx.backups.backups, isEmpty);
    expect(find.text('已删除备份'), findsOneWidget);
    expect(find.text('暂无备份，点击「立即备份」保存当前设置'), findsOneWidget);
  });

  testWidgets('backup failure shows an error notice', (tester) async {
    final ctx = await pumpSection(tester);
    ctx.backups.createError = const AppFailure(
      AppFailureKind.storage,
      '最多保留 10 份备份，请先删除旧备份',
    );
    await tester.tap(find.byKey(const ValueKey('settings-backup-create')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('最多保留 10 份备份，请先删除旧备份'), findsOneWidget);
    expect(ctx.backups.backups, isEmpty);
  });

  testWidgets('exports JSON and shows the saved path', (tester) async {
    final ctx = await pumpSection(
      tester,
      initial: const AppSettings.defaults().copyWith(
        theme: AppThemePreference.dark,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('settings-export')));
    await tester.pumpAndSettle();
    expect(ctx.files.savedBytes, isNotNull);
    expect(utf8.decode(ctx.files.savedBytes!), contains('"schemaVersion":104'));
    expect(
      ctx.files.savedName,
      matches(RegExp(r'^BiliSail-settings-[0-9]+\.json$')),
    );
    expect(find.text('配置已导出'), findsOneWidget);
    expect(
      find.textContaining(
        'Download/BiliSail/settings/BiliSail-settings-123.json',
      ),
      findsOneWidget,
    );
    expect(find.text('复制位置'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '完成'));
    await tester.pumpAndSettle();
    expect(find.text('配置已导出'), findsNothing);
  });

  testWidgets('cancelled import picker does nothing', (tester) async {
    final ctx = await pumpSection(tester);
    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
    expect(ctx.files.pickCalled, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
    expect(ctx.settings.value, const AppSettings.defaults());
  });

  testWidgets('import error shows a clear notice', (tester) async {
    final ctx = await pumpSection(tester);
    ctx.files.pickText = '{bad';
    ctx.backups.importError = const AppFailure(
      AppFailureKind.storage,
      '配置文件不是有效的 JSON，无法导入',
    );
    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('配置文件不是有效的 JSON，无法导入'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('import confirms overwrite, applies and reports ignored items', (
    tester,
  ) async {
    final ctx = await pumpSection(tester);
    ctx.files.pickText =
        '{"schemaVersion":104,"theme":"dark","checkPrereleaseUpdates":true}';
    ctx.backups.importResult = SettingsImportResult(
      settings: const AppSettings.defaults().copyWith(
        theme: AppThemePreference.dark,
        checkPrereleaseUpdates: true,
        autoPlay: false,
      ),
      schemaVersion: 104,
      differentItemCount: 3,
      unknownFields: const ['futureKey'],
      invalidFields: const ['badKey'],
      futureVersion: false,
    );
    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
    expect(ctx.backups.parseRaw, ctx.files.pickText);
    expect(find.widgetWithText(AlertDialog, '导入配置'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('导入将覆盖当前全部设置'),
      ),
      findsOneWidget,
    );
    expect(find.text('有 3 项设置与当前不同，将被覆盖。'), findsOneWidget);
    expect(find.text('将忽略 2 项无法识别的设置。'), findsOneWidget);

    // Cancel keeps current settings untouched.
    await tester.tap(find.widgetWithText(TextButton, '取消'));
    await tester.pumpAndSettle();
    expect(ctx.settings.value, const AppSettings.defaults());
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '覆盖并导入'));
    await tester.pumpAndSettle();
    expect(ctx.settings.value.theme, AppThemePreference.dark);
    expect(ctx.settings.value.checkPrereleaseUpdates, isTrue);
    expect(ctx.settings.value.autoPlay, isFalse);
    expect(find.text('导入完成'), findsOneWidget);
    expect(find.textContaining('已导入配置，已忽略 2 项无法识别的设置'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '完成'));
    await tester.pumpAndSettle();
    expect(find.text('导入完成'), findsNothing);
  });

  testWidgets('future version import warns and reports skipped items', (
    tester,
  ) async {
    final ctx = await pumpSection(tester);
    ctx.files.pickText = '{"schemaVersion":105,"autoPlay":false}';
    ctx.backups.importResult = SettingsImportResult(
      settings: const AppSettings.defaults().copyWith(autoPlay: false),
      schemaVersion: 105,
      differentItemCount: 1,
      unknownFields: const ['futureToggle'],
      invalidFields: const [],
      futureVersion: true,
    );
    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
    expect(find.textContaining('该文件来自更高版本（版本 105）'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '覆盖并导入'));
    await tester.pumpAndSettle();
    expect(find.textContaining('已忽略 1 项无法识别的设置'), findsOneWidget);
    expect(find.textContaining('文件版本 105 高于当前版本'), findsOneWidget);
  });

  test('settings search index includes backup and migration entries', () {
    expect(searchSettings('备份').map((e) => e.id), contains('about.backup'));
    expect(
      searchSettings('导出配置').map((e) => e.id),
      contains('about.exportSettings'),
    );
    expect(
      searchSettings('导入配置').map((e) => e.id),
      contains('about.importSettings'),
    );
    expect(
      searchSettings('备份与迁移').map((e) => e.id),
      containsAll([
        'about.backup',
        'about.exportSettings',
        'about.importSettings',
      ]),
    );
    final backupEntry = settingsSearchEntries.firstWhere(
      (entry) => entry.id == 'about.backup',
    );
    expect(backupEntry.category, SettingsCategory.about);
    expect(backupEntry.group, '备份与迁移');
  });

  testWidgets('entry shows on Android phone and hides on TV and desktop', (
    tester,
  ) async {
    await pumpAbout(tester, platform: TargetPlatform.android);
    expect(find.text('备份与迁移'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-backup-create')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('settings-export')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-import')), findsOneWidget);

    await pumpAbout(tester, platform: TargetPlatform.android, tv: true);
    expect(find.text('备份与迁移'), findsNothing);
    expect(find.byKey(const ValueKey('settings-backup-create')), findsNothing);

    await pumpAbout(tester, platform: TargetPlatform.windows);
    expect(find.text('备份与迁移'), findsNothing);
  });

  testWidgets('Android search finds and navigates to backup entry', (
    tester,
  ) async {
    await pumpAbout(tester, platform: TargetPlatform.android);
    final field = find.byKey(const ValueKey('settings-search-field'));
    expect(field, findsOneWidget);
    await tester.enterText(field, '导入配置');
    await tester.pump();
    final result = find.byKey(
      const ValueKey('settings-search-result-about.importSettings'),
    );
    expect(result, findsOneWidget);
    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settings-search-anchor-about.importSettings')),
      findsOneWidget,
    );
  });
}
// 二改结束
