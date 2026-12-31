// 二改开始：设置页搜索锚点与高亮作用域
import 'package:material_ui/material_ui.dart';

class SettingsSearchScope extends InheritedWidget {
  const SettingsSearchScope({
    super.key,
    required this.keys,
    required this.highlightedId,
    required super.child,
  });

  final Map<String, GlobalKey> keys;
  final String? highlightedId;

  static SettingsSearchScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsSearchScope>();

  @override
  bool updateShouldNotify(SettingsSearchScope oldWidget) =>
      oldWidget.keys != keys || oldWidget.highlightedId != highlightedId;
}

class SettingsSearchAnchor extends StatelessWidget {
  const SettingsSearchAnchor({
    super.key,
    required this.id,
    required this.child,
  });

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = SettingsSearchScope.maybeOf(context);
    if (scope == null) return child;
    final anchorKey = scope.keys.putIfAbsent(id, GlobalKey.new);
    final highlighted = scope.highlightedId == id;
    final colors = Theme.of(context).colorScheme;
    return KeyedSubtree(
      key: anchorKey,
      child: AnimatedContainer(
        key: ValueKey('settings-search-anchor-$id'),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(
            alpha: highlighted ? .72 : 0,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}
// 二改结束
