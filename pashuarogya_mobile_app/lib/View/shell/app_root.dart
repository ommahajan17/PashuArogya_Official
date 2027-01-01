import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Controller/app/app_controller.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/network_connectivity_service.dart';
import '../../Widgets/app_runtime_states.dart';
import '../splash/splash_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../language/language_screen.dart';
import '../role/role_selection_screen.dart';
import '../auth/auth_screen.dart';
import '../shell/main_shell.dart';

class PashuArogyaRoot extends StatefulWidget {
  const PashuArogyaRoot({
    required this.state,
    required this.authService,
    super.key,
  });
  final AppState state;
  final FirebaseAuthService authService;
  @override
  State<PashuArogyaRoot> createState() => _PashuArogyaRootState();
}

class _PashuArogyaRootState extends State<PashuArogyaRoot> {
  bool splashDone = false;
  late final AppController controller = AppController(widget.state);
  late final ThemeData _lightTheme = _buildTheme(isDark: false);
  late final ThemeData _darkTheme = _buildTheme(isDark: true);
  ErrorWidgetBuilder? _previousErrorWidgetBuilder;

  @override
  void initState() {
    super.initState();
    _previousErrorWidgetBuilder = ErrorWidget.builder;
    installGlobalErrorWidget(onRetry: widget.state.notifyRecovery);
    NetworkConnectivityService.instance.startMonitoring();
  }

  @override
  void dispose() {
    NetworkConnectivityService.instance.stopMonitoring();
    if (_previousErrorWidgetBuilder != null) {
      ErrorWidget.builder = _previousErrorWidgetBuilder!;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.state,
    builder: (context, _) {
      final useDark = widget.state.effectiveDarkMode;
      final overlayStyle = useDark
          ? const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: Brand.darkBg,
              systemNavigationBarIconBrightness: Brightness.light,
            )
          : const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: Brand.cream,
              systemNavigationBarIconBrightness: Brightness.dark,
            );

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: MaterialApp(
          title: 'PashuArogya',
          debugShowCheckedModeBanner: false,
          themeMode: useDark ? ThemeMode.dark : ThemeMode.light,
          theme: _lightTheme,
          darkTheme: _darkTheme,
          builder: (context, child) => AppConnectivityGuard(
            child: child ?? const SizedBox.shrink(),
          ),
          home: AnimatedSwitcher(
            key: ValueKey('root_switcher_r${widget.state.recoveryEpoch}'),
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeInOutCubic,
            switchOutCurve: Curves.easeInOutCubic,
            child: KeyedSubtree(
              key: ValueKey(_screenKey()),
              child: _screen(),
            ),
          ),
        ),
      );
    },
  );

  String _screenKey() {
    if (!splashDone) return 'splash';
    if (!widget.state.onboardingCompleted) return 'onboarding';
    if (!widget.state.languageSelected) return 'language';
    if (widget.state.role == null) return 'role';
    if (!widget.state.authenticated) return 'auth';
    return 'main_shell_${widget.state.role?.name ?? "farmer"}';
  }

  Widget _screen() {
    if (!splashDone) {
      return SplashScreen(onFinished: () => setState(() => splashDone = true));
    }
    if (!widget.state.onboardingCompleted) {
      return OnboardingScreen(state: widget.state, controller: controller);
    }
    if (!widget.state.languageSelected) {
      return LanguageScreen(controller: controller);
    }
    if (widget.state.role == null) {
      return RoleSelectionScreen(controller: controller);
    }
    if (!widget.state.authenticated) {
      return AuthScreen(state: widget.state, authService: widget.authService);
    }
    return MainShell(state: widget.state, authService: widget.authService);
  }

  ThemeData _buildTheme({required bool isDark}) {
    final bgColor = isDark ? Brand.darkBg : Brand.cream;
    final surfaceColor = isDark ? Brand.darkSurface : Colors.white;
    final cardColor = isDark ? Brand.darkCard : Colors.white;
    final borderColor = isDark ? Brand.darkBorder : Brand.border;
    final textColor = isDark ? Brand.darkText : Brand.ink;
    final forestColor = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bgColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Brand.green,
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: isDark ? const Color(0xFF4ADE80) : Brand.green,
        surface: surfaceColor,
        onSurface: textColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: isDark ? Colors.white : forestColor,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: isDark ? 0 : 1,
        shadowColor: isDark ? Colors.transparent : Brand.forest.withValues(alpha: .06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: borderColor),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Brand.forest,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(
          color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        modalBackgroundColor: surfaceColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        actionOverflowThreshold: 0.65,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.25,
        ),
        actionTextColor: const Color(0xFF86EFAC),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: isDark ? Brand.darkPale : Brand.pale,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            );
          }
          return TextStyle(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            fontSize: 12,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            );
          }
          return IconThemeData(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          );
        }),
      ),
      listTileTheme: ListTileThemeData(
        textColor: isDark ? Colors.white : Brand.ink,
        iconColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
        subtitleTextStyle: TextStyle(
          color: isDark ? Brand.darkMuted : Brand.muted,
          fontSize: 12,
        ),
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Brand.ink,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xFF86EFAC) : Brand.green;
          }
          return isDark ? const Color(0xFF94A3B8) : const Color(0xFFCBD5E1);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.35);
          }
          return isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
        }),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      textTheme: (isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme).apply(
        bodyColor: textColor,
        displayColor: isDark ? Colors.white : forestColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? const Color(0xFF4ADE80) : Brand.green, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: Brand.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
