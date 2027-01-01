import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_notification_repository.dart';
import '../community/community_alerts_screen.dart';

enum VetNotificationTab { all, cases, appointments, alerts }

class _VetNotificationItemData {
  const _VetNotificationItemData({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isRead,
    required this.categories,
    required this.icon,
    required this.iconColor,
    required this.iconBgLight,
    required this.iconBgDark,
    this.entityType,
    this.entityId,
  });

  final String id;
  final String type;
  final String title;
  final String subtitle;
  final String time;
  final bool isRead;
  final Set<VetNotificationTab> categories;
  final IconData icon;
  final Color iconColor;
  final Color iconBgLight;
  final Color iconBgDark;
  final String? entityType;
  final String? entityId;
}

/// Live Veterinary Notifications screen backed by Spring Boot
/// (`GET /api/v1/notifications`, `PATCH /{id}/read`, `POST /read-all`).
class VetNotificationsScreen extends StatefulWidget {
  const VetNotificationsScreen({
    this.onNavigate,
    this.doctorName = 'Veterinarian',
    this.clinicLocation = '',
    super.key,
  });

  final ValueChanged<int>? onNavigate;
  final String doctorName;
  final String clinicLocation;

  @override
  State<VetNotificationsScreen> createState() => _VetNotificationsScreenState();
}

class _VetNotificationsScreenState extends State<VetNotificationsScreen> {
  final _repository = BackendNotificationRepository();
  VetNotificationTab _selectedTab = VetNotificationTab.all;
  List<_VetNotificationItemData> _items = const [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final rows = await _repository.list(page: 0, size: 50);
      final mapped = rows.map(_mapRow).toList(growable: false);
      if (mounted) {
        setState(() {
          _items = mapped;
          _isLoading = false;
        });
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.message;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadError = 'Could not load notifications. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  _VetNotificationItemData _mapRow(Map<String, Object?> row) {
    final type = (row['notification_type']?.toString() ?? 'CASE_UPDATE')
        .toUpperCase();
    final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
    final timeLabel = createdAt == null ? '' : _formatTime(createdAt.toLocal());
    final categories = <VetNotificationTab>{};
    IconData icon = Icons.notifications_active_rounded;
    Color iconColor = const Color(0xFFEA580C);
    Color bgLight = const Color(0xFFFFF7ED);
    Color bgDark = const Color(0xFF451A03);

    switch (type) {
      case 'CONSULTATION':
        categories.add(VetNotificationTab.appointments);
        icon = Icons.medical_services_rounded;
        iconColor = const Color(0xFF2563EB);
        bgLight = const Color(0xFFEFF6FF);
        bgDark = const Color(0xFF172554);
        break;
      case 'COMMUNITY_ALERT':
        categories.add(VetNotificationTab.alerts);
        icon = Icons.campaign_rounded;
        break;
      case 'PREVENTIVE_REMINDER':
        categories.addAll({
          VetNotificationTab.appointments,
          VetNotificationTab.alerts,
        });
        icon = Icons.event_repeat_rounded;
        iconColor = const Color(0xFF7C3AED);
        bgLight = const Color(0xFFF5F3FF);
        bgDark = const Color(0xFF3B0764);
        break;
      default:
        categories.add(VetNotificationTab.cases);
        if ((row['priority']?.toString() ?? '').toUpperCase() == 'HIGH') {
          categories.add(VetNotificationTab.alerts);
          icon = Icons.emergency_rounded;
          iconColor = const Color(0xFFDC2626);
          bgLight = const Color(0xFFFEF2F2);
          bgDark = const Color(0xFF450A0A);
        }
    }

    return _VetNotificationItemData(
      id: row['id']?.toString() ?? '',
      type: type,
      title: row['title']?.toString() ?? 'Notification',
      subtitle: row['body']?.toString() ?? '',
      time: timeLabel,
      isRead: row['is_read'] == true,
      categories: categories,
      icon: icon,
      iconColor: iconColor,
      iconBgLight: bgLight,
      iconBgDark: bgDark,
      entityType: row['entity_type']?.toString(),
      entityId: row['entity_id']?.toString(),
    );
  }

  static String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  List<_VetNotificationItemData> get _filteredItems {
    if (_selectedTab == VetNotificationTab.all) return _items;
    return _items
        .where((item) => item.categories.contains(_selectedTab))
        .toList(growable: false);
  }

  Future<void> _markAllRead() async {
    try {
      await _repository.markAllRead();
      if (!mounted) return;
      await _loadNotifications();
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _openNotification(_VetNotificationItemData item) async {
    if (!item.isRead && item.id.isNotEmpty) {
      try {
        await _repository.markRead(item.id);
        await _loadNotifications();
      } catch (_) {}
    }
    if (!mounted) return;

    if (item.type == 'COMMUNITY_ALERT') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CommunityAlertsScreen(
            appState: AppState.instance,
            farmerName: widget.doctorName,
            farmerVillage: widget.clinicLocation,
          ),
        ),
      );
      return;
    }

    if (item.type == 'CONSULTATION') {
      if (Navigator.canPop(context)) Navigator.pop(context);
      widget.onNavigate?.call(2);
      return;
    }

    if (Navigator.canPop(context)) Navigator.pop(context);
    widget.onNavigate?.call(1);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final filtered = _filteredItems;
    final hasUnread = _items.any((i) => !i.isRead);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? Brand.darkBg : Colors.white,
        elevation: 0,
        leading: BackButton(color: isDark ? Colors.white : Brand.ink),
        titleSpacing: 0,
        title: Text(
          AppLanguage.t('Notifications'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: _markAllRead,
              child: Text(
                AppLanguage.t('Mark all read'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterPill(
                    key: const Key('vet_notif_tab_all'),
                    label: AppLanguage.t('All'),
                    tab: VetNotificationTab.all,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterPill(
                    key: const Key('vet_notif_tab_cases'),
                    label: AppLanguage.t('Cases'),
                    tab: VetNotificationTab.cases,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterPill(
                    key: const Key('vet_notif_tab_appointments'),
                    label: AppLanguage.t('Appointments'),
                    tab: VetNotificationTab.appointments,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterPill(
                    key: const Key('vet_notif_tab_alerts'),
                    label: AppLanguage.t('Alerts'),
                    tab: VetNotificationTab.alerts,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 42,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isDark ? Brand.darkText : Brand.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _loadNotifications,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadNotifications,
                    color: Brand.green,
                    child: filtered.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 48,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: Text(
                                  'No notifications yet',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : Brand.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: Text(
                                  'Updates for assigned cases, consultations, and alerts will appear here.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? Brand.darkMuted
                                        : Brand.muted,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, index) {
                              final item = filtered[index];
                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _openNotification(item),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: item.isRead
                                        ? (isDark
                                              ? Brand.darkCard
                                              : Colors.white)
                                        : (isDark
                                              ? Brand.darkPale
                                              : Brand.pale.withValues(
                                                  alpha: 0.45,
                                                )),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: item.isRead
                                          ? (isDark
                                                ? Brand.darkBorder
                                                : Brand.border)
                                          : Brand.green.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? item.iconBgDark
                                              : item.iconBgLight,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          item.icon,
                                          color: item.iconColor,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.title,
                                                    style: TextStyle(
                                                      fontWeight: item.isRead
                                                          ? FontWeight.w700
                                                          : FontWeight.w900,
                                                      fontSize: 14,
                                                      color: isDark
                                                          ? Colors.white
                                                          : Brand.ink,
                                                    ),
                                                  ),
                                                ),
                                                if (!item.isRead)
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: Brand.green,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                  ),
                                              ],
                                            ),
                                            if (item.subtitle.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                item.subtitle,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: isDark
                                                      ? Brand.darkMuted
                                                      : Brand.muted,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                            if (item.time.isNotEmpty) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                item.time,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: isDark
                                                      ? Brand.darkMuted
                                                      : Brand.muted,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required Key key,
    required String label,
    required VetNotificationTab tab,
    required bool isDark,
  }) {
    final selected = _selectedTab == tab;
    return GestureDetector(
      key: key,
      onTap: () => setState(() => _selectedTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Brand.green
              : (isDark ? Brand.darkCard : const Color(0xFFF3F4F6)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? Brand.green
                : (isDark ? Brand.darkBorder : Brand.border),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: selected
                ? Colors.white
                : (isDark ? Brand.darkText : Brand.ink),
          ),
        ),
      ),
    );
  }
}
