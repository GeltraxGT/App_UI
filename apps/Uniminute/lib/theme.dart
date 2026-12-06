import 'package:flutter/material.dart';

/// Design tokens — copied verbatim from spec §3
/// (`tailwind.config.js`, DESIGN.md, `components/ui/ui.templ`).
///
/// NOTE: Inter Tight / Instrument Serif are named here as the design
/// faces, but no font files are bundled in this push, so Flutter falls
/// back to the platform default face. Bundle the fonts later and these
/// styles light up unchanged.
class AppColors {
  static const Color text = Color(0xFF17221D);
  static const Color muted = Color(0xFF66716A);
  static const Color strong = Color(0xFF1D4939);
  static const Color track = Color(0xFFE1E5DD);
  static const Color canvas = Color(0xFFF7F6F0);
  static const Color surface = Color(0xFFFFFDF8);
  static const Color forest = Color(0xFF143E32);
  static const Color lime = Color(0xFFC6EE63);

  /// Pale lime — selected row in the store Menu sheet
  /// (web app.css `.store-floating-menu nav a[aria-current="true"]`).
  static const Color limePale = Color(0xFFE4F7B4);
  static const Color peach = Color(0xFFF58268);
  static const Color danger = Color(0xFFB93643);
  static const Color warning = Color(0xFF9A5B12);
  static const Color priceOld = Color(0xFF8A8A8A);
  static const Color imgGround = Color(0xFFF0F1EB);
  static const Color skeletonA = Color(0xFFF0F0E9);
  static const Color skeletonB = Color(0xFFE5E8DF);
  static const Color washStrong = Color(0xFF0D2119);

  /// Lime at 74% — the selected bottom-nav pill (spec §3).
  static const Color lime74 = Color(0xBDC6EE63);

  /// Campaign palettes (background / action / action-foreground).
  static const Color tealReefBg = Color(0xFF0E3B45);
  static const Color tealReefAction = Color(0xFF7FE3D4);
  static const Color inkMistBg = Color(0xFF263244);
  static const Color inkMistAction = Color(0xFFC8DBEE);
  static const Color indigoIrisBg = Color(0xFF2A2160);
  static const Color indigoIrisAction = Color(0xFFC3B6FF);
  static const Color berryBg = Color(0xFF5B1D3D);
  static const Color berryAction = Color(0xFFF7B7D2);
  static const Color marigoldBg = Color(0xFF7A1F12);
  static const Color marigoldAction = Color(0xFFF2B441);
  static const Color marigoldActionFg = Color(0xFF4A1008);
  static const Color saffronBg = Color(0xFF7A2E12);
  static const Color saffronAction = Color(0xFFFFC46B);
  static const Color saffronActionFg = Color(0xFF4A1B08);
  static const Color cacaoBg = Color(0xFF4A3029);
  static const Color cacaoAction = Color(0xFFF7A38E);
}

/// Radii from spec §3: 16 default, 12 small, 18 featured, 9 badge, 14 tile.
class AppRadii {
  static const double def = 16;
  static const double small = 12;
  static const double featured = 18;
  static const double badge = 9;
  static const double tile = 14;
}

/// Shadows from spec §3 (ink #0D2119).
class AppShadows {
  static List<BoxShadow> get surface => [
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.05),
          offset: const Offset(0, 1),
          blurRadius: 2,
        ),
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.08),
          offset: const Offset(0, 8),
          blurRadius: 20,
        ),
      ];

  static List<BoxShadow> get raised => [
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.06),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.10),
          offset: const Offset(0, 12),
          blurRadius: 24,
        ),
      ];

  static List<BoxShadow> get tactile => [
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.05),
          offset: const Offset(0, 1),
          blurRadius: 2,
        ),
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.08),
          offset: const Offset(0, 2),
          blurRadius: 8,
        ),
      ];

  static List<BoxShadow> get badge => [
        BoxShadow(
          color: AppColors.washStrong.withValues(alpha: 0.10),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
      ];
}

/// Type scale from spec §3 (px / line-height / tracking / weight).
/// Inter Tight is the functional face; Instrument Serif the editorial
/// display face. Sizes are logical px as in the Tailwind scale.
class AppText {
  static const String uiFont = 'Inter Tight';
  static const String displayFont = 'Instrument Serif';

  static const TextStyle title = TextStyle(
    fontFamily: uiFont,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: -0.7,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  static const TextStyle section = TextStyle(
    fontFamily: uiFont,
    fontSize: 19,
    height: 24 / 19,
    letterSpacing: -0.6,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: uiFont,
    fontSize: 16,
    height: 20 / 16,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  static const TextStyle body = TextStyle(
    fontFamily: uiFont,
    fontSize: 14.5,
    height: 18 / 14.5,
    letterSpacing: 0.3,
    color: AppColors.text,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontFamily: uiFont,
    fontSize: 14.5,
    height: 18 / 14.5,
    letterSpacing: 0.3,
    color: AppColors.muted,
  );

  static const TextStyle label = TextStyle(
    fontFamily: uiFont,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0.15,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  static const TextStyle small = TextStyle(
    fontFamily: uiFont,
    fontSize: 12.5,
    height: 16 / 12.5,
    letterSpacing: 0.2,
    color: AppColors.text,
  );

  static const TextStyle price = TextStyle(
    fontFamily: uiFont,
    // 18px: card.templ renders the card price at 18px (the tailwind type
    // scale in the spec says 17 — the rendered template governs).
    fontSize: 18,
    height: 21 / 18,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  static const TextStyle priceMrp = TextStyle(
    fontFamily: uiFont,
    fontSize: 12.5,
    height: 16 / 12.5,
    color: AppColors.priceOld,
    decoration: TextDecoration.lineThrough,
  );

  static const TextStyle cardName = TextStyle(
    fontFamily: uiFont,
    fontSize: 13,
    height: 16.5 / 13,
    letterSpacing: 0.05,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );

  static const TextStyle cardStore = TextStyle(
    fontFamily: uiFont,
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: 0.2,
    color: AppColors.muted,
  );

  static const TextStyle cardNote = TextStyle(
    fontFamily: uiFont,
    fontSize: 11.5,
    height: 15 / 11.5,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  static const TextStyle stripLabel = TextStyle(
    fontFamily: uiFont,
    fontSize: 11,
    height: 1.15,
    letterSpacing: 0.1,
    color: AppColors.text,
  );

  static const TextStyle headerAddr = TextStyle(
    fontFamily: uiFont,
    fontSize: 13.5,
    height: 18 / 13.5,
    letterSpacing: 0.2,
    color: Colors.white,
  );

  static const TextStyle searchLaunch = TextStyle(
    fontFamily: uiFont,
    fontSize: 15,
    letterSpacing: 0.2,
    color: AppColors.muted,
  );

  /// Editorial serif display face (section headings 29–39px, campaign
  /// titles, brand wordmark, large feature prices/totals).
  static const TextStyle display = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: ['Georgia', 'serif'],
    fontSize: 29,
    height: 1.15,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w400,
    color: AppColors.text,
  );

  static const TextStyle displayWhite = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: ['Georgia', 'serif'],
    fontSize: 29,
    height: 1.15,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );
}

/// Money: `₹` prefix, Indian grouping, paise omitted when whole
/// (`Money()` in `shop/storefront.go`).
String formatRupees(int amount) {
  final digits = amount.abs().toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    grouped = '${parts.join(',')},$lastThree';
  }
  return '₹$grouped';
}

ThemeData uniminuteTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: const ColorScheme.light(
      primary: AppColors.forest,
      secondary: AppColors.lime,
      surface: AppColors.surface,
      onPrimary: Colors.white,
      onSurface: AppColors.text,
      error: AppColors.danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    ),
    textTheme: const TextTheme(
      bodyMedium: AppText.body,
      bodyLarge: AppText.body,
      titleMedium: AppText.titleSmall,
      titleLarge: AppText.title,
    ),
  );
}
