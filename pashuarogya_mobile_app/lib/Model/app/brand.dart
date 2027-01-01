import 'package:material_ui/material_ui.dart';
import 'app_state.dart';

class Brand {
  static const forest = Color(0xFF064E36);
  static const green = Color(0xFF16834B);
  static const leaf = Color(0xFF69B94D);
  static const pale = Color(0xFFEAF5E9);
  static const cream = Color(0xFFFAF8EF);
  static const ink = Color(0xFF17231D);
  static const muted = Color(0xFF68766E);
  static const border = Color(0xFFDDE8DE);
  static const amber = Color(0xFFF1A63B);
  static const danger = Color(0xFFCB3E3E);

  // Dark Theme Palette Tokens
  static const darkBg = Color(0xFF0F172A); // Slate 900
  static const darkSurface = Color(0xFF1E293B); // Slate 800
  static const darkCard = Color(0xFF1E293B);
  static const darkBorder = Color(0xFF334155);
  static const darkText = Color(0xFFF8FAFC);
  static const darkMuted = Color(0xFF94A3B8);
  static const darkGreen = Color(0xFF22C55E);
  static const darkPale = Color(0xFF163828);

  static bool isDark(BuildContext context) {
    // Establish InheritedWidget dependency on Theme so all widgets reactively rebuild on theme changes
    final isThemeDark = Theme.of(context).brightness == Brightness.dark;
    try {
      if (AppState.instance.effectiveDarkMode) return true;
    } catch (_) {}
    return isThemeDark;
  }

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? darkBg : cream;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color cardOf(BuildContext context) =>
      isDark(context) ? darkCard : Colors.white;

  static Color textOf(BuildContext context) =>
      isDark(context) ? darkText : ink;

  static Color forestOf(BuildContext context) =>
      isDark(context) ? const Color(0xFF86EFAC) : forest;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : border;

  static Color paleOf(BuildContext context) =>
      isDark(context) ? darkPale : pale;

  static Color mutedOf(BuildContext context) =>
      isDark(context) ? darkMuted : muted;
}
