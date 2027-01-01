import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_notification_repository.dart';
import 'change_password_screen.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({this.state, super.key});
  final AppState? state;

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  final _notifRepo = BackendNotificationRepository();
  late bool _isDarkMode;
  bool _pushEnabled = true;
  bool _caseUpdates = true;
  bool _appointmentUpdates = true;
  bool _preventiveReminders = true;
  bool _communityAlerts = true;
  bool _loadingPrefs = true;
  bool _savingPrefs = false;
  String? _prefsError;
  double _cacheSizeMb = 0.0;

  AppState get _effectiveState => widget.state ?? AppState.instance;

  @override
  void initState() {
    super.initState();
    _isDarkMode = _effectiveState.isDarkMode;
    _effectiveState.addListener(_onAppStateChanged);
    _loadPrefs();
    _computeCacheSize();
  }

  @override
  void dispose() {
    _effectiveState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    if (mounted) {
      setState(() => _isDarkMode = _effectiveState.isDarkMode);
    }
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await _notifRepo.getPreferences();
      if (!mounted) return;
      setState(() {
        _pushEnabled = prefs['push_enabled'] != false;
        _caseUpdates = prefs['case_updates'] != false;
        _appointmentUpdates = prefs['appointment_updates'] != false;
        _preventiveReminders = prefs['preventive_reminders'] != false;
        _communityAlerts = prefs['community_alerts'] != false;
        _loadingPrefs = false;
        _prefsError = null;
      });
    } on BackendApiException catch (e) {
      if (mounted) {
        setState(() {
          _loadingPrefs = false;
          _prefsError = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingPrefs = false;
          _prefsError = 'Could not load notification preferences.';
        });
      }
    }
  }

  Future<void> _savePrefs({
    bool? pushEnabled,
    bool? caseUpdates,
    bool? appointmentUpdates,
    bool? preventiveReminders,
    bool? communityAlerts,
  }) async {
    if (_savingPrefs) return;
    final prev = (
      _pushEnabled,
      _caseUpdates,
      _appointmentUpdates,
      _preventiveReminders,
      _communityAlerts,
    );
    setState(() {
      _pushEnabled = pushEnabled ?? _pushEnabled;
      _caseUpdates = caseUpdates ?? _caseUpdates;
      _appointmentUpdates = appointmentUpdates ?? _appointmentUpdates;
      _preventiveReminders = preventiveReminders ?? _preventiveReminders;
      _communityAlerts = communityAlerts ?? _communityAlerts;
      _savingPrefs = true;
    });
    try {
      await _notifRepo.updatePreferences(
        pushEnabled: _pushEnabled,
        caseUpdates: _caseUpdates,
        appointmentUpdates: _appointmentUpdates,
        preventiveReminders: _preventiveReminders,
        communityAlerts: _communityAlerts,
        marketing: false,
      );
      if (mounted) setState(() => _prefsError = null);
    } on BackendApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pushEnabled = prev.$1;
        _caseUpdates = prev.$2;
        _appointmentUpdates = prev.$3;
        _preventiveReminders = prev.$4;
        _communityAlerts = prev.$5;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _savingPrefs = false);
    }
  }

  Future<void> _computeCacheSize() async {
    try {
      final dir = await getTemporaryDirectory();
      int bytes = 0;
      if (await dir.exists()) {
        await for (final entity in dir.list(recursive: true, followLinks: false)) {
          if (entity is File) {
            try {
              bytes += await entity.length();
            } catch (_) {}
          }
        }
      }
      if (mounted) {
        setState(() => _cacheSizeMb = bytes / (1024 * 1024));
      }
    } catch (_) {
      if (mounted) setState(() => _cacheSizeMb = 0.0);
    }
  }

  Future<void> _toggleTheme(bool value) async {
    setState(() => _isDarkMode = value);
    await _effectiveState.setDarkMode(value);
  }

  Future<void> _clearCacheNow() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    try {
      final dir = await getTemporaryDirectory();
      if (await dir.exists()) {
        await for (final entity in dir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {}
    await _computeCacheSize();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Temporary cache cleared. Server records remain safe.'),
        backgroundColor: Brand.forest,
      ),
    );
  }

  void _clearCache() {
    final isDark = Theme.of(context).brightness == Brightness.dark || _isDarkMode;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.cleaning_services_rounded, color: Brand.green),
            const SizedBox(width: 8),
            Text(
              'Clear Cached Data?',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
          ],
        ),
        content: Text(
          'This will clear temporary image and cache files (${_cacheSizeMb.toStringAsFixed(2)} MB). Your official animal records and login session remain untouched.',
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
              'Cancel',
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _clearCacheNow();
            },
            child: const Text('Clear Now', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark || _isDarkMode;
    final headerColor = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Brand.forest),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLanguage.t('App Settings'),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          Text(
            AppLanguage.t('Language & Display'),
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          _buildCard(
            isDark: isDark,
            children: [
              _buildSwitchTile(
                isDark: isDark,
                title: AppLanguage.tr(
                  en: 'Dark Theme',
                  mr: 'डार्क थीम (डार्क मोड)',
                  hi: 'डार्क थीम',
                ),
                subtitle: AppLanguage.tr(
                  en: 'Switch between Light Mode and Dark Mode across all pages',
                  mr: 'सर्व पानांवर लाइट मोड आणि डार्क मोड दरम्यान बदला',
                  hi: 'सभी पेजों पर लाइट मोड और डार्क मोड के बीच बदलें',
                ),
                value: _isDarkMode,
                onChanged: _toggleTheme,
                icon: _isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: _isDarkMode ? const Color(0xFFFBBF24) : const Color(0xFF475569),
              ),
              Divider(height: 1, color: isDark ? Brand.darkBorder : Brand.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          size: 19,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLanguage.t('App Language'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppLanguage.t('Translate the entire app to English, Marathi or Hindi'),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final opt in [
                          ('English', 'English', _effectiveState.isEnglish),
                          ('मराठी', 'मराठी', _effectiveState.isMarathi),
                          ('हिंदी', 'हिन्दी', _effectiveState.isHindi),
                        ]) ...[
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _effectiveState.setLanguage(opt.$2),
                              child: Container(
                                margin: EdgeInsets.only(right: opt.$1 == 'हिंदी' ? 0 : 8),
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: opt.$3
                                      ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                                      : (isDark ? Brand.darkBg : Brand.cream),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: opt.$3
                                        ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                        : (isDark ? Brand.darkBorder : Brand.border),
                                  ),
                                ),
                                child: Text(
                                  opt.$1,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: opt.$3
                                        ? Colors.white
                                        : (isDark ? Brand.darkText : Brand.ink),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          Text(
            'Notifications & Alerts (Server Synced)',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          _buildCard(
            isDark: isDark,
            children: _loadingPrefs
                ? const [
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ]
                : [
                    if (_prefsError != null)
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _prefsError!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _loadPrefs,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    _buildSwitchTile(
                      isDark: isDark,
                      title: 'Push Notifications',
                      subtitle: 'Master toggle for real-time FCM alerts',
                      value: _pushEnabled,
                      onChanged: _savingPrefs
                          ? null
                          : (v) => _savePrefs(pushEnabled: v),
                      icon: Icons.notifications_active_outlined,
                    ),
                    Divider(
                      height: 1,
                      indent: 48,
                      color: isDark ? Brand.darkBorder : const Color(0xFFF1F5F9),
                    ),
                    _buildSwitchTile(
                      isDark: isDark,
                      title: 'Health Case Updates',
                      subtitle: 'Transfers, intake requests, and vet assignment alerts',
                      value: _caseUpdates,
                      onChanged: _savingPrefs || !_pushEnabled
                          ? null
                          : (v) => _savePrefs(caseUpdates: v),
                      icon: Icons.medical_information_outlined,
                    ),
                    Divider(
                      height: 1,
                      indent: 48,
                      color: isDark ? Brand.darkBorder : const Color(0xFFF1F5F9),
                    ),
                    _buildSwitchTile(
                      isDark: isDark,
                      title: 'Consultation Updates',
                      subtitle: 'Appointment scheduling, active chat, and status updates',
                      value: _appointmentUpdates,
                      onChanged: _savingPrefs || !_pushEnabled
                          ? null
                          : (v) => _savePrefs(appointmentUpdates: v),
                      icon: Icons.event_available_outlined,
                    ),
                    Divider(
                      height: 1,
                      indent: 48,
                      color: isDark ? Brand.darkBorder : const Color(0xFFF1F5F9),
                    ),
                    _buildSwitchTile(
                      isDark: isDark,
                      title: 'Preventive Reminders',
                      subtitle: 'Vaccination and deworming reminders',
                      value: _preventiveReminders,
                      onChanged: _savingPrefs || !_pushEnabled
                          ? null
                          : (v) => _savePrefs(preventiveReminders: v),
                      icon: Icons.vaccines_outlined,
                    ),
                    Divider(
                      height: 1,
                      indent: 48,
                      color: isDark ? Brand.darkBorder : const Color(0xFFF1F5F9),
                    ),
                    _buildSwitchTile(
                      isDark: isDark,
                      title: 'Verified Community Alerts',
                      subtitle: 'Published regional disease advisories',
                      value: _communityAlerts,
                      onChanged: _savingPrefs || !_pushEnabled
                          ? null
                          : (v) => _savePrefs(communityAlerts: v),
                      icon: Icons.crisis_alert_rounded,
                    ),
                  ],
          ),
          const SizedBox(height: 22),

          Text(
            'Account & Security',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          _buildCard(
            isDark: isDark,
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.lock_reset_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Change Password',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                subtitle: Text(
                  'Update account credentials via Firebase Authentication',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChangePasswordScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 22),

          Text(
            'Storage & Cache Optimization',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          _buildCard(
            isDark: isDark,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.storage_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Temporary Cache',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_cacheSizeMb.toStringAsFixed(2)} MB in temporary storage',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _clearCache,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? Brand.green : Brand.forest,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                      ),
                      child: const Text('Clean Cache', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required bool isDark, required List<Widget> children}) {
    return Material(
      color: isDark ? Brand.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildSwitchTile({
    required bool isDark,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
    required IconData icon,
    Color? iconColor,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Brand.green,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      secondary: Icon(
        icon,
        color: iconColor ?? (isDark ? const Color(0xFF86EFAC) : const Color(0xFF475569)),
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 13.5,
          color: isDark ? Colors.white : Brand.forest,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 11,
          color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
          height: 1.3,
        ),
      ),
    );
  }
}
