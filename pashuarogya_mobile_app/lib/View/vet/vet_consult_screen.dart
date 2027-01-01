import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Model/vet/vet_chat_models.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_veterinary_repository.dart';
import '../../Widgets/app_runtime_states.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';
import 'vet_chat_screen.dart';

class VetConsultScreen extends StatefulWidget {
  const VetConsultScreen({this.onNavigate, super.key});
  final ValueChanged<int>? onNavigate;

  @override
  State<VetConsultScreen> createState() => _VetConsultScreenState();
}

class _VetConsultScreenState extends State<VetConsultScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isRefreshing = false;
  bool _hasError = false;
  final _repository = BackendVeterinaryRepository();

  List<_ConsultQueueItem> _queue = [];
  List<_FarmerChatPreview> _chats = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    VetChatService.instance.addListener(_onChatServiceChanged);
    final doc = VetDoctorRegistry.instance.doctors.first;
    VetChatService.instance.hydratePersistedPrescriptions(doc.id);
    _refreshConsultations();
  }

  void _onChatServiceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    VetChatService.instance.removeListener(_onChatServiceChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          AppLanguage.t('Clinical Consultations'),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
          indicatorWeight: 3,
          labelColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
          unselectedLabelColor: isDark ? Brand.darkMuted : Brand.muted,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
          tabs: [
            Tab(
              text: AppLanguage.tr(
                en: 'Live Queue (${_queue.length})',
                mr: 'थेट रांग (${_queue.length})',
                hi: 'लाइव कतार (${_queue.length})',
              ),
            ),
            Tab(
              text: AppLanguage.tr(
                en: 'Farmer Chat (${_chats.length})',
                mr: 'शेतकरी चॅट (${_chats.length})',
                hi: 'किसान चैट (${_chats.length})',
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildQueueView(context, isDark),
          _buildChatListView(context, isDark),
        ],
      ),
    );
  }

  Future<void> _refreshConsultations() async {
    if (mounted) {
      setState(() {
        _isRefreshing = true;
        _hasError = false;
      });
    }
    try {
      final rows = await _repository.getConsultations();
      final queue = <_ConsultQueueItem>[];
      final chats = <_FarmerChatPreview>[];
      for (final row in rows) {
        final caseId = row['case_id']?.toString();
        final consultationId = row['id']?.toString();
        if (caseId == null || consultationId == null) continue;
        final caseData = await _repository.getCase(caseId);
        final animalId = caseData['animalId']?.toString();
        if (animalId == null) continue;
        final animal = await _repository.getAnimal(animalId);
        final status = row['status']?.toString() ?? 'REQUESTED';
        final type = row['consultation_type']?.toString() ?? 'CHAT';
        final animalName = animal['name']?.toString() ?? 'Animal';
        final animalCode = animal['animalCode']?.toString() ?? caseId;
        final complaint =
            caseData['chiefComplaint']?.toString() ?? 'No complaint supplied.';
        final location = FarmerLocation(
          farmerName: 'Owner details unavailable',
          village: 'Location unavailable',
          fullAddress: 'Location unavailable',
          landmark: 'Not provided',
          phone: 'Not provided',
          latitude: 0,
          longitude: 0,
          animalSummary: '$animalName • $animalCode',
          caseId: caseId,
          urgencyLabel: status,
          accentColor: Brand.green,
          approachRoad: 'Not provided',
        );
        queue.add(
          _ConsultQueueItem(
            farmer: 'Owner details unavailable',
            village: 'Location unavailable',
            animal: '$animalName • Tag: $animalCode',
            reason: complaint,
            waitTime: status,
            type: type,
            priority: status,
            color: Brand.green,
            location: location,
            consultationId: consultationId,
          ),
        );
        chats.add(
          _FarmerChatPreview(
            farmer: 'Owner details unavailable',
            animal: animalName,
            lastMessage: complaint,
            time:
                row['created_at']?.toString() ?? 'Server timestamp unavailable',
            unreadCount: 0,
            isEmergency: false,
            location: location,
            consultationId: consultationId,
          ),
        );
      }
      if (mounted) {
        setState(() {
          _queue = queue;
          _chats = chats;
          _isRefreshing = false;
          _hasError = false;
        });
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _hasError = true;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _hasError = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not load consultations. Please try again.'),
          ),
        );
      }
    }
  }

  Widget _buildQueueView(BuildContext context, bool isDark) {
    if (_isRefreshing) {
      return const AppLoadingStateView();
    }
    if (_hasError) {
      return AppErrorStateView(onRetry: _refreshConsultations);
    }
    if (_queue.isEmpty) {
      return const AppEmptyCasesStateView();
    }
    return RefreshIndicator(
      color: Brand.forest,
      onRefresh: _refreshConsultations,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 90),
        children: [
          // Live status banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'REST Consultation Messaging Active • Video streaming not yet configured',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Brand.darkText : Brand.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Text(
            AppLanguage.tr(
              en: 'Farmers Waiting for Consultation',
              mr: 'सल्लामसलतीसाठी प्रतीक्षेत असलेले शेतकरी',
              hi: 'परामर्श के लिए प्रतीक्षारत किसान',
            ),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          const SizedBox(height: 10),

          ..._queue.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: item.priority == 'Emergency'
                      ? Colors.redAccent.withValues(alpha: 0.7)
                      : (isDark ? Brand.darkBorder : Brand.border),
                  width: item.priority == 'Emergency' ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          item.farmer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${item.priority} • ${item.waitTime}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: item.color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.animal,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Farmer Location & Direct Map Route Strip
                  Material(
                    color: isDark ? Brand.darkBg : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () =>
                          _openFarmerDirections(context, item.location),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF166534)
                                : Brand.green.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: item.priority == 'Emergency'
                                  ? Colors.redAccent
                                  : Brand.green,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.village,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? Colors.white
                                          : Brand.forest,
                                    ),
                                  ),
                                  Text(
                                    item.location.landmark,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: isDark
                                          ? Brand.darkMuted
                                          : Brand.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark ? Brand.darkPale : Brand.green,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.directions_rounded,
                                    size: 13,
                                    color: isDark
                                        ? const Color(0xFF86EFAC)
                                        : Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Directions',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      color: isDark
                                          ? const Color(0xFF86EFAC)
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chief Complaint: ${item.reason}',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: isDark ? Brand.darkText : Brand.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final doc =
                                VetDoctorRegistry.instance.doctors.first;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VetChatScreen(
                                  doctor: doc,
                                  farmerLocation: item.location,
                                  isDoctorView: true,
                                  consultationId: item.consultationId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 15,
                          ),
                          label: Text(AppLanguage.t('Open Chat')),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            foregroundColor: isDark
                                ? Colors.white
                                : Brand.forest,
                            side: BorderSide(
                              color: isDark ? Brand.darkBorder : Brand.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ConsultationScreen(
                                  doctorName: 'Dr. Priya Sharma',
                                  animalName: item.animal,
                                  farmerLocation: item.location,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.videocam_rounded, size: 16),
                          label: Text(AppLanguage.t('Connect Call')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF15803D)
                                : Brand.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChatListView(BuildContext context, bool isDark) {
    final doc = VetDoctorRegistry.instance.doctors.first;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
      itemCount: _chats.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final chat = _chats[i];
        final latestRxMsg = VetChatService.instance.latestPrescriptionForFarmer(
          doc.id,
          chat.farmer,
        );
        final latestRx = latestRxMsg?.prescription;
        final displayLastMsg = latestRx != null
            ? 'E-Prescription sent • ${latestRx.animalName} (${latestRx.medications.length} medicines)'
            : chat.lastMessage;
        final displayTime = latestRxMsg != null ? 'Just now' : chat.time;

        return Material(
          color: isDark ? Brand.darkCard : Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: latestRx != null
                  ? Brand.green.withValues(alpha: 0.5)
                  : (isDark ? Brand.darkBorder : Brand.border),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            leading: CircleAvatar(
              backgroundColor: isDark ? Brand.darkPale : Brand.pale,
              child: Icon(
                Icons.person_rounded,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    chat.farmer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                ),
                if (latestRx != null)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      AppLanguage.t('Rx Sent'),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ),
                Text(
                  displayTime,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: latestRx != null
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: latestRx != null
                        ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                        : (isDark ? Brand.darkMuted : Brand.muted),
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  '${chat.animal} • ${chat.location.village}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                ),
                Text(
                  displayLastMsg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: latestRx != null
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (chat.unreadCount > 0 && latestRx == null) ...[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: chat.isEmergency ? Colors.redAccent : Brand.green,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${chat.unreadCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                IconButton(
                  tooltip: 'Farmer Location & Directions',
                  icon: Icon(
                    Icons.directions_rounded,
                    size: 20,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? Brand.darkPale
                        : Brand.green.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(6),
                    minimumSize: const Size(34, 34),
                  ),
                  onPressed: () =>
                      _openFarmerDirections(context, chat.location),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VetChatScreen(
                    doctor: doc,
                    farmerLocation: chat.location,
                    isDoctorView: true,
                    consultationId: chat.consultationId,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openFarmerDirections(BuildContext context, FarmerLocation location) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FarmerLocationMapScreen(location: location),
      ),
    );
  }
}

class _ConsultQueueItem {
  const _ConsultQueueItem({
    required this.farmer,
    required this.village,
    required this.animal,
    required this.reason,
    required this.waitTime,
    required this.type,
    required this.priority,
    required this.color,
    required this.location,
    required this.consultationId,
  });

  final String farmer, village, animal, reason, waitTime, type, priority;
  final Color color;
  final FarmerLocation location;
  final String consultationId;
}

class _FarmerChatPreview {
  const _FarmerChatPreview({
    required this.farmer,
    required this.animal,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.isEmergency,
    required this.location,
    required this.consultationId,
  });

  final String farmer, animal, lastMessage, time;
  final int unreadCount;
  final bool isEmergency;
  final FarmerLocation location;
  final String consultationId;
}
