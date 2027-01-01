import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_notification_repository.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final _repo = BackendNotificationRepository();
  List<Map<String, Object?>> _alerts = const [];
  bool _loading = true;
  String? _error;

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
      final rows = await _repo.list(page: 0, size: 50);
      if (mounted) {
        setState(() {
          _alerts = rows;
          _loading = false;
        });
      }
    } on BackendApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load alerts right now.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Care reminders & alerts')),
      body: RefreshIndicator(
        onRefresh: _load,
        color: Brand.green,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(_error!, style: const TextStyle(color: Brand.muted)),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _load, child: const Text('Retry')),
                ],
              )
            : _alerts.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 48,
                    color: Brand.muted,
                  ),
                  SizedBox(height: 12),
                  Center(
                    child: Text(
                      'No alerts or reminders yet.',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: _alerts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final row = _alerts[index];
                  final type = (row['notification_type']?.toString() ?? '')
                      .toUpperCase();
                  final isRead = row['is_read'] == true;
                  final icon = switch (type) {
                    'PREVENTIVE_REMINDER' => Icons.vaccines_outlined,
                    'CONSULTATION' => Icons.medical_services_outlined,
                    'COMMUNITY_ALERT' => Icons.campaign_outlined,
                    _ => Icons.notifications_active_outlined,
                  };
                  final color = type == 'COMMUNITY_ALERT'
                      ? Brand.amber
                      : Brand.green;
                  return _Alert(
                    icon: icon,
                    title: row['title']?.toString() ?? 'Alert',
                    detail: row['body']?.toString() ?? '',
                    when: row['created_at']?.toString() ?? '',
                    color: color,
                    isRead: isRead,
                    onTap: () async {
                      final id = row['id']?.toString();
                      if (!isRead && id != null && id.isNotEmpty) {
                        try {
                          await _repo.markRead(id);
                          await _load();
                        } catch (_) {}
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  const _Alert({
    required this.icon,
    required this.title,
    required this.detail,
    required this.when,
    required this.color,
    required this.isRead,
    required this.onTap,
  });
  final IconData icon;
  final String title, detail, when;
  final Color color;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.w700 : FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  if (when.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      when,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
