import 'package:bilisail/domain/request_cancellation.dart';
import 'package:bilisail/features/search/application/search_discovery_controller.dart';
import 'package:bilisail/features/search/domain/search_discovery_repository.dart';
import 'package:bilisail/features/search/presentation/search_discovery_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final trendingFirst in [false, true]) {
    testWidgets('trendingFirst=$trendingFirst orders both sections', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchDiscoveryRepositoryProvider.overrideWithValue(_Repository()),
            searchHistoryRecordingWriterProvider.overrideWith(
              (ref) => (_) async {},
            ),
            searchTrendingFirstProvider.overrideWith((ref) => trendingFirst),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SearchDiscoveryPanel(
                controller: controller,
                onSearch: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final historyTitle = tester.getTopLeft(find.text('搜索历史')).dy;
      final trendingTitle = tester.getTopLeft(find.text('热搜')).dy;
      final recording = tester
          .getTopLeft(find.byKey(const ValueKey('search-history-recording')))
          .dy;
      if (trendingFirst) {
        expect(trendingTitle, lessThan(historyTitle));
        expect(historyTitle, lessThan(recording));
      } else {
        expect(historyTitle, lessThan(trendingTitle));
        expect(recording, lessThan(trendingTitle));
      }
      expect(find.byKey(const ValueKey('search-trend-0')), findsOneWidget);
    });
  }
}

final class _Repository implements SearchDiscoveryRepository {
  @override
  Future<List<String>> loadHistory(String scope) async => ['历史'];

  @override
  Future<void> saveHistory(String scope, List<String> history) async {}

  @override
  Future<List<String>> loadSuggestions(
    String query,
    RequestCancellation cancellation,
  ) async => const [];

  @override
  Future<List<SearchTrend>> loadTrending(
    RequestCancellation cancellation,
  ) async => [const SearchTrend(keyword: '热搜词', label: '展示热搜')];
}
