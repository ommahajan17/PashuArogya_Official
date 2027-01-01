import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/goshala_notification_service.dart';
import '../../Services/user_role_service.dart';
import '../animals/animals_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../goshala/goshala_animals_screen.dart';
import '../goshala/goshala_bottom_nav_bar.dart';
import '../goshala/goshala_care_screen.dart';
import '../goshala/goshala_more_screen.dart';
import '../goshala/goshala_requests_screen.dart';
import '../goshala/goshala_screen.dart';
import '../health/health_screen.dart';
import '../marketplace/pharmacy_marketplace_screen.dart';
import '../profile/profile_screen.dart';
import '../vet/vet_dashboard_screen.dart';
import '../vet/vet_cases_screen.dart';
import '../vet/vet_consult_screen.dart';
import '../vet/vet_schedule_screen.dart';
import '../vet/vet_more_screen.dart';
import '../vet/vet_more_popup_menu.dart';
import '../vet/vet_bottom_nav_bar.dart';
import 'farmer_bottom_nav_bar.dart';

class MainShell extends StatefulWidget {
  const MainShell({required this.state, required this.authService, super.key});
  final AppState state;
  final FirebaseAuthService authService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int _previousTabBeforeMore = 0;
  final List<int> _tabHistory = [];
  bool _isMoreMenuOpen = false;
  UserRole? _lastRole;

  String _doctorName = '';
  String _councilReg = '';
  String _councilName = '';
  String? _lastLoadedEmail;
  String? _lastLoadedDisplayName;

  List<GlobalKey<NavigatorState>>? _keys;
  List<GlobalKey<NavigatorState>> get _navigatorKeys {
    if (_keys == null || _keys!.length < 5) {
      _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());
    }
    return _keys!;
  }

  @override
  void initState() {
    super.initState();
    _lastRole = widget.state.role;
    _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());
    widget.state.addListener(_onStateUpdate);
    _loadVetDetails();
  }

  Future<void> _loadVetDetails() async {
    _lastLoadedEmail = widget.state.email;
    _lastLoadedDisplayName = widget.state.displayName;

    String resolvedName = (widget.state.displayName?.trim().isNotEmpty ?? false)
        ? AppState.formatDoctorName(widget.state.displayName!)
        : '';
    String regNo = _councilReg;
    String council = _councilName;

    final email = (widget.state.email?.trim().isNotEmpty ?? false)
        ? widget.state.email!.trim()
        : await UserRoleService().getLastRegisteredVetEmail();

    if (email != null && email.isNotEmpty) {
      final details = await UserRoleService().getVeterinarianApplication(email);
      if (details != null) {
        final appDocName = details['doctor_name']?.toString().trim() ?? '';
        if (resolvedName.isEmpty && appDocName.isNotEmpty) {
          resolvedName = AppState.formatDoctorName(appDocName);
        }
        final appReg = details['council_reg_no']?.toString().trim() ?? '';
        if (appReg.isNotEmpty) regNo = appReg;
        final appCouncil = details['council_name']?.toString().trim() ?? '';
        if (appCouncil.isNotEmpty) council = appCouncil;
      }
    }

    if (resolvedName.isEmpty) {
      resolvedName = widget.state.resolvedDoctorName;
    }

    if (mounted) {
      setState(() {
        _doctorName = resolvedName;
        _councilReg = regNo;
        _councilName = council;
      });
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateUpdate);
    super.dispose();
  }

  void _onStateUpdate() {
    if (_lastRole != widget.state.role) {
      _lastRole = widget.state.role;
      _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());
      _currentIndex = 0;
      _tabHistory.clear();
      _isMoreMenuOpen = false;
    }
    if (_lastLoadedEmail != widget.state.email ||
        _lastLoadedDisplayName != widget.state.displayName) {
      _loadVetDetails();
    }
    if (mounted) setState(() {});
  }

  void _onDestinationSelected(int index) {
    if (index < 0 || index >= _navigatorKeys.length) return;
    HapticFeedback.selectionClick();
    if (_isMoreMenuOpen) {
      setState(() => _isMoreMenuOpen = false);
    }
    // Close / pop any pushed sub-pages (Settings, Profile, etc.) on all other tabs
    for (int i = 0; i < _navigatorKeys.length; i++) {
      if (i != index) {
        _navigatorKeys[i].currentState?.popUntil((route) => route.isFirst);
      }
    }
    if (_currentIndex == index) {
      // If tapping already selected tab, pop to root of that tab
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      _tabHistory.add(_currentIndex);
      if (_tabHistory.length > 20) {
        _tabHistory.removeAt(0);
      }
      setState(() => _currentIndex = index);
    }
  }

  void _navigateBackToPreviousTab() {
    HapticFeedback.selectionClick();
    if (_isMoreMenuOpen) {
      setState(() => _isMoreMenuOpen = false);
    }
    final previousIndex = _tabHistory.isNotEmpty ? _tabHistory.removeLast() : 0;
    for (int i = 0; i < _navigatorKeys.length; i++) {
      if (i != previousIndex) {
        _navigatorKeys[i].currentState?.popUntil((route) => route.isFirst);
      }
    }
    setState(() => _currentIndex = previousIndex);
  }

  void _onVetBottomNavTap(int index) {
    HapticFeedback.selectionClick();
    if (index == 4) {
      if (_currentIndex == 4 && (_navigatorKeys[4].currentState?.canPop() ?? false)) {
        // If already on More tab and a sub-screen (like Settings) is open, tapping More pops it back to root
        _navigatorKeys[4].currentState?.popUntil((route) => route.isFirst);
      } else {
        // Toggle floating 2x2 "More" popup menu anchored above "More" tab
        setState(() {
          _isMoreMenuOpen = !_isMoreMenuOpen;
        });
      }
      return;
    }

    if (_isMoreMenuOpen) {
      setState(() => _isMoreMenuOpen = false);
    }

    // Close / pop any pushed sub-pages (Settings, Profile, etc.) on all other tabs
    // so that sub-pages are closed when changing the page.
    for (int i = 0; i < _navigatorKeys.length; i++) {
      if (i != index) {
        _navigatorKeys[i].currentState?.popUntil((route) => route.isFirst);
      }
    }

    if (_currentIndex == index) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _currentIndex = index);
    }
  }

  void _openVetSubScreen(int subIndex) {
    _previousTabBeforeMore = _currentIndex;
    setState(() {
      _isMoreMenuOpen = false;
      _currentIndex = 4;
    });

    // Close any previous sub-screens on tab 4 before pushing the requested one
    _navigatorKeys[4].currentState?.popUntil((route) => route.isFirst);

    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;

    Widget screen;
    switch (subIndex) {
      case 0:
        final activeDoctorName = (widget.state.displayName?.trim().isNotEmpty ?? false)
            ? AppState.formatDoctorName(widget.state.displayName!)
            : (_doctorName.isNotEmpty ? _doctorName : widget.state.resolvedDoctorName);
        screen = VetProfileDetailView(
          doctorName: activeDoctorName,
          councilReg: _councilReg,
          councilName: _councilName,
          isDark: isDark,
          onBack: _returnFromMoreSubScreen,
        );
        break;
      case 1:
        screen = VetReportsDetailView(
          isDark: isDark,
          onBack: _returnFromMoreSubScreen,
        );
        break;
      case 2:
        screen = VetResourcesDetailView(
          isDark: isDark,
          onBack: _returnFromMoreSubScreen,
        );
        break;
      case 3:
        screen = VetSettingsDetailView(
          state: widget.state,
          authService: widget.authService,
          isDark: isDark,
          onBack: _returnFromMoreSubScreen,
        );
        break;
      default:
        return;
    }

    // Push into More tab (tab 4) so persistent bottom bar remains visible and sub-pages belong to More
    _navigatorKeys[4].currentState?.push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _returnFromMoreSubScreen() {
    if (mounted) {
      _navigatorKeys[4].currentState?.popUntil((route) => route.isFirst);
      if (_currentIndex == 4 && _previousTabBeforeMore != 4) {
        setState(() => _currentIndex = _previousTabBeforeMore);
      }
    }
  }

  Widget _buildHomeScreen() {
    if (widget.state.role == UserRole.veterinarian) {
      return const VetDashboardScreen();
    }
    if (widget.state.role == UserRole.goshala) {
      return GoshalaScreen(
        state: widget.state,
        onNavigate: _onDestinationSelected,
      );
    }
    if (widget.state.role == UserRole.medicalStore) {
      return PharmacyMarketplaceScreen(onBack: () => _onDestinationSelected(0));
    }
    return DashboardScreen(
      state: widget.state,
      onNavigate: _onDestinationSelected,
    );
  }

  Widget _buildTabNavigator(int index, Widget Function() rootBuilder) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => AnimatedBuilder(
            animation: widget.state,
            builder: (_, _) => rootBuilder(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;
    final currentNavState = _navigatorKeys[_currentIndex].currentState;
    final canCurrentNavPop = currentNavState?.canPop() ?? false;

    return PopScope(
      canPop: _currentIndex == 0 && !canCurrentNavPop && !_isMoreMenuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_isMoreMenuOpen) {
          setState(() => _isMoreMenuOpen = false);
          return;
        }
        final navState = _navigatorKeys[_currentIndex].currentState;
        if (navState != null && navState.canPop()) {
          navState.pop();
          if (_currentIndex == 4 && _previousTabBeforeMore != 4 && !navState.canPop()) {
            setState(() => _currentIndex = _previousTabBeforeMore);
          }
        } else if (_currentIndex == 4 && _previousTabBeforeMore != 4) {
          setState(() => _currentIndex = _previousTabBeforeMore);
        } else if (_currentIndex != 0) {
          _onDestinationSelected(0);
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        body: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: widget.state.role == UserRole.veterinarian
                  ? [
                      _buildTabNavigator(
                        0,
                        () => VetDashboardScreen(onNavigate: _onDestinationSelected),
                      ),
                      _buildTabNavigator(
                        1,
                        () => VetCasesScreen(onNavigate: _onDestinationSelected),
                      ),
                      _buildTabNavigator(
                        2,
                        () => VetConsultScreen(onNavigate: _onDestinationSelected),
                      ),
                      _buildTabNavigator(
                        3,
                        () => VetScheduleScreen(onNavigate: _onDestinationSelected),
                      ),
                      _buildTabNavigator(
                        4,
                        () => VetMoreScreen(
                          state: widget.state,
                          authService: widget.authService,
                          onNavigate: _onDestinationSelected,
                        ),
                      ),
                    ]
                  : widget.state.role == UserRole.goshala
                      ? [
                          _buildTabNavigator(
                            0,
                            () => GoshalaScreen(
                              state: widget.state,
                              onNavigate: _onDestinationSelected,
                            ),
                          ),
                          _buildTabNavigator(
                            1,
                            () => GoshalaAnimalsScreen(
                              state: widget.state,
                              onBack: _navigateBackToPreviousTab,
                            ),
                          ),
                          _buildTabNavigator(
                            2,
                            () => GoshalaCareScreen(
                              state: widget.state,
                              onNavigate: _onDestinationSelected,
                              onBack: _navigateBackToPreviousTab,
                            ),
                          ),
                          _buildTabNavigator(
                            3,
                            () => GoshalaRequestsScreen(
                              state: widget.state,
                              onNavigate: _onDestinationSelected,
                              onBack: _navigateBackToPreviousTab,
                            ),
                          ),
                          _buildTabNavigator(
                            4,
                            () => GoshalaMoreScreen(
                              state: widget.state,
                              authService: widget.authService,
                              onNavigate: _onDestinationSelected,
                              onBack: _navigateBackToPreviousTab,
                            ),
                          ),
                        ]
                      : [
                          _buildTabNavigator(0, _buildHomeScreen),
                          _buildTabNavigator(
                            1,
                            () => AnimalsScreen(onBack: () => _onDestinationSelected(0)),
                          ),
                          _buildTabNavigator(
                            2,
                            () => HealthScreen(onBack: () => _onDestinationSelected(0)),
                          ),
                          _buildTabNavigator(
                            3,
                            () => PharmacyMarketplaceScreen(onBack: () => _onDestinationSelected(0)),
                          ),
                          _buildTabNavigator(
                            4,
                            () => ProfileScreen(
                              state: widget.state,
                              authService: widget.authService,
                              onBack: () => _onDestinationSelected(0),
                              onNavigate: _onDestinationSelected,
                            ),
                          ),
                        ],
            ),
            // Floating 2x2 Glassmorphic "More" Menu Popup matching video demonstration
            if (widget.state.role == UserRole.veterinarian && _isMoreMenuOpen)
              VetMorePopupMenu(
                isDark: isDark,
                onSelectProfile: () => _openVetSubScreen(0),
                onSelectReports: () => _openVetSubScreen(1),
                onSelectResources: () => _openVetSubScreen(2),
                onSelectSettings: () => _openVetSubScreen(3),
                onDismiss: () => setState(() => _isMoreMenuOpen = false),
              ),
            // Live in-app top heads-up notification banner for Goshala owner
            if (widget.state.role == UserRole.goshala)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<GoshalaNotificationItem?>(
                  valueListenable:
                      GoshalaNotificationService.instance.activeBanner,
                  builder: (_, banner, _) {
                    if (banner == null) return const SizedBox.shrink();
                    final accent = banner.category.color;
                    return SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Material(
                          elevation: 8,
                          borderRadius: BorderRadius.circular(16),
                          color: isDark ? Brand.darkCard : Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () =>
                                GoshalaNotificationService.instance.dismissBanner(),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.45),
                                  width: 1.3,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      banner.category.icon,
                                      color: accent,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          banner.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFF111827),
                                          ),
                                        ),
                                        Text(
                                          banner.body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: isDark
                                                ? Brand.darkMuted
                                                : const Color(0xFF4B5563),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: isDark
                                        ? Brand.darkMuted
                                        : const Color(0xFF6B7280),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        bottomNavigationBar: widget.state.role == UserRole.veterinarian
            ? VetBottomNavBar(
                currentIndex: _isMoreMenuOpen ? 4 : _currentIndex,
                onTap: _onVetBottomNavTap,
                isDark: isDark,
              )
            : widget.state.role == UserRole.goshala
                ? GoshalaBottomNavBar(
                    currentIndex: _currentIndex,
                    onTap: _onDestinationSelected,
                    isDark: isDark,
                  )
                : FarmerBottomNavBar(
                    currentIndex: _currentIndex,
                    onTap: _onDestinationSelected,
                    isDark: isDark,
                  ),
      ),
    );
  }
}
