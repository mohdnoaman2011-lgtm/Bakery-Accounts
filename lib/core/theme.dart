import 'package:material_ui/material_ui.dart';

const appFontFamily = 'Cairo';

abstract final class AppColors {
  static const primary = Color(0xFFB4551D);
  static const secondary = Color(0xFF1F6F5C);
  static const danger = Color(0xFFB23A26);
  static const background = Color(0xFFFBF6EE);
  static const ink = Color(0xFF2B1D12);
  static const muted = Color(0xFF6B5744);
  static const border = Color(0xFFE9DCC8);
  static const inputBorder = Color(0xFFD9C7AC);
  static const divider = Color(0xFFF0E6D6);
  static const wheat = Color(0xFFF3E3CC);
  static const wheatDark = Color(0xFF8A3F12);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: Colors.white,
  );
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: appFontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const buttonText = TextStyle(fontWeight: FontWeight.w800, fontSize: 16);

  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: _border(AppColors.inputBorder),
      enabledBorder: _border(AppColors.inputBorder),
      focusedBorder: _border(AppColors.primary, 2),
      errorBorder: _border(scheme.error),
      focusedErrorBorder: _border(scheme.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        foregroundColor: AppColors.wheatDark,
        side: const BorderSide(color: AppColors.primary, width: 2),
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.wheat,
      height: 72,
    ),
  );
}

OutlineInputBorder _border(Color color, [double width = 1.5]) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
}
