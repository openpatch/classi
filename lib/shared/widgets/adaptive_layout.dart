import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_ui.dart';

/// One block of an [AdaptivePanes] layout.
class AdaptivePane {
  const AdaptivePane({
    required this.id,
    required this.child,
    this.side = false,
    this.priority = 0,
  });

  /// Identifies the block, so its state survives moving between the one- and
  /// two-column layout.
  final String id;
  final Widget child;

  /// Whether the block goes to the narrower side column when there is one.
  final bool side;

  /// Blocks with a higher priority come first within their column. Only used
  /// with two columns; a single column always keeps the given order.
  final int priority;
}

/// Lays blocks out in one column, or in a main and a side column where the
/// available width allows it.
class AdaptivePanes extends StatefulWidget {
  const AdaptivePanes({
    required this.panes,
    this.equalColumns = false,
    super.key,
  });

  final List<AdaptivePane> panes;

  /// Gives both columns the same width instead of favouring the main one.
  final bool equalColumns;

  @override
  State<AdaptivePanes> createState() => _AdaptivePanesState();
}

class _AdaptivePanesState extends State<AdaptivePanes> {
  final Map<String, GlobalKey> _keys = {};

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final main = [
          for (final pane in widget.panes)
            if (!pane.side) pane,
        ];
        final side = [
          for (final pane in widget.panes)
            if (pane.side) pane,
        ];
        if (constraints.maxWidth < kTwoPaneMinWidth ||
            main.isEmpty ||
            side.isEmpty) {
          return _column(widget.panes, AppSpacing.large);
        }

        final sideWidth = widget.equalColumns
            ? (constraints.maxWidth - AppSpacing.xxLarge) / 2
            : (constraints.maxWidth * 0.34).clamp(340.0, 460.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _column(_byPriority(main), AppSpacing.xxLarge)),
            const SizedBox(width: AppSpacing.xxLarge),
            SizedBox(
              width: sideWidth,
              child: _column(_byPriority(side), AppSpacing.xxLarge),
            ),
          ],
        );
      },
    );
  }

  /// A stable sort: equal priorities keep the order they were given in.
  List<AdaptivePane> _byPriority(List<AdaptivePane> panes) {
    final priorities = {for (final pane in panes) pane.priority}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      for (final priority in priorities)
        for (final pane in panes)
          if (pane.priority == priority) pane,
    ];
  }

  Widget _column(List<AdaptivePane> panes, double gap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, pane) in panes.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          KeyedSubtree(
            key: _keys.putIfAbsent(pane.id, GlobalKey.new),
            child: pane.child,
          ),
        ],
      ],
    );
  }
}

int _columnsFor(double width, double minItemWidth, double spacing) =>
    math.max(1, ((width + spacing) / (minItemWidth + spacing)).floor());

/// Lays [children] out in as many equally wide columns as fit, row by row.
///
/// For content inside another scroll view; use [AdaptiveCardList] for a
/// screen's own scrolling list.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    required this.children,
    required this.minItemWidth,
    this.spacing = AppSpacing.small,
    super.key,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(
          constraints.maxWidth,
          minItemWidth,
          spacing,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var start = 0; start < children.length; start += columns) ...[
              if (start > 0) SizedBox(height: spacing),
              _GridRow(
                columns: columns,
                spacing: spacing,
                children: children.sublist(
                  start,
                  math.min(start + columns, children.length),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A lazily built, scrolling list of cards that uses as many columns as fit.
class AdaptiveCardList extends StatelessWidget {
  const AdaptiveCardList({
    required this.itemCount,
    required this.itemBuilder,
    required this.minItemWidth,
    required this.padding,
    this.spacing = AppSpacing.medium,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double minItemWidth;
  final EdgeInsets padding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(
          constraints.maxWidth - padding.horizontal,
          minItemWidth,
          spacing,
        );
        return ListView.separated(
          padding: padding,
          itemCount: (itemCount / columns).ceil(),
          separatorBuilder: (_, _) => SizedBox(height: spacing),
          itemBuilder: (context, row) {
            final start = row * columns;
            return _GridRow(
              columns: columns,
              spacing: spacing,
              children: [
                for (
                  var index = start;
                  index < math.min(start + columns, itemCount);
                  index++
                )
                  itemBuilder(context, index),
              ],
            );
          },
        );
      },
    );
  }
}

class _GridRow extends StatelessWidget {
  const _GridRow({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) return children.single;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < columns; column++) ...[
          if (column > 0) SizedBox(width: spacing),
          Expanded(
            // Keyed like the item, so removing one does not hand its state
            // (a finished swipe, say) to the item that takes its place.
            key: column < children.length && children[column].key != null
                ? ValueKey(children[column].key)
                : null,
            child: column < children.length
                ? children[column]
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}

/// A tab bar that fills a phone's width but keeps its tabs together at the
/// start of a wide window.
///
/// Pass the app bar's [foregroundColor] when it is not the theme's, such as on
/// a bar in a group's color, so the labels stay readable.
class AdaptiveTabBar extends StatelessWidget implements PreferredSizeWidget {
  const AdaptiveTabBar({
    required this.tabs,
    this.controller,
    this.alwaysScrollable = false,
    this.foregroundColor,
    super.key,
  });

  final List<Tab> tabs;
  final TabController? controller;

  /// For more tabs than fit on a phone.
  final bool alwaysScrollable;
  final Color? foregroundColor;

  @override
  Size get preferredSize => TabBar(tabs: tabs).preferredSize;

  @override
  Widget build(BuildContext context) {
    final foreground = foregroundColor;
    final isWide = MediaQuery.sizeOf(context).width > kWideWindowMinWidth;
    final scrollable = alwaysScrollable || isWide;
    return TabBar(
      controller: controller,
      isScrollable: scrollable,
      tabAlignment: scrollable ? TabAlignment.start : null,
      // Lines the first label up with the content's edge on a wide window.
      padding: isWide ? const EdgeInsets.only(left: AppSpacing.small) : null,
      labelColor: foreground,
      unselectedLabelColor: foreground?.withValues(alpha: 0.8),
      indicatorColor: foreground,
      dividerColor: foreground == null ? null : Colors.transparent,
      tabs: tabs,
    );
  }
}
