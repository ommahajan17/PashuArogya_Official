import 'package:material_ui/material_ui.dart';

import '../../Model/animals/animal.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_notification_repository.dart';

class AutomatedRemindersScreen extends StatefulWidget {
  const AutomatedRemindersScreen({required this.animal, super.key});
  final Animal animal;

  @override
  State<AutomatedRemindersScreen> createState() =>
      _AutomatedRemindersScreenState();
}

class _AutomatedRemindersScreenState extends State<AutomatedRemindersScreen> {
  final _repo = BackendNotificationRepository();

  bool _loading = true;
  bool _saving = false;
  String? _error;

  bool _pushEnabled = true;
  bool _caseUpdates = true;
  bool _appointmentUpdates = true;
  bool _preventiveReminders = true;
  bool _communityAlerts = true;
  bool _marketing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final prefs = await _repo.getPreferences();
      if (!mounted) return;
      setState(() {
        _pushEnabled = prefs['push_enabled'] != false;
        _caseUpdates = prefs['case_updates'] != false;
        _appointmentUpdates = prefs['appointment_updates'] != false;
        _preventiveReminders = prefs['preventive_reminders'] != false;
        _communityAlerts = prefs['community_alerts'] != false;
        _marketing = prefs['marketing'] == true;
        _loading = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load reminder preferences.';
        _loading = false;
      });
    }
  }

  Future<void> _save({
    bool? pushEnabled,
    bool? caseUpdates,
    bool? appointmentUpdates,
    bool? preventiveReminders,
    bool? communityAlerts,
    bool? marketing,
  }) async {
    final prev = (
      _pushEnabled,
      _caseUpdates,
      _appointmentUpdates,
      _preventiveReminders,
      _communityAlerts,
      _marketing,
    );
    setState(() {
      if (pushEnabled != null) _pushEnabled = pushEnabled;
      if (caseUpdates != null) _caseUpdates = caseUpdates;
      if (appointmentUpdates != null) _appointmentUpdates = appointmentUpdates;
      if (preventiveReminders != null) {
        _preventiveReminders = preventiveReminders;
      }
      if (communityAlerts != null) _communityAlerts = communityAlerts;
      if (marketing != null) _marketing = marketing;
      _saving = true;
    });
    try {
      await _repo.updatePreferences(
        pushEnabled: _pushEnabled,
        caseUpdates: _caseUpdates,
        appointmentUpdates: _appointmentUpdates,
        preventiveReminders: _preventiveReminders,
        communityAlerts: _communityAlerts,
        marketing: _marketing,
      );
      if (!mounted) return;
      setState(() => _saving = false);
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _pushEnabled = prev.$1;
        _caseUpdates = prev.$2;
        _appointmentUpdates = prev.$3;
        _preventiveReminders = prev.$4;
        _communityAlerts = prev.$5;
        _marketing = prev.$6;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pushEnabled = prev.$1;
        _caseUpdates = prev.$2;
        _appointmentUpdates = prev.$3;
        _preventiveReminders = prev.$4;
        _communityAlerts = prev.$5;
        _marketing = prev.$6;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save reminder preferences.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Automated Reminders',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: titleColor,
              ),
            ),
            Text(
              'Account-level alerts (viewing from ${widget.animal.name})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: muted),
            ),
          ],
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(color: titleColor),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Brand.green))
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: Brand.danger,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: [
                if (_saving)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    color: Brand.green,
                  ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Brand.forest, Brand.green],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _pushEnabled
                              ? 'Push reminders are enabled on your registered devices via Firebase Cloud Messaging.'
                              : 'Push notifications are currently paused. Turn them back on to receive timely care alerts.',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _switchTile(
                  isDark: isDark,
                  icon: Icons.notifications_rounded,
                  title: 'Push Notifications (FCM)',
                  subtitle: 'Master switch for mobile push notifications.',
                  value: _pushEnabled,
                  onChanged: (v) => _save(pushEnabled: v),
                ),
                const SizedBox(height: 10),
                _switchTile(
                  isDark: isDark,
                  icon: Icons.vaccines_rounded,
                  title: 'Preventive Care Reminders',
                  subtitle: 'Vaccination and deworming reminders logged on your animals.',
                  value: _preventiveReminders,
                  onChanged: (v) => _save(preventiveReminders: v),
                ),
                const SizedBox(height: 10),
                _switchTile(
                  isDark: isDark,
                  icon: Icons.medical_services_rounded,
                  title: 'Health Case Updates',
                  subtitle: 'Status changes, vet assignments, and treatment updates.',
                  value: _caseUpdates,
                  onChanged: (v) => _save(caseUpdates: v),
                ),
                const SizedBox(height: 10),
                _switchTile(
                  isDark: isDark,
                  icon: Icons.event_available_rounded,
                  title: 'Consultation & Follow-Up Alerts',
                  subtitle: 'Appointment bookings, messages, and scheduled follow-ups.',
                  value: _appointmentUpdates,
                  onChanged: (v) => _save(appointmentUpdates: v),
                ),
                const SizedBox(height: 10),
                _switchTile(
                  isDark: isDark,
                  icon: Icons.campaign_rounded,
                  title: 'Verified Community Disease Alerts',
                  subtitle: 'Administrator-reviewed outbreak advisories.',
                  value: _communityAlerts,
                  onChanged: (v) => _save(communityAlerts: v),
                ),
              ],
            ),
    );
  }

  Widget _switchTile({
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.pale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: isDark ? const Color(0xFF4ADE80) : Brand.green,
            onChanged: _saving ? null : onChanged,
          ),
        ],
      ),
    );
  }
}
