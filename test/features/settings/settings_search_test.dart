// 二改开始：设置页搜索测试
import 'package:bilisail/core/presentation/television_scope.dart';
import 'package:bilisail/features/settings/application/settings_controller.dart';
import 'package:bilisail/features/settings/domain/settings_category.dart';
import 'package:bilisail/features/settings/presentation/settings_screen.dart';
import 'package:bilisail/features/settings/presentation/settings_search_index.dart';
import 'package:bilisail/shared/ui/app_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/memory_settings_repository.dart';

Future<MemorySettingsRepository> _pumpSettings(
  WidgetTester tester, {
  required Size size,
  SettingsCategory? category,
  bool tv = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final repository = MemorySettingsRepository();
  Widget app = MaterialApp(
    builder: AppNoticeHost.builder,
    home: Scaffold(body: SettingsScreen(category: category)),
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
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      child: app,
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Color? _anchorColor(WidgetTester tester, String id) {
  final container = tester.widget<AnimatedContainer>(
    find.byKey(ValueKey('settings-search-anchor-$id')),
  );
  final decoration = container.decoration as BoxDecoration?;
  return decoration?.color;
}

void main() {
  test('searchSettings matches title, group, category and aliases', () {
    expect(searchSettings('   '), isEmpty);
    expect(searchSettings('弹幕偏移').map((e) => e.id), contains('danmaku.offset'));
    expect(
      searchSettings('WIFI').map((e) => e.id),
      contains('quality.videoWifi'),
    );
    expect(
      searchSettings('空降助手').map((e) => e.category),
      contains(SettingsCategory.sponsorBlock),
    );
    expect(
      searchSettings('wifi 清晰度').map((e) => e.id),
      contains('quality.videoWifi'),
    );
    expect(searchSettings('完全不存在的设置词'), isEmpty);
  });

  testWidgets('narrow phone shows search on index and hides it in detail', (
    tester,
  ) async {
    await _pumpSettings(tester, size: const Size(400, 800));
    expect(find.byKey(const ValueKey('settings-search-field')), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('settings-category-appearance')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-search-field')), findsNothing);
  });

  testWidgets('wide layout keeps search visible in category detail', (
    tester,
  ) async {
    await _pumpSettings(
      tester,
      size: const Size(1200, 800),
      category: SettingsCategory.appearance,
    );
    expect(find.byKey(const ValueKey('settings-search-field')), findsOneWidget);
  });

  testWidgets('Android TV hides search even on wide layout', (tester) async {
    await _pumpSettings(tester, size: const Size(1280, 720), tv: true);
    expect(find.byKey(const ValueKey('settings-search-field')), findsNothing);
    expect(find.text('搜索设置项'), findsNothing);
  });

  testWidgets('typing shows matching results and empty-state prompt', (
    tester,
  ) async {
    await _pumpSettings(tester, size: const Size(400, 900));
    final field = find.byKey(const ValueKey('settings-search-field'));
    await tester.enterText(field, '弹幕偏移');
    await tester.pump();
    expect(
      find.byKey(const ValueKey('settings-search-result-danmaku.offset')),
      findsOneWidget,
    );
    expect(find.text('弹幕 · 弹幕显示'), findsOneWidget);

    await tester.enterText(field, '完全不存在的设置词');
    await tester.pump();
    expect(find.byKey(const ValueKey('settings-search-empty')), findsOneWidget);
    expect(find.text('未找到相关设置'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-search-result-danmaku.offset')),
      findsNothing,
    );
  });

  testWidgets('tapping a result switches category, scrolls and highlights', (
    tester,
  ) async {
    await _pumpSettings(tester, size: const Size(400, 800));
    await tester.enterText(
      find.byKey(const ValueKey('settings-search-field')),
      '弹幕偏移',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('settings-search-result-danmaku.offset')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-search-field')), findsNothing);
    expect(
      find.byKey(const ValueKey('settings-search-result-danmaku.offset')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('settings-search-anchor-danmaku.offset')),
      findsOneWidget,
    );
    final rect = tester.getRect(
      find.byKey(const ValueKey('settings-search-anchor-danmaku.offset')),
    );
    expect(rect.top, lessThan(800));
    expect(rect.bottom, greaterThan(0));
    expect(_anchorColor(tester, 'danmaku.offset')!.a, greaterThan(.5));

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_anchorColor(tester, 'danmaku.offset')!.a, lessThan(.05));
  });

  testWidgets('hidden conditional item falls back to a parent setting', (
    tester,
  ) async {
    await _pumpSettings(tester, size: const Size(400, 800));
    await tester.enterText(
      find.byKey(const ValueKey('settings-search-field')),
      'Chromium 动画类型',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(
        const ValueKey('settings-search-result-shortcuts.chromiumCurve'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const ValueKey('settings-search-anchor-shortcuts.chromiumCurve'),
      ),
      findsNothing,
    );
    expect(
      find.byKey(
        const ValueKey('settings-search-anchor-shortcuts.wheelScrollAnimation'),
      ),
      findsOneWidget,
    );
    expect(
      _anchorColor(tester, 'shortcuts.wheelScrollAnimation')!.a,
      greaterThan(.5),
    );
    expect(find.textContaining('当前条件下未显示'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
  });
}
// 二改结束
