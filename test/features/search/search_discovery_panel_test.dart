// 二改开始：搜索页热搜增强
import 'dart:async';

import '../../support/material_tooltip_finder.dart';

import 'package:bilisail/domain/request_cancellation.dart';
import 'package:bilisail/features/search/application/search_discovery_controller.dart';
import 'package:bilisail/features/search/domain/search_discovery_repository.dart';
import 'package:bilisail/features/search/presentation/search_discovery_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('search page setting swaps history and trending sections', (
    tester,
  ) async {
    final repository = _Repository();
    final trendingFirst = StateProvider<bool>((ref) => false);
    await _mount(
      tester,
      repository: repository,
      trendingFirst: trendingFirst,
      trendingHidden: StateProvider<bool>((ref) => false),
      hiddenWrites: [],
      calls: [],
    );
    expect(
      tester.getTopLeft(find.text('搜索历史')).dy,
      lessThan(tester.getTopLeft(find.text('热搜')).dy),
    );
    ProviderScope.containerOf(tester.element(find.byType(SearchDiscoveryPanel)))
            .read(trendingFirst.notifier)
            .state =
        true;
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('热搜')).dy,
      lessThan(tester.getTopLeft(find.text('搜索历史')).dy),
    );
  });

  testWidgets('trending actions expose tooltips and semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _mount(
        tester,
        repository: _Repository(),
        trendingFirst: StateProvider<bool>((ref) => false),
        trendingHidden: StateProvider<bool>((ref) => false),
        hiddenWrites: [],
        calls: [],
      );
      for (final label in ['展开全部热搜', '刷新热搜', '隐藏热搜']) {
        expect(findMaterialTooltip(label), findsOneWidget);
        expect(find.bySemanticsLabel(label), findsOneWidget);
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('expanding shows the complete ranking and returns a keyword', (
    tester,
  ) async {
    final calls = <String>[];
    final repository = _Repository(
      trends: [
        for (var i = 0; i < 15; i++)
          SearchTrend(
            keyword: '词$i',
            label: '展示词$i',
            badge: i == 0 ? '热' : (i == 1 ? '新' : null),
          ),
      ],
    );
    await _mount(
      tester,
      repository: repository,
      trendingFirst: StateProvider<bool>((ref) => false),
      trendingHidden: StateProvider<bool>((ref) => false),
      hiddenWrites: [],
      calls: calls,
      height: 1600,
    );
    expect(find.byKey(const ValueKey('search-trend-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-trend-10')), findsNothing);
    await tester.tap(findMaterialTooltip('展开全部热搜'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-trending-page')), findsOneWidget);
    expect(find.text('bilibili 热搜'), findsNWidgets(2));
    expect(findMaterialTooltip('返回'), findsOneWidget);
    expect(findMaterialTooltip('刷新热搜'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('search-trending-item-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('search-trending-item-14')),
      findsOneWidget,
    );
    expect(find.text('展示词14'), findsOneWidget);
    expect(find.text('热'), findsOneWidget);
    expect(find.text('新'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('search-trending-item-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-trending-page')), findsNothing);
    expect(calls, ['词0']);
  });

  testWidgets('refresh forces a load and prevents duplicate triggers', (
    tester,
  ) async {
    final repository = _Repository(
      trends: [const SearchTrend(keyword: '旧词', label: '旧热搜')],
    );
    await _mount(
      tester,
      repository: repository,
      trendingFirst: StateProvider<bool>((ref) => false),
      trendingHidden: StateProvider<bool>((ref) => false),
      hiddenWrites: [],
      calls: [],
    );
    expect(repository.trendCalls, 1);
    expect(find.text('旧热搜'), findsOneWidget);
    final pending = Completer<List<SearchTrend>>();
    repository.pendingTrending = pending;
    await tester.tap(findMaterialTooltip('刷新热搜'));
    await tester.pump();
    expect(repository.trendCalls, 2);
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    await tester.tap(findMaterialTooltip('刷新热搜'));
    await tester.pump();
    expect(repository.trendCalls, 2);
    pending.complete([const SearchTrend(keyword: '新词', label: '新热搜')]);
    await tester.pumpAndSettle();
    expect(repository.trendCalls, 2);
    expect(find.text('新热搜'), findsOneWidget);
    expect(find.text('旧热搜'), findsNothing);
  });

  testWidgets('hiding collapses trending and the eye action restores it', (
    tester,
  ) async {
    final repository = _Repository();
    final trendingHidden = StateProvider<bool>((ref) => false);
    final hiddenWrites = <bool>[];
    await _mount(
      tester,
      repository: repository,
      trendingFirst: StateProvider<bool>((ref) => false),
      trendingHidden: trendingHidden,
      hiddenWrites: hiddenWrites,
      calls: [],
    );
    expect(find.text('展示热搜'), findsOneWidget);
    await tester.tap(findMaterialTooltip('隐藏热搜'));
    await tester.pumpAndSettle();
    expect(hiddenWrites, [true]);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(SearchDiscoveryPanel)),
      ).read(trendingHidden),
      isTrue,
    );
    expect(find.text('已隐藏热搜'), findsOneWidget);
    expect(find.text('展示热搜'), findsNothing);
    expect(findMaterialTooltip('隐藏热搜'), findsNothing);
    expect(findMaterialTooltip('展开全部热搜'), findsNothing);
    expect(findMaterialTooltip('刷新热搜'), findsNothing);
    expect(findMaterialTooltip('显示热搜'), findsOneWidget);
    expect(find.byIcon(Icons.visibility), findsOneWidget);
    await tester.tap(findMaterialTooltip('显示热搜'));
    await tester.pumpAndSettle();
    expect(hiddenWrites, [true, false]);
    expect(find.text('已隐藏热搜'), findsNothing);
    expect(find.text('展示热搜'), findsOneWidget);
    expect(findMaterialTooltip('隐藏热搜'), findsOneWidget);
  });

  testWidgets('persisted hidden state starts collapsed and can be restored', (
    tester,
  ) async {
    final hiddenWrites = <bool>[];
    await _mount(
      tester,
      repository: _Repository(),
      trendingFirst: StateProvider<bool>((ref) => false),
      trendingHidden: StateProvider<bool>((ref) => true),
      hiddenWrites: hiddenWrites,
      calls: [],
    );
    expect(find.text('已隐藏热搜'), findsOneWidget);
    expect(find.text('展示热搜'), findsNothing);
    expect(findMaterialTooltip('显示热搜'), findsOneWidget);
    await tester.tap(findMaterialTooltip('显示热搜'));
    await tester.pumpAndSettle();
    expect(hiddenWrites, [false]);
    expect(find.text('已隐藏热搜'), findsNothing);
    expect(find.text('展示热搜'), findsOneWidget);
  });
}

Future<void> _mount(
  WidgetTester tester, {
  required _Repository repository,
  required StateProvider<bool> trendingFirst,
  required StateProvider<bool> trendingHidden,
  required List<bool> hiddenWrites,
  required List<String> calls,
  double height = 800,
}) async {
  tester.view.physicalSize = Size(800, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        searchDiscoveryRepositoryProvider.overrideWithValue(repository),
        searchTrendingFirstProvider.overrideWith(
          (ref) => ref.watch(trendingFirst),
        ),
        searchTrendingHiddenProvider.overrideWith(
          (ref) => ref.watch(trendingHidden),
        ),
        searchTrendingHiddenWriterProvider.overrideWith(
          (ref) => (hidden) async {
            hiddenWrites.add(hidden);
            ref.read(trendingHidden.notifier).state = hidden;
          },
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SearchDiscoveryPanel(
            controller: controller,
            onSearch: calls.add,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _Repository implements SearchDiscoveryRepository {
  _Repository({List<SearchTrend>? trends})
    : trends = trends ?? [const SearchTrend(keyword: '查询词', label: '展示热搜')];

  List<String> history = ['历史词'];
  List<SearchTrend> trends;
  int trendCalls = 0;
  Completer<List<SearchTrend>>? pendingTrending;

  @override
  Future<List<String>> loadHistory(String scope) async => history;

  @override
  Future<void> saveHistory(String scope, List<String> history) async {
    this.history = history;
  }

  @override
  Future<List<String>> loadSuggestions(
    String query,
    RequestCancellation cancellation,
  ) async => const [];

  @override
  Future<List<SearchTrend>> loadTrending(RequestCancellation cancellation) {
    trendCalls++;
    if (pendingTrending case final pending?) {
      pendingTrending = null;
      return pending.future;
    }
    return Future.value(trends);
  }
}

// 二改结束
