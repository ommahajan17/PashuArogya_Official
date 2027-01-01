import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/firebase_auth_service.dart';
import '../animals/animals_screen.dart';
import '../legal/legal_data_rights_screen.dart';
import 'about_pashuarogya_screen.dart';
import 'app_settings_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'help_support_screen.dart';
import 'my_health_plans_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.state,
    required this.authService,
    this.onBack,
    this.onNavigate,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;
  final VoidCallback? onBack;
  final ValueChanged<int>? onNavigate;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _showLanguageModal(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLanguage.tr(en: 'Select Language', mr: 'भाषा निवडा', hi: 'भाषा चुनें'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              ),
            ),
            const SizedBox(height: 14),
            ...['English', 'मराठी', 'हिन्दी'].map((lang) {
              final isSelected = widget.state.language == lang;
              return ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: Text(
                  lang,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: Brand.green) : null,
                tileColor: isSelected ? (isDark ? const Color(0xFF1E3A2F) : Brand.pale) : null,
                onTap: () async {
                  await widget.state.setLanguage(lang);
                  if (mounted) setState(() {});
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Brand.danger, size: 24),
            SizedBox(width: 8),
            Text('Logout?', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        content: Text(
          'Are you sure you want to log out of your PashuArogya account? Your offline animal health records are securely preserved.',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.4,
            color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await widget.authService.signOut();
              } catch (_) {}
              await widget.state.signOut();
            },
            child: const Text('Confirm Logout', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final name = state.resolvedUserName;
    final role = state.role?.label ?? 'Farmer';

    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: (widget.onBack != null || Navigator.canPop(context))
            ? IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Brand.forest),
                tooltip: 'Back',
                onPressed: () {
                  if (widget.onBack != null) {
                    widget.onBack!();
                  } else if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              )
            : null,
        title: Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        titleSpacing: (widget.onBack != null || Navigator.canPop(context)) ? 0 : 20,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          // 1. Profile Header Card (Matching Screenshot)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Profile Avatar
                CircleAvatar(
                  radius: 28,
                  backgroundColor: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
                  backgroundImage: (state.photoUrl != null && state.photoUrl!.isNotEmpty)
                      ? (state.photoUrl!.startsWith('http')
                          ? NetworkImage(state.photoUrl!) as ImageProvider
                          : FileImage(File(state.photoUrl!)))
                      : null,
                  onBackgroundImageError: (state.photoUrl != null && state.photoUrl!.isNotEmpty)
                      ? (_, _) {}
                      : null,
                  child: (state.photoUrl == null || state.photoUrl!.isEmpty)
                      ? Text(
                          name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 14),

                // Name & Role
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Edit Button (Blue Pill matching screenshot)
                InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EditProfileScreen(state: state)),
                    );
                    if (mounted) setState(() {});
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E3A2F) : const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Edit',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Menu Item: My Animals
          _buildMenuItem(
            icon: Icons.pets_outlined,
            title: 'My Animals',
            isDark: isDark,
            onTap: () {
              if (widget.onNavigate != null) {
                widget.onNavigate!(1);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AnimalsScreen(onBack: widget.onBack)),
                );
              }
            },
          ),
          const SizedBox(height: 10),

          // 3. Menu Item: My Health Plans
          _buildMenuItem(
            icon: Icons.assignment_outlined,
            title: 'My Health Plans',
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyHealthPlansScreen()),
            ),
          ),
          const SizedBox(height: 10),

          // 4. Menu Item: Dark Theme Toggle
          _buildThemeSwitchTile(isDark),
          const SizedBox(height: 10),

          // 5. Menu Item: App Settings
          _buildMenuItem(
            icon: Icons.settings_outlined,
            title: 'App Settings',
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AppSettingsScreen(state: widget.state)),
            ),
          ),
          const SizedBox(height: 10),

          // 6. Menu Item: Language
          _buildMenuItem(
            icon: Icons.translate_rounded,
            title: 'Language',
            trailingText: state.language,
            isDark: isDark,
            onTap: () => _showLanguageModal(context),
          ),
          const SizedBox(height: 10),

          // 6. Menu Item: Privacy & Security
          _buildMenuItem(
            icon: Icons.security_outlined,
            title: 'Privacy & Security',
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LegalDataRightsScreen(
                  state: widget.state,
                  authService: widget.authService,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 7. Menu Item: Help & Support
          _buildMenuItem(
            icon: Icons.headset_mic_outlined,
            title: 'Help & Support',
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
            ),
          ),
          const SizedBox(height: 10),

          // 8. Menu Item: About PashuArogya
          _buildMenuItem(
            icon: Icons.info_outline_rounded,
            title: 'About PashuArogya',
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutPashuArogyaScreen()),
            ),
          ),
          const SizedBox(height: 10),

          // Menu Item: Change Password
          _buildMenuItem(
            icon: Icons.lock_reset_rounded,
            title: 'Change Password',
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangePasswordScreen(
                  authService: widget.authService,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 9. Logout Button (Red Box matching screenshot)
          Material(
            color: isDark ? const Color(0xFF271515) : const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _confirmSignOut(context),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF4C1D1D) : const Color(0xFFFEE2E2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: isDark ? 0.25 : 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.power_settings_new_rounded,
                        color: Color(0xFFEF4444),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Logout',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required bool isDark,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isDark ? Brand.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.015),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF334155),
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ),
              if (trailingText != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    trailingText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSwitchTile(bool isDark) {
    final isDarkMode = widget.state.isDarkMode;
    return Material(
      color: isDark ? Brand.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () async {
          HapticFeedback.lightImpact();
          await widget.state.toggleDarkMode();
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.015),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: isDarkMode ? const Color(0xFFFBBF24) : const Color(0xFF475569),
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLanguage.tr(en: 'Dark Theme', mr: 'डार्क थीम (डार्क मोड)', hi: 'डार्क थीम'),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDarkMode ? 'Dark mode active' : 'Light mode active',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: isDarkMode,
                activeTrackColor: Brand.green,
                onChanged: (val) async {
                  HapticFeedback.lightImpact();
                  await widget.state.setDarkMode(val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
