import 'package:material_ui/material_ui.dart';

/// Design tokens. See design-system/MASTER.md.
abstract final class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Space below scrolling lists so the FAB never covers the last row.
  static const fabClearance = 96.0;
}

abstract final class Radii {
  /// Text fields and small surfaces.
  static const card = 12.0;

  /// Cards and grouped tiles (Material 3 Expressive uses larger corners).
  static const large = 20.0;
}

const _seed = Color(0xFF2E7D6B);

/// Flat surface palette (v0.16): a neutral screen background, flat cards a
/// step lighter, done items a step back. Everything else comes from the seed.
/// See design-system/MASTER.md.
abstract final class _Surfaces {
  static const lightBackground = Color(0xFFEFF3F1);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightMuted = Color(0xFFE5EBE8);
  static const lightPrimary = Color(0xFF1F6F5E);

  static const darkBackground = Color(0xFF0F1413);
  static const darkCard = Color(0xFF18201E);
  static const darkMuted = Color(0xFF141B19);
  static const darkPrimary = Color(0xFF7AD4BF);
}

/// Small bright accents on top of the calm teal theme: dose outcomes, the
/// parts of the day, the streak flame and settings icons. Each is shown next
/// to text or a number, never as the only signal. See design-system/MASTER.md.
@immutable
class Accents extends ThemeExtension<Accents> {
  const Accents({
    required this.good,
    required this.warn,
    required this.bad,
    required this.flame,
    required this.morning,
    required this.afternoon,
    required this.evening,
    required this.night,
    required this.goodFill,
    required this.warnFill,
    required this.badFill,
  });

  /// Light values are dark enough for text and icons on light surfaces.
  static const light = Accents(
    good: Color(0xFF16753E),
    warn: Color(0xFFA65F00),
    bad: Color(0xFFC4413C),
    flame: Color(0xFFE8590C),
    morning: Color(0xFFD9731A),
    afternoon: Color(0xFFB88A00),
    evening: Color(0xFF5B55D6),
    night: Color(0xFF3F64C8),
    goodFill: Color(0xFF1E8E5A),
    warnFill: Color(0xFFC97524),
    badFill: Color(0xFFD14343),
  );

  static const dark = Accents(
    good: Color(0xFF6FD39A),
    warn: Color(0xFFF5C04A),
    bad: Color(0xFFFF8A80),
    flame: Color(0xFFFFA24D),
    morning: Color(0xFFFFB36B),
    afternoon: Color(0xFFFFD45C),
    evening: Color(0xFFA9A4FF),
    night: Color(0xFF8FB4FF),
    goodFill: Color(0xFF6FD39A),
    warnFill: Color(0xFFF2B45C),
    badFill: Color(0xFFFF8A80),
  );

  /// Taken, and days at 90% or more.
  final Color good;

  /// Skipped, and days from 60% to 89%.
  final Color warn;

  /// Not marked, and days under 60%.
  final Color bad;
  final Color flame;
  final Color morning;
  final Color afternoon;
  final Color evening;
  final Color night;

  /// Brighter versions of [good], [warn] and [bad] for chart bars and rings
  /// (non-text, at least 3:1 against the background). Text and icons keep
  /// the darker ones, which reach 4.5:1.
  final Color goodFill;
  final Color warnFill;
  final Color badFill;

  /// Text color for a share of doses taken (0..1).
  Color forAdherence(double fraction) => fraction >= 0.9
      ? good
      : fraction >= 0.6
      ? warn
      : bad;

  /// Bar color for a share of doses taken (0..1).
  Color fillForAdherence(double fraction) => fraction >= 0.9
      ? goodFill
      : fraction >= 0.6
      ? warnFill
      : badFill;

  static Accents of(BuildContext context) =>
      Theme.of(context).extension<Accents>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  Accents copyWith() => this;

  @override
  Accents lerp(Accents? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Accents(
      good: c(good, other.good),
      warn: c(warn, other.warn),
      bad: c(bad, other.bad),
      flame: c(flame, other.flame),
      morning: c(morning, other.morning),
      afternoon: c(afternoon, other.afternoon),
      evening: c(evening, other.evening),
      night: c(night, other.night),
      goodFill: c(goodFill, other.goodFill),
      warnFill: c(warnFill, other.warnFill),
      badFill: c(badFill, other.badFill),
    );
  }
}

/// A settings icon in a soft teal circle. One calm color for all of them:
/// these icons only help scanning, so color carries no meaning here.
class TonalIcon extends StatelessWidget {
  const TonalIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
    );
  }
}

/// Bigger title for the four top-level tabs; detail screens use the
/// smaller app bar title from the theme so long names fit.
TextStyle? tabTitleStyle(BuildContext context) =>
    Theme.of(context).appBarTheme.titleTextStyle?.copyWith(fontSize: 24);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness)
      .copyWith(
        primary: dark ? _Surfaces.darkPrimary : _Surfaces.lightPrimary,
        surface: dark ? _Surfaces.darkBackground : _Surfaces.lightBackground,
        // Cards, tile groups and bottom sheets.
        surfaceContainerLow: dark ? _Surfaces.darkCard : _Surfaces.lightCard,
        // Done items and the navigation bar.
        surfaceContainer: dark ? _Surfaces.darkMuted : _Surfaces.lightMuted,
      );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(Radii.card)),
  );
  return base.copyWith(
    extensions: [brightness == Brightness.dark ? Accents.dark : Accents.light],
    inputDecorationTheme: const InputDecorationTheme(border: border),
    // Flat cards: no shadow, separated from the background by tone.
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.large)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
    // Screen titles: 22sp on detail screens, 24sp on tabs (tabTitleStyle).
    appBarTheme: AppBarThemeData(
      // ThemeData.textTheme has no sizes yet, so take them from Typography.
      titleTextStyle: Typography.englishLike2021.titleLarge!
          .merge(Typography.blackMountainView.titleLarge)
          .copyWith(
            fontSize: 22,
            height: 1.25,
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
    ),
    // Bottom bar: 12sp labels, semi-bold on the current tab, so
    // "Налаштування" fits.
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          height: 16 / 12,
          letterSpacing: 0.4,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: Spacing.lg),
      minVerticalPadding: Spacing.sm,
    ),
    textTheme: base.textTheme.copyWith(
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

/// Text style for a dose time, e.g. "08:00".
TextStyle? timeStyle(BuildContext context, {bool muted = false}) {
  final theme = Theme.of(context);
  return theme.textTheme.titleMedium?.copyWith(
    fontWeight: FontWeight.w600,
    color: muted
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.primary,
  );
}
