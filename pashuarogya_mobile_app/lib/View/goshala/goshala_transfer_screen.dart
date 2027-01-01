import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_transfer_model.dart';

/// Goshala Transfer Screen matching reference UI:
/// - Centered "Transfer" header
/// - 3-segment pill tabs: Outgoing | Incoming | History
/// - Outgoing: Active/ongoing transfer activities at Goshala with Initiate Transfer,
///   Mark In Transit, and Complete Transfer (updates herd counts live!)
/// - Incoming: All incoming transfer records with Accept & Intake (adds animals to
///   AnimalsController & updates Total Animals / New Intake / My Animals / Reports live!)
/// - History: Complete record of all transferred animals (both Outgoing & Incoming)
class GoshalaTransferScreen extends StatefulWidget {
  const GoshalaTransferScreen({
    this.state,
    this.initialTabIndex = 0,
    super.key,
  });

  final AppState? state;
  final int initialTabIndex;

  @override
  State<GoshalaTransferScreen> createState() => _GoshalaTransferScreenState();
}

class _GoshalaTransferScreenState extends State<GoshalaTransferScreen> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final AnimalsController _animalsController = AnimalsController();
  final GoshalaTransferRepository _transferRepo =
      GoshalaTransferRepository.instance;

  late int _selectedTabIndex;
  String _historyFilter = 'All'; // 'All', 'Outgoing', 'Incoming'

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex.clamp(0, 2);
    _animalsController.addListener(_onUpdated);
    _transferRepo.addListener(_onUpdated);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onUpdated);
    _transferRepo.removeListener(_onUpdated);
    super.dispose();
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  void _showCompactSnackBar(
    String message, {
    Color? backgroundColor,
    SnackBarAction? action,
  }) {
    _messengerKey.currentState?.hideCurrentSnackBar();
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: backgroundColor ?? Brand.forest,
        duration: const Duration(seconds: 4),
        persist: false,
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: action != null
            ? const EdgeInsets.fromLTRB(14, 2, 6, 2)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        actionOverflowThreshold: 0.65,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: action,
      ),
    );
  }

  Future<void> _openInitiateTransferSheet(bool isDark) async {
    final availableHerd = _animalsController.animals
        .where((a) => !a.status.toLowerCase().startsWith('adopted'))
        .toList();

    if (availableHerd.isEmpty) {
      _showCompactSnackBar('No shelter animals available to transfer.');
      return;
    }

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _InitiateOutgoingTransferSheet(
        herdAnimals: availableHerd,
        isDark: isDark,
      ),
    );

    if (result != null && mounted) {
      final selected = result['animals'] as List<Animal>;
      final created = await _transferRepo.initiateOutgoingTransfer(
        destinationName: result['partnerName'] as String,
        destinationLocation: result['location'] as String,
        destinationPhone: result['phone'] as String,
        selectedAnimals: selected,
        vehicleNumber: result['vehicle'] as String,
        notes: result['notes'] as String,
        animalsController: _animalsController,
      );
      if (!mounted) return;
      _showCompactSnackBar(
        'Transfer ${created.id} initiated to ${created.partnerName} (${created.animalCount} animal${created.animalCount == 1 ? '' : 's'}).',
      );
    }
  }

  Future<void> _markInTransit(GoshalaTransferRecord record) async {
    await _transferRepo.markOutgoingInTransit(record);
    if (!mounted) return;
    _showCompactSnackBar('${record.id} marked In Transit.');
  }

  Future<void> _completeOutgoing(GoshalaTransferRecord record) async {
    final removed = await _transferRepo.completeOutgoingTransfer(
      record,
      _animalsController,
    );
    if (!mounted) return;
    final countText = removed > 0 ? removed : record.animalCount;
    _showCompactSnackBar(
      'Completed! $countText animal${countText == 1 ? '' : 's'} transferred & herd updated.',
      action: SnackBarAction(
        label: 'History',
        textColor: const Color(0xFF86EFAC),
        onPressed: () {
          if (mounted) setState(() => _selectedTabIndex = 2);
        },
      ),
    );
  }

  Future<void> _acceptIncoming(GoshalaTransferRecord record) async {
    final added = await _transferRepo.acceptIncomingTransfer(
      record,
      _animalsController,
    );
    if (!mounted) return;
    final countText = added > 0 ? added : record.animalCount;
    _showCompactSnackBar(
      'Accepted! +$countText animal${countText == 1 ? '' : 's'} added to My Animals & History.',
      action: SnackBarAction(
        label: 'History',
        textColor: const Color(0xFF86EFAC),
        onPressed: () {
          if (mounted) setState(() => _selectedTabIndex = 2);
        },
      ),
    );
  }

  Future<void> _rejectTransfer(GoshalaTransferRecord record) async {
    await _transferRepo.rejectTransfer(record);
    if (!mounted) return;
    _showCompactSnackBar(
      'Transfer ${record.id} marked Rejected.',
      backgroundColor: Colors.red.shade700,
    );
  }

  void _openRecordDetailSheet(GoshalaTransferRecord record, bool isDark) {
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5ECE7);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF102A1E)
                            : const Color(0xFFEAFBF0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        record.isOutgoing
                            ? Icons.outbox_rounded
                            : Icons.move_to_inbox_rounded,
                        color: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF0B6B2E),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.directionTitle,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: titleColor,
                            ),
                          ),
                          Text(
                            '${record.certificateId} • ${record.dateLabel}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _TransferStatusChip(status: record.status, isDark: isDark),
                  ],
                ),
                const SizedBox(height: 14),
                _DetailMetaRow(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  value: record.partnerLocation,
                  isDark: isDark,
                ),
                const SizedBox(height: 6),
                _DetailMetaRow(
                  icon: Icons.phone_outlined,
                  label: 'Contact',
                  value: record.partnerPhone,
                  isDark: isDark,
                ),
                const SizedBox(height: 6),
                _DetailMetaRow(
                  icon: Icons.local_shipping_outlined,
                  label: 'Transport Vehicle',
                  value: record.vehicleNumber,
                  isDark: isDark,
                ),
                const SizedBox(height: 6),
                _DetailMetaRow(
                  icon: Icons.verified_outlined,
                  label: 'Vet Fitness Cert',
                  value: record.vetCertificateVerified
                      ? 'Verified & Attached'
                      : 'Pending Inspection',
                  isDark: isDark,
                ),
                const SizedBox(height: 14),
                Text(
                  'Transferred Animal Records (${record.animalCount})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                ...record.animals.map(
                  (a) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : const Color(0xFFF8FAF8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.pets_rounded,
                          size: 18,
                          color: isDark
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFF0B6B2E),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.name,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                              ),
                              Text(
                                '${a.species} • ${a.breed} • ${a.age} • ${a.gender}',
                                style: TextStyle(fontSize: 11.5, color: muted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          a.status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : const Color(0xFF0B6B2E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (record.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    record.notes,
                    style: TextStyle(fontSize: 12.5, height: 1.4, color: muted),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: titleColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final outgoing = _transferRepo.outgoingRecords;
    final incoming = _transferRepo.incomingRecords;
    final allHistory = _transferRepo.historyRecords;
    final filteredHistory = _historyFilter == 'All'
        ? allHistory
        : _historyFilter == 'Outgoing'
            ? allHistory.where((r) => r.isOutgoing).toList()
            : allHistory.where((r) => r.isIncoming).toList();

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          title: Text(
            'Transfer',
            style: TextStyle(
              fontSize: 19.5,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // 3-Segment Pill Tab Bar matching reference image: Outgoing | Incoming | History
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Container(
                  key: const Key('goshala_transfer_tabs'),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkSurface : const Color(0xFFF1F5F2),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : const Color(0xFFE3EAE5),
                    ),
                  ),
                  child: Row(
                    children: [
                      _TransferTabPill(
                        label: 'Outgoing',
                        badgeCount: outgoing.length,
                        selected: _selectedTabIndex == 0,
                        isDark: isDark,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                      _TransferTabPill(
                        label: 'Incoming',
                        badgeCount: incoming.length,
                        selected: _selectedTabIndex == 1,
                        isDark: isDark,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                      ),
                      _TransferTabPill(
                        label: 'History',
                        selected: _selectedTabIndex == 2,
                        isDark: isDark,
                        onTap: () => setState(() => _selectedTabIndex = 2),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: _selectedTabIndex == 0
                    ? _buildOutgoingTab(
                        records: outgoing,
                        isDark: isDark,
                        cardBg: cardBg,
                        border: border,
                        titleColor: titleColor,
                        muted: muted,
                      )
                    : _selectedTabIndex == 1
                        ? _buildIncomingTab(
                            records: incoming,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                          )
                        : _buildHistoryTab(
                            allHistory: allHistory,
                            filteredHistory: filteredHistory,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                          ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _selectedTabIndex == 0
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      key: const Key('transfer_initiate_btn'),
                      onPressed: () => _openInitiateTransferSheet(isDark),
                      icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                      label: const Text(
                        'Initiate Transfer',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B6B2E),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: Brand.forest.withValues(alpha: 0.25),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildOutgoingTab({
    required List<GoshalaTransferRecord> records,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    if (records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.swap_horiz_rounded,
                size: 40,
                color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF0B6B2E),
              ),
              const SizedBox(height: 12),
              Text(
                'No Ongoing Outgoing Transfers',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap "Initiate Transfer" below to send shelter animals to another Goshala or Rescue Center.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
      itemCount: records.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final rec = records[idx];
        return _buildTransferCard(
          record: rec,
          isDark: isDark,
          cardBg: cardBg,
          border: border,
          titleColor: titleColor,
          muted: muted,
          actions: Row(
            children: [
              if (rec.status == 'Pending') ...[
                Expanded(
                  child: OutlinedButton(
                    key: Key('transfer_transit_btn_${rec.id}'),
                    onPressed: () => _markInTransit(rec),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0284C7),
                      side: const BorderSide(color: Color(0xFF7DD3FC)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text(
                      'In Transit',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  key: Key('transfer_complete_btn_${rec.id}'),
                  onPressed: () => _completeOutgoing(rec),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                  label: const Text(
                    'Complete Transfer',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIncomingTab({
    required List<GoshalaTransferRecord> records,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    if (records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.move_to_inbox_rounded,
                size: 40,
                color: muted,
              ),
              const SizedBox(height: 12),
              Text(
                'No Pending Incoming Transfers',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'All incoming inter-shelter animal transfers have been processed and recorded in History.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: records.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final rec = records[idx];
        return _buildTransferCard(
          record: rec,
          isDark: isDark,
          cardBg: cardBg,
          border: border,
          titleColor: titleColor,
          muted: muted,
          actions: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: Key('transfer_reject_btn_${rec.id}'),
                  onPressed: () => _rejectTransfer(rec),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Reject',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  key: Key('transfer_accept_btn_${rec.id}'),
                  onPressed: () => _acceptIncoming(rec),
                  icon: const Icon(Icons.add_task_rounded, size: 17),
                  label: const Text(
                    'Accept & Intake',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab({
    required List<GoshalaTransferRecord> allHistory,
    required List<GoshalaTransferRecord> filteredHistory,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    final receivedTotal = _transferRepo.totalHistoricalIncomingAnimals;
    final sentTotal = _transferRepo.totalHistoricalOutgoingAnimals;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        // Transfer History Summary Strip
        Row(
          children: [
            Expanded(
              child: _HistoryStatChip(
                value: '${allHistory.length}',
                label: 'Total Records',
                color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF0B6B2E),
                bg: isDark ? const Color(0xFF102A1E) : const Color(0xFFEAFBF0),
                border: isDark ? const Color(0xFF166534) : const Color(0xFFBBF7D0),
                muted: muted,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _HistoryStatChip(
                value: '+$receivedTotal',
                label: 'Received',
                color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
                bg: isDark ? const Color(0xFF11223A) : const Color(0xFFEEF6FF),
                border: isDark ? const Color(0xFF1D4ED8) : const Color(0xFFBFDBFE),
                muted: muted,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _HistoryStatChip(
                value: '-$sentTotal',
                label: 'Sent Out',
                color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                bg: isDark ? const Color(0xFF2D210E) : const Color(0xFFFFF8E6),
                border: isDark ? const Color(0xFFB45309) : const Color(0xFFFDE68A),
                muted: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Direction Filter Pills
        Row(
          children: ['All', 'Outgoing', 'Incoming'].map((f) {
            final selected = _historyFilter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(f),
                selected: selected,
                selectedColor: const Color(0xFF0B6B2E),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : titleColor,
                ),
                backgroundColor: isDark ? Brand.darkSurface : Colors.white,
                side: BorderSide(
                  color: selected ? const Color(0xFF0B6B2E) : border,
                ),
                onSelected: (_) => setState(() => _historyFilter = f),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),

        if (filteredHistory.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: Text(
                'No transfer history records yet.',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
            ),
          )
        else
          ...filteredHistory.map(
            (rec) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildTransferCard(
                record: rec,
                isDark: isDark,
                cardBg: cardBg,
                border: border,
                titleColor: titleColor,
                muted: muted,
                showDate: true,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTransferCard({
    required GoshalaTransferRecord record,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    Widget? actions,
    bool showDate = false,
  }) {
    return Material(
      key: Key('transfer_card_${record.id}'),
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openRecordDetailSheet(record, isDark),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Green rounded emblem icon matching reference image
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF102A1E)
                          : const Color(0xFFEAFBF0),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: const Color(0xFF0B6B2E).withValues(alpha: 0.35),
                        width: 1.4,
                      ),
                    ),
                    child: Icon(
                      record.isOutgoing
                          ? Icons.outbox_rounded
                          : Icons.move_to_inbox_rounded,
                      size: 22,
                      color: isDark
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFF0B6B2E),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                record.directionTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                  color: titleColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _TransferStatusChip(
                              status: record.status,
                              isDark: isDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          record.animalCountSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Status: ${record.status} • ${record.animalNamesSummary}${showDate ? ' • ${record.dateLabel}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (actions != null) ...[
                const SizedBox(height: 12),
                actions,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TransferTabPill extends StatelessWidget {
  const _TransferTabPill({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0B6B2E) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? Colors.white
                        : (isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF374151)),
                  ),
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : const Color(0xFF0B6B2E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TransferStatusChip extends StatelessWidget {
  const _TransferStatusChip({required this.status, required this.isDark});

  final String status;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    final Color fg;
    final Color bg;
    if (s == 'completed' || s == 'accepted') {
      fg = isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
      bg = isDark ? const Color(0xFF102A1E) : const Color(0xFFEAFBF0);
    } else if (s == 'in transit') {
      fg = isDark ? const Color(0xFF60A5FA) : const Color(0xFF0284C7);
      bg = isDark ? const Color(0xFF11223A) : const Color(0xFFE0F2FE);
    } else if (s == 'rejected') {
      fg = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
      bg = isDark ? const Color(0xFF331619) : const Color(0xFFFEF2F2);
    } else {
      fg = isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
      bg = isDark ? const Color(0xFF2D210E) : const Color(0xFFFFF8E6);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class _HistoryStatChip extends StatelessWidget {
  const _HistoryStatChip({
    required this.value,
    required this.label,
    required this.color,
    required this.bg,
    required this.border,
    required this.muted,
  });

  final String value;
  final String label;
  final Color color;
  final Color bg;
  final Color border;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailMetaRow extends StatelessWidget {
  const _DetailMetaRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF0B6B2E),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDark ? Brand.darkMuted : const Color(0xFF4B5563),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF111827),
            ),
          ),
        ),
      ],
    );
  }
}

/// Modal Sheet for initiating a new Outgoing inter-shelter animal transfer.
class _InitiateOutgoingTransferSheet extends StatefulWidget {
  const _InitiateOutgoingTransferSheet({
    required this.herdAnimals,
    required this.isDark,
  });

  final List<Animal> herdAnimals;
  final bool isDark;

  @override
  State<_InitiateOutgoingTransferSheet> createState() =>
      _InitiateOutgoingTransferSheetState();
}

class _InitiateOutgoingTransferSheetState
    extends State<_InitiateOutgoingTransferSheet> {
  final TextEditingController _partnerCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _vehicleCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  final Set<String> _selectedIds = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.herdAnimals.isNotEmpty) {
      _selectedIds.add(widget.herdAnimals.first.id);
    }
  }

  @override
  void dispose() {
    _partnerCtrl.dispose();
    _locationCtrl.dispose();
    _phoneCtrl.dispose();
    _vehicleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_partnerCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter destination Goshala or Rescue Center.');
      return;
    }
    if (_selectedIds.isEmpty) {
      setState(() => _error = 'Please select at least one animal to transfer.');
      return;
    }

    final selectedAnimals = widget.herdAnimals
        .where((a) => _selectedIds.contains(a.id))
        .toList();

    Navigator.pop(context, {
      'partnerName': _partnerCtrl.text.trim(),
      'location': _locationCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'vehicle': _vehicleCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'animals': selectedAnimals,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5ECE7);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Initiate Outgoing Transfer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select animals from your Goshala herd to transfer to another verified shelter.',
                  style: TextStyle(fontSize: 12.5, color: muted),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('transfer_destination_field'),
                  controller: _partnerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Destination Goshala / Rescue Center *',
                    hintText: 'e.g., Sanatan Goshala',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _locationCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Location / City',
                          hintText: 'Talegaon, Pune',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _vehicleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Vehicle No.',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Receiver Contact Phone',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Select Animals (${_selectedIds.length} selected)',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.herdAnimals.map((a) {
                    final selected = _selectedIds.contains(a.id);
                    return FilterChip(
                      label: Text('${a.name} (${a.species})'),
                      selected: selected,
                      selectedColor: const Color(0xFF0B6B2E),
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : titleColor,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedIds.add(a.id);
                          } else {
                            _selectedIds.remove(a.id);
                          }
                          _error = null;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Transfer Reason & Vet Fitness Notes',
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.red.shade600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const Key('transfer_create_confirm_btn'),
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0B6B2E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Create Outgoing Transfer',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
