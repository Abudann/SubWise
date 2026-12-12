/// Consistent 4dp spacing, gutter, and border-radius scale.
///
/// Follows the Warm Editorial Ledger spacing rhythm defined in `DESIGN.md`.
abstract final class AppSpacing {
  // -- Base Spacing --
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double gutter = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // -- Specific Use Cases --
  static const double cardPadding = 16;
  static const double heroPadding = 20;
  static const double sectionGap = 24;
  static const double screenPadding = 20;
  static const double listItemSpacing = 12;

  // -- Border Radius --
  static const double radiusSm = 8;
  static const double radiusInput = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusFull = 100;
}
