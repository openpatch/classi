import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const double xSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double xLarge = 20;
  static const double xxLarge = 24;
}

abstract final class AppRadii {
  static const double small = 12;
  static const double medium = 16;
  static const double large = 20;
  static const double xLarge = 24;
  static const double pill = 999;
}

/// Maximum content width for centred, readable layouts on wide screens:
/// forms, reports and other single-column content.
const double kContentMaxWidth = 900;

/// Maximum content width for a single column of tables and charts, which
/// read well at more than [kContentMaxWidth].
const double kDataContentMaxWidth = 1120;

/// Maximum content width for screens that lay their content out in several
/// columns.
const double kWideContentMaxWidth = 1520;

/// Window width above which the app is navigated by a side rail and spaced
/// for a desktop or tablet instead of a phone.
const double kWideWindowMinWidth = 700;

/// Content width from which a screen shows two panes side by side.
const double kTwoPaneMinWidth = 840;

const EdgeInsets appScreenPadding = EdgeInsets.fromLTRB(
  AppSpacing.large,
  AppSpacing.xLarge,
  AppSpacing.large,
  AppSpacing.xxLarge,
);

/// The padding around a scrolling screen's content: tighter on phones, roomier
/// on wide windows.
///
/// Set [hasFab] when a floating action button hovers over the content, so the
/// last item can be scrolled clear of it.
EdgeInsets screenPadding(BuildContext context, {bool hasFab = false}) {
  final isWide = MediaQuery.sizeOf(context).width > kWideWindowMinWidth;
  final padding = isWide
      ? const EdgeInsets.all(AppSpacing.xxLarge)
      : const EdgeInsets.all(AppSpacing.large);
  return hasFab ? padding.copyWith(bottom: _fabClearance) : padding;
}

/// An extended floating action button (56) with a margin (16) on both sides.
const double _fabClearance = 88;

const EdgeInsets appCardPadding = EdgeInsets.all(AppSpacing.xLarge);

const EdgeInsets appSurfaceTilePadding = EdgeInsets.symmetric(
  horizontal: AppSpacing.large,
  vertical: AppSpacing.small,
);
