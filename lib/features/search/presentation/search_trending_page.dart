// 二改开始：搜索页热搜增强
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/search_discovery_controller.dart';
import '../domain/search_discovery_repository.dart';

final class SearchTrendingPage extends ConsumerStatefulWidget {
  const SearchTrendingPage({super.key});

  @override
  ConsumerState<SearchTrendingPage> createState() => _SearchTrendingPageState();
}

final class _SearchTrendingPageState extends ConsumerState<SearchTrendingPage> {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        unawaited(
          ref.read(searchDiscoveryControllerProvider.notifier).loadTrending(),
        );
      }
    });
  }

  Future<void> _refresh() async {
    if (_refreshing ||
        ref.read(searchDiscoveryControllerProvider).trending.isLoading) {
      return;
    }
    setState(() => _refreshing = true);
    try {
      await ref
          .read(searchDiscoveryControllerProvider.notifier)
          .loadTrending(force: true);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchDiscoveryControllerProvider);
    final loading = _refreshing || state.trending.isLoading;
    return Scaffold(
      key: const ValueKey('search-trending-page'),
      appBar: AppBar(
        leading: Tooltip(
          message: '返回',
          child: Semantics(
            button: true,
            label: '返回',
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ),
        title: const Text('bilibili 热搜'),
        actions: [
          Tooltip(
            message: '刷新热搜',
            child: Semantics(
              button: true,
              label: '刷新热搜',
              child: IconButton(
                onPressed: loading ? null : () => unawaited(_refresh()),
                icon: loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: state.trending.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('热搜暂时无法加载'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: loading ? null : () => unawaited(_refresh()),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              const _TrendingHero(),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('暂无热搜')),
                )
              else
                for (var index = 0; index < items.length; index++)
                  _TrendingRow(
                    index: index,
                    item: items[index],
                    onTap: () => Navigator.pop(context, items[index].keyword),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _TrendingHero extends StatelessWidget {
  const _TrendingHero();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
    child: AspectRatio(
      aspectRatio: 1125 / 528,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4E7CFF), Color(0xFF8A5CF6)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              right: 8,
              bottom: -18,
              child: Icon(Icons.search, size: 160, color: Color(0x2EFFFFFF)),
            ),
            const Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search, color: Colors.white, size: 34),
                  SizedBox(width: 10),
                  Text(
                    'bilibili 热搜',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _TrendingRow extends StatelessWidget {
  const _TrendingRow({
    required this.index,
    required this.item,
    required this.onTap,
  });

  final int index;
  final SearchTrend item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = index < 3;
    return InkWell(
      key: ValueKey('search-trending-item-$index'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '${index + 1}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: top
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: top ? FontWeight.w800 : FontWeight.w500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            if (item.badge case final badge?) ...[
              const SizedBox(width: 8),
              SearchTrendBadge(badge: badge),
            ],
          ],
        ),
      ),
    );
  }
}

final class SearchTrendBadge extends StatelessWidget {
  const SearchTrendBadge({super.key, required this.badge});

  final String badge;

  @override
  Widget build(BuildContext context) {
    final color = switch (badge) {
      '热' => const Color(0xFFFF5722),
      '新' => const Color(0xFFFF8C00),
      '梗' => const Color(0xFFE91E63),
      _ => Theme.of(context).colorScheme.primary,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          badge,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

// 二改结束
