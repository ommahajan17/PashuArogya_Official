import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/goshala_notification_service.dart';
import '../../Services/user_role_service.dart';
import '../profile/change_password_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/help_support_screen.dart';

/// Goshala Tab 4 — Profile & Categorized Settings.
class GoshalaMoreScreen extends StatefulWidget {
  const GoshalaMoreScreen({
    required this.state,
    required this.authService,
    this.onNavigate,
    this.onBack,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;
  final ValueChanged<int>? onNavigate;
  final VoidCallback? onBack;

  @override
  State<GoshalaMoreScreen> createState() => _GoshalaMoreScreenState();
}

class _GoshalaMoreScreenState extends State<GoshalaMoreScreen> {
  final GoshalaNotificationService _notifications =
      GoshalaNotificationService.instance;
  String? _hydratedEmail;
  String? _hydratedOwnerName;

  @override
  void initState() {
    super.initState();
    _notifications.addListener(_onNotificationsChanged);
    _hydrateOwnerNameIfNeeded();
  }

  @override
  void didUpdateWidget(covariant GoshalaMoreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.email != widget.state.email ||
        (widget.state.ownerName?.trim().isEmpty ?? true)) {
      _hydrateOwnerNameIfNeeded();
    }
  }

  Future<void> _hydrateOwnerNameIfNeeded() async {
    final email = widget.state.email?.trim().toLowerCase() ?? '';
    if (email.isEmpty) return;
    final currentOwner = widget.state.ownerName?.trim() ?? '';
    if (currentOwner.isNotEmpty) {
      _hydratedEmail = email;
      _hydratedOwnerName = currentOwner;
      return;
    }
    if (_hydratedEmail == email && (_hydratedOwnerName?.isNotEmpty ?? false)) {
      return;
    }
    _hydratedEmail = email;
    try {
      final details =
          await UserRoleService().getGoshalaRegistrationDetails(email);
      final trustee = details?['trustee_name']?.toString().trim() ?? '';
      if (trustee.isNotEmpty) {
        await widget.state.setOwnerName(trustee);
        if (mounted) {
          setState(() => _hydratedOwnerName = trustee);
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _notifications.removeListener(_onNotificationsChanged);
    super.dispose();
  }

  void _onNotificationsChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final accentIcon = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    final shelterName = state.resolvedUserName;
    final ownerName = (state.ownerName?.trim().isNotEmpty ?? false)
        ? state.ownerName!.trim()
        : (_hydratedOwnerName?.trim() ?? '');
    final locationLabel = [
      if (state.village != null && state.village!.trim().isNotEmpty)
        state.village!.trim(),
      if (state.district != null && state.district!.trim().isNotEmpty)
        state.district!.trim(),
    ].join(', ');

    final themeLabel = state.isDarkMode ? 'Dark Mode' : 'Light Mode';
    final reminderSummary = _notifications.dailyReminderEnabled
        ? 'Daily reminder ${_notifications.formattedDailyReminderTime}'
        : 'Daily reminder paused';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else if (widget.onBack != null) {
              widget.onBack!();
            } else {
              widget.onNavigate?.call(0);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLanguage.t('Profile'),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: titleColor,
              ),
            ),
            Text(
              'Goshala profile & settings',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Real Goshala Identity Card with direct pencil edit button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Brand.green.withValues(alpha: 0.14),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: Brand.green,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shelterName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: titleColor,
                        ),
                      ),
                      if (ownerName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Owner: $ownerName',
                          key: const Key('goshala_profile_owner_name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFFE2E8F0)
                                : Brand.ink,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        locationLabel.isNotEmpty
                            ? 'Verified Goshala • $locationLabel'
                            : 'Verified Goshala Account',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      if (state.email != null && state.email!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          state.email!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Profile',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(state: state),
                      ),
                    );
                  },
                  icon: Icon(Icons.edit_outlined, color: accentIcon),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Settings Section — each category row opens its own dedicated page
          _goshalaSectionTitle(AppLanguage.t('Settings'), muted),
          const SizedBox(height: 8),
          _goshalaMenuCard(
            cardBg: cardBg,
            border: border,
            children: [
              _goshalaCategoryTile(
                key: const Key('goshala_settings_tile_language_display'),
                icon: Icons.translate_rounded,
                title: AppLanguage.t('Language & Display'),
                subtitle: '$themeLabel • ${state.language}',
                titleColor: titleColor,
                muted: muted,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GoshalaLanguageDisplaySettingsScreen(
                        state: state,
                      ),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: border),
              _goshalaCategoryTile(
                key: const Key('goshala_settings_tile_notifications_alerts'),
                icon: Icons.notifications_active_outlined,
                title: 'Notifications & Field Alerts',
                subtitle: '$reminderSummary • Alerts',
                titleColor: titleColor,
                muted: muted,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const GoshalaNotificationsAlertsSettingsScreen(),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: border),
              _goshalaCategoryTile(
                key: const Key('goshala_settings_tile_connectivity_storage'),
                icon: Icons.cloud_sync_outlined,
                title: 'Connectivity & Storage',
                subtitle: 'Sync status & image cache',
                titleColor: titleColor,
                muted: muted,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const GoshalaConnectivityStorageSettingsScreen(),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: border),
              _goshalaCategoryTile(
                key: const Key('goshala_settings_tile_account_security'),
                icon: Icons.shield_outlined,
                title: 'Account & Security',
                subtitle: 'Change password & shelter lock',
                titleColor: titleColor,
                muted: muted,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GoshalaAccountSecuritySettingsScreen(
                        state: state,
                        authService: widget.authService,
                      ),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: border),
              _goshalaCategoryTile(
                key: const Key('goshala_settings_tile_help_support'),
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                subtitle: 'FAQs, helpline & animal welfare support',
                titleColor: titleColor,
                muted: muted,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Sign Out Button
          OutlinedButton.icon(
            onPressed: () async {
              await widget.authService.signOut();
              await state.signOut();
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(
              AppLanguage.t('Sign Out'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade600,
              side: BorderSide(color: Colors.red.shade300),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dedicated page for Goshala Language & Display (Dark Theme + App Language).
class GoshalaLanguageDisplaySettingsScreen extends StatelessWidget {
  const GoshalaLanguageDisplaySettingsScreen({required this.state, super.key});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final isDark = Brand.isDark(context) || state.isDarkMode;
        final bg = isDark ? Brand.darkBg : Brand.cream;
        final cardBg = isDark ? Brand.darkCard : Colors.white;
        final border = isDark ? Brand.darkBorder : Brand.border;
        final titleColor = isDark ? Colors.white : Brand.forest;
        final muted = isDark ? Brand.darkMuted : Brand.muted;
        final accentIcon = isDark ? const Color(0xFF86EFAC) : Brand.forest;

        return Scaffold(
          backgroundColor: bg,
          appBar: _goshalaSettingsAppBar(
            context: context,
            title: AppLanguage.t('Language & Display'),
            bg: bg,
            titleColor: titleColor,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _goshalaMenuCard(
                cardBg: cardBg,
                border: border,
                children: [
                  _goshalaSwitchTile(
                    icon: isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_outlined,
                    iconColor: isDark ? const Color(0xFFFBBF24) : accentIcon,
                    title: AppLanguage.tr(
                      en: 'Dark Theme',
                      mr: 'डार्क थीम',
                      hi: 'डार्क थीम',
                    ),
                    subtitle: AppLanguage.tr(
                      en: 'Switch between Light Mode and Dark Mode across all pages',
                      mr: 'सर्व पानांवर लाइट आणि डार्क मोड दरम्यान बदला',
                      hi: 'सभी पेजों पर लाइट और डार्क मोड के बीच बदलें',
                    ),
                    value: state.isDarkMode,
                    titleColor: titleColor,
                    muted: muted,
                    onChanged: (val) => state.setDarkMode(val),
                  ),
                  Divider(height: 1, color: border),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.translate_rounded,
                              size: 20,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                AppLanguage.t('App Language'),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLanguage.t(
                            'Translate the entire app to English, Marathi or Hindi',
                          ),
                          style: TextStyle(fontSize: 11.5, color: muted),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final opt in [
                              ('English', 'English', state.isEnglish),
                              ('मराठी', 'मराठी', state.isMarathi),
                              ('हिंदी', 'हिन्दी', state.isHindi),
                            ])
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => state.setLanguage(opt.$2),
                                  child: Container(
                                    margin: EdgeInsets.only(
                                      right: opt.$1 == 'हिंदी' ? 0 : 8,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 4,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: opt.$3
                                          ? (isDark
                                              ? const Color(0xFF15803D)
                                              : Brand.forest)
                                          : (isDark
                                              ? Brand.darkBg
                                              : Brand.cream),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: opt.$3
                                            ? (isDark
                                                ? const Color(0xFF86EFAC)
                                                : Brand.forest)
                                            : border,
                                      ),
                                    ),
                                    child: Text(
                                      opt.$1,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: opt.$3
                                            ? Colors.white
                                            : (isDark
                                                ? Brand.darkText
                                                : Brand.ink),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Dedicated page for Goshala Notifications & Field Alerts
/// (Daily Log Reminder, Vaccine & Booster Reminders, Village Outbreak Radar).
class GoshalaNotificationsAlertsSettingsScreen extends StatefulWidget {
  const GoshalaNotificationsAlertsSettingsScreen({super.key});

  @override
  State<GoshalaNotificationsAlertsSettingsScreen> createState() =>
      _GoshalaNotificationsAlertsSettingsScreenState();
}

class _GoshalaNotificationsAlertsSettingsScreenState
    extends State<GoshalaNotificationsAlertsSettingsScreen> {
  static const String _prefVaccineReminders = 'goshala_pref_vaccine_reminders';
  static const String _prefOutbreakSms = 'goshala_pref_outbreak_sms';

  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GoshalaNotificationService _notifications =
      GoshalaNotificationService.instance;

  bool _vaccineReminders = true;
  bool _outbreakSmsAlerts = true;

  @override
  void initState() {
    super.initState();
    _notifications.addListener(_onUpdated);
    _loadPrefs();
  }

  @override
  void dispose() {
    _notifications.removeListener(_onUpdated);
    super.dispose();
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _vaccineReminders = prefs.getBool(_prefVaccineReminders) ?? true;
        _outbreakSmsAlerts = prefs.getBool(_prefOutbreakSms) ?? true;
      });
    } catch (_) {}
  }

  Future<void> _savePref(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> _pickDailyReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _notifications.dailyReminderTime,
    );
    if (picked == null) return;
    await _notifications.setDailyLogReminder(
      enabled: true,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (!mounted) return;
    _showCompactNotice(
      _messengerKey,
      'Daily log reminder set for ${_notifications.formattedDailyReminderTime}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final accentIcon = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: _goshalaSettingsAppBar(
          context: context,
          title: 'Notifications & Field Alerts',
          bg: bg,
          titleColor: titleColor,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _goshalaMenuCard(
              cardBg: cardBg,
              border: border,
              children: [
                Padding(
                  key: const Key('goshala_daily_reminder_card'),
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.alarm_rounded,
                          color: Color(0xFF7C3AED),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Log Reminder • ${_notifications.formattedDailyReminderTime}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _notifications.dailyReminderEnabled
                                  ? 'Notifies outside & inside app daily'
                                  : 'Daily log reminders paused',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        key: const Key('goshala_daily_reminder_time_btn'),
                        onPressed: _pickDailyReminderTime,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Time',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: accentIcon,
                          ),
                        ),
                      ),
                      Switch(
                        key: const Key('goshala_daily_reminder_switch'),
                        value: _notifications.dailyReminderEnabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: Brand.green,
                        onChanged: (val) async {
                          await _notifications.setDailyLogReminder(
                            enabled: val,
                            hour: _notifications.dailyReminderHour,
                            minute: _notifications.dailyReminderMinute,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: border),
                _goshalaSwitchTile(
                  icon: Icons.notifications_active_outlined,
                  iconColor: accentIcon,
                  title: 'Vaccine & Booster Reminders',
                  subtitle:
                      'Push alerts 3 days and 24 hours before scheduled doses',
                  value: _vaccineReminders,
                  titleColor: titleColor,
                  muted: muted,
                  onChanged: (val) {
                    setState(() => _vaccineReminders = val);
                    _savePref(_prefVaccineReminders, val);
                  },
                ),
                Divider(height: 1, color: border),
                _goshalaSwitchTile(
                  icon: Icons.crisis_alert_rounded,
                  iconColor: accentIcon,
                  title: 'Village Outbreak Radar (SMS)',
                  subtitle:
                      'Emergency broadcast alerts for contagious cattle diseases',
                  value: _outbreakSmsAlerts,
                  titleColor: titleColor,
                  muted: muted,
                  onChanged: (val) {
                    setState(() => _outbreakSmsAlerts = val);
                    _savePref(_prefOutbreakSms, val);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dedicated page for Goshala Connectivity & Storage
/// (Offline Sync & Local Database, Temporary Image Cache).
class GoshalaConnectivityStorageSettingsScreen extends StatefulWidget {
  const GoshalaConnectivityStorageSettingsScreen({super.key});

  @override
  State<GoshalaConnectivityStorageSettingsScreen> createState() =>
      _GoshalaConnectivityStorageSettingsScreenState();
}

class _GoshalaConnectivityStorageSettingsScreenState
    extends State<GoshalaConnectivityStorageSettingsScreen> {
  static const String _prefOfflineSync = 'goshala_pref_offline_sync';
  static const String _prefCacheSize = 'goshala_pref_cache_size_mb';

  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  bool _offlineSync = true;
  double _cacheSizeMb = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _computeCacheSize();
  }

  Future<void> _computeCacheSize() async {
    try {
      final dir = await getTemporaryDirectory();
      var bytes = 0;
      if (await dir.exists()) {
        await for (final entity in dir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) {
            bytes += await entity.length();
          }
        }
      }
      if (!mounted) return;
      setState(() => _cacheSizeMb = bytes / (1024 * 1024));
    } catch (_) {}
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _offlineSync = prefs.getBool(_prefOfflineSync) ?? true;
      });
    } catch (_) {}
  }

  Future<void> _saveOfflineSync(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefOfflineSync, value);
    } catch (_) {}
  }

  void _clearCache() {
    final isDark = Brand.isDark(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.cleaning_services_rounded, color: Brand.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Clear Cached Data?',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'This will clear temporary image thumbnails and cache files (~${_cacheSizeMb.toStringAsFixed(1)} MB). Your official animal records, medical logs, and login credentials remain safely preserved.',
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppLanguage.t('Cancel'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Brand.green : Brand.forest,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                PaintingBinding.instance.imageCache.clear();
                PaintingBinding.instance.imageCache.clearLiveImages();
                final dir = await getTemporaryDirectory();
                if (await dir.exists()) {
                  await for (final entity in dir.list(followLinks: false)) {
                    try {
                      await entity.delete(recursive: true);
                    } catch (_) {}
                  }
                }
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove(_prefCacheSize);
              } catch (_) {}
              await _computeCacheSize();
              if (!mounted) return;
              _showCompactNotice(
                _messengerKey,
                'Temporary cache cleared. Animal health records are intact.',
              );
            },
            child: const Text(
              'Clear Now',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final accentIcon = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: _goshalaSettingsAppBar(
          context: context,
          title: 'Connectivity & Storage',
          bg: bg,
          titleColor: titleColor,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _goshalaMenuCard(
              cardBg: cardBg,
              border: border,
              children: [
                _goshalaSwitchTile(
                  icon: Icons.cloud_sync_outlined,
                  iconColor: accentIcon,
                  title: 'Offline Sync & Local Database',
                  subtitle:
                      'Save animal profiles and daily care logs without internet',
                  value: _offlineSync,
                  titleColor: titleColor,
                  muted: muted,
                  onChanged: (val) {
                    setState(() => _offlineSync = val);
                    _saveOfflineSync(val);
                  },
                ),
                Divider(height: 1, color: border),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storage_rounded,
                        size: 22,
                        color: Brand.green,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Temporary Image Cache',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_cacheSizeMb.toStringAsFixed(1)} MB in temporary storage',
                              style: TextStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        key: const Key('goshala_settings_clean_cache_btn'),
                        onPressed: _cacheSizeMb > 0 ? _clearCache : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? Brand.green : Brand.forest,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Clean Cache',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dedicated page for Goshala Account & Security
/// (Change Password + Biometric / PIN Shelter Lock).
class GoshalaAccountSecuritySettingsScreen extends StatefulWidget {
  const GoshalaAccountSecuritySettingsScreen({
    required this.state,
    required this.authService,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;

  @override
  State<GoshalaAccountSecuritySettingsScreen> createState() =>
      _GoshalaAccountSecuritySettingsScreenState();
}

class _GoshalaAccountSecuritySettingsScreenState
    extends State<GoshalaAccountSecuritySettingsScreen> {
  static const String _prefBiometricLock = 'goshala_pref_biometric_lock';

  bool _biometricLock = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _biometricLock = prefs.getBool(_prefBiometricLock) ?? false;
      });
    } catch (_) {}
  }

  Future<void> _saveBiometricLock(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefBiometricLock, value);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final accentIcon = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    return Scaffold(
      backgroundColor: bg,
      appBar: _goshalaSettingsAppBar(
        context: context,
        title: 'Account & Security',
        bg: bg,
        titleColor: titleColor,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _goshalaMenuCard(
            cardBg: cardBg,
            border: border,
            children: [
              _goshalaCategoryTile(
                icon: Icons.lock_reset_rounded,
                title: 'Change Password',
                subtitle:
                    'Update account credentials with strength verification',
                titleColor: titleColor,
                muted: muted,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangePasswordScreen(
                        authService: widget.authService,
                        userEmail: widget.state.email,
                      ),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: border),
              _goshalaSwitchTile(
                icon: Icons.fingerprint_rounded,
                iconColor: accentIcon,
                title: 'Biometric / PIN Shelter Lock',
                subtitle:
                    'Require verification before approving animal transfer or adoption',
                value: _biometricLock,
                titleColor: titleColor,
                muted: muted,
                onChanged: (val) {
                  setState(() => _biometricLock = val);
                  _saveBiometricLock(val);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

PreferredSizeWidget _goshalaSettingsAppBar({
  required BuildContext context,
  required String title,
  required Color bg,
  required Color titleColor,
}) {
  return AppBar(
    backgroundColor: bg,
    elevation: 0,
    scrolledUnderElevation: 0,
    titleSpacing: 0,
    leading: IconButton(
      icon: Icon(Icons.arrow_back_rounded, color: titleColor),
      tooltip: 'Back',
      onPressed: () => Navigator.maybePop(context),
    ),
    title: Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: 19,
        color: titleColor,
      ),
    ),
  );
}

void _showCompactNotice(
  GlobalKey<ScaffoldMessengerState> messengerKey,
  String message,
) {
  final messenger = messengerKey.currentState;
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
      backgroundColor: Brand.forest,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

Widget _goshalaSectionTitle(String text, Color color) {
  return Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.7,
        color: color,
      ),
    ),
  );
}

Widget _goshalaMenuCard({
  required Color cardBg,
  required Color border,
  required List<Widget> children,
}) {
  return Material(
    color: cardBg,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

Widget _goshalaSwitchTile({
  required IconData icon,
  required Color iconColor,
  required String title,
  required String subtitle,
  required bool value,
  required Color titleColor,
  required Color muted,
  required ValueChanged<bool> onChanged,
}) {
  return SwitchListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    secondary: Icon(icon, color: iconColor, size: 22),
    title: Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: titleColor,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: TextStyle(fontSize: 11.5, color: muted, height: 1.3),
    ),
    value: value,
    activeThumbColor: Colors.white,
    activeTrackColor: Brand.green,
    onChanged: onChanged,
  );
}

Widget _goshalaCategoryTile({
  Key? key,
  required IconData icon,
  required String title,
  required String subtitle,
  required Color titleColor,
  required Color muted,
  required VoidCallback onTap,
}) {
  return ListTile(
    key: key,
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    leading: Icon(icon, color: Brand.green, size: 22),
    title: Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: titleColor,
      ),
    ),
    subtitle: Text(
      subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11.5, color: muted),
    ),
    trailing: Icon(Icons.chevron_right_rounded, color: muted, size: 20),
  );
}
