import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_community_repository.dart';

class CommunityAlertsScreen extends StatefulWidget {
  final AppState? appState;
  final String? farmerName;
  final String? farmerVillage;

  const CommunityAlertsScreen({
    super.key,
    this.appState,
    this.farmerName,
    this.farmerVillage,
  });

  @override
  State<CommunityAlertsScreen> createState() => _CommunityAlertsScreenState();
}

class _CommunityAlertsScreenState extends State<CommunityAlertsScreen> {
  final _communityRepository = BackendCommunityRepository();
  List<Map<String, Object?>> _alerts = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPublishedAlerts();
  }

  Future<void> _loadPublishedAlerts() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final rows = await _communityRepository.getPublishedAlerts();
      if (!mounted) return;
      setState(() {
        _alerts = rows;
        _isLoading = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load verified community alerts. Please retry.';
        _isLoading = false;
      });
    }
  }

  Future<void> _dialHelpline() async {
    final uri = Uri(scheme: 'tel', path: '1962');
    try {
      await launchUrl(uri);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open dialer. Please dial 1962 directly.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Community Alerts',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 19,
                color: titleColor,
              ),
            ),
            Text(
              'Verified disease advisories & notices',
              style: TextStyle(fontSize: 11.5, color: muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Call 1962 Livestock Helpline',
            icon: const Icon(Icons.phone_in_talk_rounded, color: Brand.danger),
            onPressed: _dialHelpline,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPublishedAlerts,
        color: Brand.green,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B1417) : const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Brand.danger.withValues(alpha: isDark ? 0.4 : 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emergency_rounded, color: Brand.danger, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Livestock Emergency Helpline',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                            color: isDark ? Colors.white : Brand.danger,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Suspected outbreak? Isolate affected animals and call 1962 immediately.',
                          style: TextStyle(fontSize: 12, color: muted, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _dialHelpline,
                    child: const Text(
                      'Call 1962',
                      style: TextStyle(
                        color: Brand.danger,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator(color: Brand.green)),
              )
            else if (_error != null)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_rounded, color: Brand.danger, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: titleColor, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _loadPublishedAlerts,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else if (_alerts.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 46,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No verified alerts published',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Only administrator-reviewed community disease advisories appear here. Pull down to refresh.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: muted, height: 1.4),
                    ),
                  ],
                ),
              )
            else
              ..._alerts.map((row) => _buildAlertCard(row, isDark, titleColor, muted)),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(
    Map<String, Object?> row,
    bool isDark,
    Color titleColor,
    Color muted,
  ) {
    final title = row['title']?.toString().trim();
    final message = row['message']?.toString().trim() ?? '';
    final severity = (row['severity']?.toString().trim() ?? 'ADVISORY').toUpperCase();
    final species = row['species']?.toString().trim();
    final symptomGroup = row['symptom_group']?.toString().trim();
    final publishedAt = DateTime.tryParse(row['published_at']?.toString() ?? '');
    final dateLabel = publishedAt == null
        ? 'Published time unavailable'
        : '${publishedAt.toLocal().day.toString().padLeft(2, '0')}/${publishedAt.toLocal().month.toString().padLeft(2, '0')}/${publishedAt.toLocal().year}';
    final isHigh = severity == 'HIGH' || severity == 'CRITICAL' || severity == 'EMERGENCY';
    final badgeColor = isHigh ? Brand.danger : const Color(0xFFD97706);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHigh
              ? Brand.danger.withValues(alpha: 0.35)
              : (isDark ? Brand.darkBorder : Brand.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  severity,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: badgeColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(dateLabel, style: TextStyle(fontSize: 11.5, color: muted)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title == null || title.isEmpty ? 'Verified Community Alert' : title,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15.5,
              color: titleColor,
            ),
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
              ),
            ),
          ],
          if ((species != null && species.isNotEmpty) ||
              (symptomGroup != null && symptomGroup.isNotEmpty)) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (species != null && species.isNotEmpty)
                  _chip('Species: $species', isDark),
                if (symptomGroup != null && symptomGroup.isNotEmpty)
                  _chip('Symptoms: $symptomGroup', isDark),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Verified advisory only. Consult a registered veterinarian for individual animal care.',
            style: TextStyle(fontSize: 11, color: muted, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkPale : Brand.pale,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
        ),
      ),
    );
  }
}
