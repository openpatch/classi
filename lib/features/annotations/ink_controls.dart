import 'package:material_ui/material_ui.dart';

/// Where the tools sit. The lower edge is the default: it is within reach on
/// a big classroom board.
enum ControlDock { left, right, bottom }

/// Size of the editor's icon buttons.
class ControlMetrics {
  const ControlMetrics(this.extent);

  /// Width and height of a button.
  final double extent;

  static const normal = ControlMetrics(40);

  /// For fingers on a classroom board.
  static const large = ControlMetrics(52);

  double get icon => extent * .5;

  /// Padding between the buttons and the edge of their bar or panel.
  static const padding = 4.0;
  static const gap = 8.0;
}

/// Hands the [metrics] to the controls below.
class ControlScope extends InheritedWidget {
  const ControlScope({required this.metrics, required super.child, super.key});
  final ControlMetrics metrics;

  static ControlMetrics of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ControlScope>()?.metrics ??
      ControlMetrics.normal;

  @override
  bool updateShouldNotify(ControlScope old) =>
      old.metrics.extent != metrics.extent;
}

/// One square icon button. [accent] underlines the icon, showing the color
/// a tool draws with.
class ControlButton extends StatelessWidget {
  const ControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.accent,
    this.selected = false,
    super.key,
  });

  final String tooltip;
  final Widget icon;
  final Color? accent;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final metrics = ControlScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        excludeSemantics: true,
        onTap: onPressed,
        child: SizedBox.square(
          dimension: metrics.extent,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Material(
              color: selected ? scheme.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: metrics.icon,
                    color: !enabled
                        ? scheme.onSurface.withValues(alpha: .38)
                        : selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      icon,
                      if (accent case final accent?)
                        Container(
                          width: metrics.icon,
                          height: 4,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(
                              color: scheme.outlineVariant,
                              width: .5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A floating rounded panel.
class ControlPanel extends StatelessWidget {
  const ControlPanel({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 3,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(ControlMetrics.padding),
        child: child,
      ),
    );
  }
}

/// A thin line between groups of buttons laid out along [axis].
class ControlDivider extends StatelessWidget {
  const ControlDivider({this.axis = Axis.horizontal, super.key});
  final Axis axis;

  static const extent = 9.0;

  @override
  Widget build(BuildContext context) {
    final across = ControlScope.of(context).extent * .55;
    final horizontal = axis == Axis.horizontal;
    return Container(
      width: horizontal ? 1 : across,
      height: horizontal ? across : 1,
      margin: horizontal
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.symmetric(vertical: 4),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

/// Places a popup beside the bar, centered on the button at [anchor] as far
/// as the edges allow.
class ToolPopupLayout extends SingleChildLayoutDelegate {
  const ToolPopupLayout({required this.dock, required this.anchor});
  final ControlDock dock;

  /// Center of the button along the bar.
  final double anchor;

  static const _gap = ControlMetrics.gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(const EdgeInsets.all(_gap));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double along(double space, double extent) => (anchor - extent / 2).clamp(
      _gap,
      (space - extent - _gap).clamp(_gap, double.infinity),
    );
    return switch (dock) {
      ControlDock.bottom => Offset(
        along(size.width, childSize.width),
        size.height - childSize.height - _gap,
      ),
      ControlDock.left => Offset(_gap, along(size.height, childSize.height)),
      ControlDock.right => Offset(
        size.width - childSize.width - _gap,
        along(size.height, childSize.height),
      ),
    };
  }

  @override
  bool shouldRelayout(ToolPopupLayout old) =>
      old.dock != dock || old.anchor != anchor;
}

/// A round ink color. The ring and check mark keep the choice visible from
/// the back of a classroom.
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {this.selected = false, super.key});

  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = ControlScope.of(context).extent * .7;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          width: 2,
          color: selected ? scheme.primary : Colors.transparent,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: selected
            ? Icon(
                Icons.check,
                size: size * .5,
                color: color.computeLuminance() > .4
                    ? Colors.black
                    : Colors.white,
              )
            : null,
      ),
    );
  }
}
