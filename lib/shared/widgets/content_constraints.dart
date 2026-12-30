import 'package:flutter/widgets.dart';

import '../theme/app_ui.dart';

/// Centres [child] horizontally and constrains its width to [maxWidth],
/// preventing content from stretching uncomfortably wide
/// on desktop and large-tablet screens.
class ContentConstraints extends StatelessWidget {
  const ContentConstraints({
    required this.child,
    this.maxWidth = kContentMaxWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
