import 'package:flutter/material.dart';

/// هوية «تدفّق» كما في تصميم Figma: كحلي عميق بلمسة ذهبية راقية،
/// أسطح نظيفة وحدود رفيعة، بلا زخرفة مستهلكة.
class AppTheme {
  /// الكحلي العميق — لون الهوية الأساسي.
  static const Color navy = Color(0xFF0A1F3D);

  /// كحلي أفتح للوضع الداكن حتى تبقى النصوص مقروءة.
  static const Color navyLight = Color(0xFF8FB4E3);

  /// الذهبي الراقي — لمسة الهوية الثانية (مؤشرات، تمييز، أيقونة).
  static const Color gold = Color(0xFFC6A15B);

  /// ذهبي أغمق للنصوص الصغيرة على الأسطح الفاتحة.
  static const Color goldDeep = Color(0xFF8A6D2F);

  static const Color seed = navy;

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? navyLight : navy,
      onPrimary: isDark ? navy : Colors.white,
      primaryContainer:
          isDark ? const Color(0xFF14315E) : const Color(0xFFDCE7F5),
      onPrimaryContainer: isDark ? const Color(0xFFDCE7F5) : navy,
      secondary: isDark ? gold : goldDeep,
      onSecondary: isDark ? navy : Colors.white,
      secondaryContainer:
          isDark ? const Color(0xFF4A3A17) : const Color(0xFFF3E7CB),
      onSecondaryContainer: isDark ? const Color(0xFFF3E7CB) : goldDeep,
      tertiary: gold,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      // خطا هوية Figma مضمّنان داخل التطبيق: Tajawal للنصوص،
      // وAlmarai للعناوين، فلا يعتمد العرض على خط الجهاز.
      fontFamily: 'Tajawal',
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w800),
        displayMedium: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w800),
        headlineLarge: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.w700),
      ),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontFamily: 'Almarai',
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.secondary, width: 1.6),
        ),
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? gold : navy,
          foregroundColor: isDark ? navy : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? gold : navy,
        foregroundColor: isDark ? navy : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: gold, width: 1.2),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.secondary,
        linearTrackColor: scheme.secondaryContainer,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme:
          DividerThemeData(color: scheme.outlineVariant, thickness: 0.7),
    );
  }
}
