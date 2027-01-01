import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_notification_repository.dart';
import '../../Widgets/app_runtime_states.dart';
import '../../Widgets/pashu_app_states.dart';
import '../community/community_alerts_screen.dart';
import '../goshala/goshala_daily_care_screen.dart';
import '../goshala/goshala_requests_screen.dart';
import '../goshala/goshala_transfer_screen.dart';
import '../health/ai_report_screen.dart';
import '../vet/vet_consult_screen.dart';

enum NotificationTab { all, health, appointments, alerts }

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({this.appState, super.key});
  final AppState? appState;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationTab _currentTab = NotificationTab.all;
  bool _isLoading = true;
  String? _loadError;
  final _notificationRepository = BackendNotificationRepository();
  List<_NotificationItemData> _serverNotifications = [];

  @override
  void initState() {
    super.initState();
    _refreshNotifications();
  }

  Future<void> _refreshNotifications() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final rows = await _notificationRepository.list(size: 50);
      final mapped = rows.map(_notificationFromBackend).toList();
      if (!mounted) return;
      setState(() {
        _serverNotifications = mapped;
        _isLoading = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load notifications. Please retry.';
      });
    }
  }

  Future<void> _markAllRead() async {
    try {
      await _notificationRepository.markAllRead();
      if (!mounted) return;
      setState(() {
        _serverNotifications = _serverNotifications
            .map((n) => n.copyWith(isRead: true))
            .toList();
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  _NotificationItemData _notificationFromBackend(Map<String, Object?> row) {
    final type = (row['notification_type']?.toString() ?? '').toUpperCase();
    final categories = switch (type) {
      'CONSULTATION' || 'CASE_ASSIGNMENT' => const {NotificationTab.appointments},
      'COMMUNITY_ALERT' => const {NotificationTab.alerts},
      'PREVENTIVE_REMINDER' || 'HEALTH_CASE' || 'TREATMENT' => const {NotificationTab.health},
      _ => const {NotificationTab.health, NotificationTab.alerts},
    };
    final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
    final isRead = row['is_read'] == true ||
        row['read_at']?.toString().isNotEmpty == true;
    return _NotificationItemData(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? 'Notification',
      subtitle: row['body']?.toString() ?? '',
      time: createdAt == null
          ? 'Server timestamp unavailable'
          : _formatTime(createdAt),
      categories: categories,
      icon: type == 'CONSULTATION' || type == 'CASE_ASSIGNMENT'
          ? Icons.medical_services_rounded
          : type == 'COMMUNITY_ALERT'
          ? Icons.campaign_rounded
          : type.contains('GOSHALA') || type.contains('TRANSFER')
          ? Icons.home_work_rounded
          : Icons.notifications_rounded,
      iconColor: type == 'COMMUNITY_ALERT'
          ? const Color(0xFFE11D48)
          : Brand.green,
      iconBgColor: type == 'COMMUNITY_ALERT'
          ? const Color(0xFFFFF1F2)
          : const Color(0xFFECFDF3),
      entityType: row['entity_type']?.toString().toUpperCase(),
      entityId: row['entity_id']?.toString(),
      isRead: isRead,
    );
  }

  static String _formatTime(DateTime date) {
    final local = date.toLocal();
    return '${local.day}/${local.month}/${local.year} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _navigateToDestination(_NotificationItemData item) async {
    if (!item.isRead) {
      try {
        await _notificationRepository.markRead(item.id);
        if (mounted) {
          setState(() {
            _serverNotifications = _serverNotifications
                .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
                .toList();
          });
        }
      } on BackendApiException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        }
        return;
      }
    }
    if (!mounted) return;
    final state = widget.appState ?? AppState.instance;

    switch (item.entityType) {
      case 'HEALTH_CASE':
        if (item.entityId != null && item.entityId!.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AiReportScreen(caseId: item.entityId),
            ),
          );
        }
        break;
      case 'CONSULTATION':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VetConsultScreen()),
        );
        break;
      case 'COMMUNITY_ALERT':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CommunityAlertsScreen(
              appState: state,
              farmerName: state.displayName,
              farmerVillage: state.village,
            ),
          ),
        );
        break;
      case 'SHELTER_REQUEST':
      case 'GOSHALA_INTAKE':
        if (state.role == UserRole.goshala) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  GoshalaRequestsScreen(state: state, showBackButton: true),
            ),
          );
        }
        break;
      case 'ANIMAL_TRANSFER':
        if (state.role == UserRole.goshala) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  GoshalaTransferScreen(state: state, initialTabIndex: 1),
            ),
          );
        }
        break;
      case 'CARE_LOG':
        if (state.role == UserRole.goshala) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GoshalaDailyCareHubScreen(state: state),
            ),
          );
        }
        break;
      default:
        break;
    }
  }

  int get _unreadCount => _serverNotifications.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    final filtered = _serverNotifications.where((n) {
      if (_currentTab == NotificationTab.all) return true;
      return n.categories.contains(_currentTab);
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 19.5,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            if (!_isLoading)
              Text(
                _unreadCount > 0 ? '$_unreadCount unread' : 'All caught up',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text(
                'Mark all read',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFF4ADE80) : Brand.green,
                ),
              ),
            ),
        ],
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        titleSpacing: 0,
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
                  _buildTabChip('All', NotificationTab.all, isDark),
                  const SizedBox(width: 8),
                  _buildTabChip('Health', NotificationTab.health, isDark),
                  const SizedBox(width: 8),
                  _buildTabChip(
                    'Appointments',
                    NotificationTab.appointments,
                    isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildTabChip('Alerts', NotificationTab.alerts, isDark),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const AppLoadingStateView()
                : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            color: Brand.danger,
                            size: 38,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isDark ? Colors.white : Brand.forest,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _refreshNotifications,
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
                : RefreshIndicator(
                    onRefresh: _refreshNotifications,
                    color: Brand.green,
                    child: filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 32,
                            ),
                            children: [
                              PashuEmptyCard(
                                title: 'No notifications yet',
                                subtitle:
                                    'You are all caught up with server alerts',
                                buttonText: 'Refresh',
                                onAction: _refreshNotifications,
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                            itemCount: filtered.length,
                            separatorBuilder: (_, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return _buildNotificationCard(item, isDark);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip(String label, NotificationTab tab, bool isDark) {
    final isSelected = _currentTab == tab;
    return InkWell(
      onTap: () => setState(() => _currentTab = tab),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Brand.green
              : (isDark ? Brand.darkSurface : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Brand.green
                : (isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: isSelected
                ? Colors.white
                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(_NotificationItemData item, bool isDark) {
    return Material(
      color: isDark ? Brand.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _navigateToDestination(item),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: !item.isRead
                  ? item.iconColor.withValues(alpha: 0.45)
                  : (isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
              width: !item.isRead ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? item.iconColor.withValues(alpha: 0.18)
                      : item.iconBgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item.icon,
                  color: isDark ? const Color(0xFF86EFAC) : item.iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: item.isRead
                                  ? FontWeight.w700
                                  : FontWeight.w900,
                              fontSize: 14.5,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: item.iconColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? Brand.darkMuted
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? Brand.darkMuted : const Color(0xFF94A3B8),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationItemData {
  const _NotificationItemData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.categories,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.isRead,
    this.entityType,
    this.entityId,
  });

  final String id;
  final String title;
  final String subtitle;
  final String time;
  final Set<NotificationTab> categories;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final bool isRead;
  final String? entityType;
  final String? entityId;

  _NotificationItemData copyWith({bool? isRead}) => _NotificationItemData(
    id: id,
    title: title,
    subtitle: subtitle,
    time: time,
    categories: categories,
    icon: icon,
    iconColor: iconColor,
    iconBgColor: iconBgColor,
    isRead: isRead ?? this.isRead,
    entityType: entityType,
    entityId: entityId,
  );
}
