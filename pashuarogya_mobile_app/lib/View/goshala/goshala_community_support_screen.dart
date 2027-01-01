import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_goshala_repository.dart';

/// Main Goshala Community Support hub matching the 4-card layout:
/// Donations, Volunteers, Medical Camps, and Awareness Programs.
class GoshalaCommunitySupportScreen extends StatelessWidget {
  const GoshalaCommunitySupportScreen({required this.state, super.key});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE7EDE8);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : const Color(0xFF475569);
    final iconTileBg = isDark
        ? const Color(0xFF102A1E)
        : const Color(0xFFEAFBF0);
    final iconColor = isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Community Support',
          style: TextStyle(
            fontSize: 19.5,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          _CommunitySectionCard(
            key: const Key('community_card_donations'),
            icon: Icons.volunteer_activism_outlined,
            title: 'Donations',
            subtitle: 'Receive food, medicine, fund support',
            cardBg: cardBg,
            border: border,
            iconTileBg: iconTileBg,
            iconColor: iconColor,
            titleColor: titleColor,
            muted: muted,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GoshalaDonationsScreen(state: state),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _CommunitySectionCard(
            key: const Key('community_card_volunteers'),
            icon: Icons.groups_outlined,
            title: 'Volunteers',
            subtitle: 'Manage and assign volunteers',
            cardBg: cardBg,
            border: border,
            iconTileBg: iconTileBg,
            iconColor: iconColor,
            titleColor: titleColor,
            muted: muted,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GoshalaVolunteersScreen(state: state),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _CommunitySectionCard(
            key: const Key('community_card_medical_camps'),
            icon: Icons.medical_services_outlined,
            title: 'Medical Camps',
            subtitle: 'Organize/participate in local camps',
            cardBg: cardBg,
            border: border,
            iconTileBg: iconTileBg,
            iconColor: iconColor,
            titleColor: titleColor,
            muted: muted,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GoshalaMedicalCampsScreen(state: state),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _CommunitySectionCard(
            key: const Key('community_card_awareness'),
            icon: Icons.eco_outlined,
            title: 'Awareness Programs',
            subtitle: 'Animal care and welfare education',
            cardBg: cardBg,
            border: border,
            iconTileBg: iconTileBg,
            iconColor: iconColor,
            titleColor: titleColor,
            muted: muted,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GoshalaAwarenessProgramsScreen(state: state),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CommunitySectionCard extends StatelessWidget {
  const _CommunitySectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.cardBg,
    required this.border,
    required this.iconTileBg,
    required this.iconColor,
    required this.titleColor,
    required this.muted,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color cardBg;
  final Color border;
  final Color iconTileBg;
  final Color iconColor;
  final Color titleColor;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      elevation: 0.5,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: iconTileBg,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, size: 28, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: muted.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 1. DONATIONS SUB-SCREEN — Server-backed Appeals & Pledges
// =============================================================================

class GoshalaDonationsScreen extends StatefulWidget {
  const GoshalaDonationsScreen({required this.state, super.key});
  final AppState state;

  @override
  State<GoshalaDonationsScreen> createState() => _GoshalaDonationsScreenState();
}

class _GoshalaDonationsScreenState extends State<GoshalaDonationsScreen> {
  final BackendGoshalaRepository _repository = BackendGoshalaRepository();
  String _selectedCategory = 'All';
  int _activeTab = 0; // 0 = Pledges, 1 = Appeals
  bool _loading = true;
  String? _error;
  String? _busyId;
  List<Map<String, Object?>> _appeals = const [];
  List<Map<String, Object?>> _pledges = const [];

  static const List<String> _categories = ['All', 'Food', 'Medicine', 'Funds'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String? get _apiCategory =>
      _selectedCategory == 'All' ? null : _selectedCategory.toUpperCase();

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repository.getDonationAppeals(category: _apiCategory),
        _repository.getDonationPledges(category: _apiCategory),
      ]);
      if (!mounted) return;
      setState(() {
        _appeals = results[0];
        _pledges = results[1];
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on Object {
      if (!mounted) return;
      setState(() => _error = 'Could not load donation records from the server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _receivedFundsTotal => _pledges
      .where((p) =>
          p['category']?.toString().toUpperCase() == 'FUNDS' &&
          p['status']?.toString().toUpperCase() == 'RECEIVED')
      .fold<double>(0, (sum, p) {
        final raw = p['pledged_amount'] ?? p['pledgedAmount'];
        if (raw is num) return sum + raw.toDouble();
        return sum + (double.tryParse(raw?.toString() ?? '') ?? 0);
      });

  int get _openAppealsCount => _appeals
      .where((a) => a['status']?.toString().toUpperCase() == 'OPEN')
      .length;

  Future<void> _openCreateAppealSheet(bool isDark) async {
    final result = await showModalBottomSheet<Map<String, Object?>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CreateAppealSheet(
        isDark: isDark,
        shelterName: widget.state.resolvedUserName,
      ),
    );
    if (result == null || !mounted) return;
    try {
      await _repository.createDonationAppeal(
        category: result['category']!.toString(),
        title: result['title']!.toString(),
        targetSummary: result['targetSummary']!.toString(),
        targetAmount: result['targetAmount'] as double?,
        notes: result['notes']?.toString(),
      );
      if (!mounted) return;
      _showToast('Support appeal saved to server.');
      setState(() => _activeTab = 1);
      await _loadData();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      _showToast(error.message, isError: true);
    }
  }

  Future<void> _openCreatePledgeSheet(bool isDark) async {
    final openAppeals = _appeals
        .where((a) => a['status']?.toString().toUpperCase() == 'OPEN')
        .toList(growable: false);
    final result = await showModalBottomSheet<Map<String, Object?>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CreatePledgeSheet(
        isDark: isDark,
        openAppeals: openAppeals,
      ),
    );
    if (result == null || !mounted) return;
    try {
      await _repository.createDonationPledge(
        appealId: result['appealId']?.toString(),
        donorName: result['donorName']!.toString(),
        category: result['category']!.toString(),
        title: result['title']!.toString(),
        pledgeSummary: result['pledgeSummary']!.toString(),
        pledgedAmount: result['pledgedAmount'] as double?,
        notes: result['notes']?.toString(),
      );
      if (!mounted) return;
      _showToast('Pledge recorded (no payment processed).');
      setState(() => _activeTab = 0);
      await _loadData();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      _showToast(error.message, isError: true);
    }
  }

  Future<void> _updateAppealStatus(String appealId, String status) async {
    setState(() => _busyId = appealId);
    try {
      await _repository.updateDonationAppealStatus(
        appealId: appealId,
        status: status,
      );
      await _loadData();
    } on BackendApiException catch (error) {
      if (mounted) _showToast(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _updatePledgeStatus(String pledgeId, String status) async {
    setState(() => _busyId = pledgeId);
    try {
      await _repository.updateDonationPledgeStatus(
        pledgeId: pledgeId,
        status: status,
      );
      await _loadData();
    } on BackendApiException catch (error) {
      if (mounted) _showToast(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _issueReceipt(String pledgeId) async {
    setState(() => _busyId = pledgeId);
    try {
      await _repository.issueDonationReceipt(pledgeId);
      if (mounted) _showToast('Acknowledgement receipt recorded.');
      await _loadData();
    } on BackendApiException catch (error) {
      if (mounted) _showToast(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? Colors.red.shade700 : Brand.forest,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Donations',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Record Pledge',
            onPressed: () => _openCreatePledgeSheet(isDark),
            icon: Icon(Icons.handshake_outlined, color: titleColor),
          ),
          TextButton.icon(
            onPressed: () => _openCreateAppealSheet(isDark),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text(
              'New Appeal',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
            style: TextButton.styleFrom(
              foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF0F291E), Color(0xFF143528)]
                      : const [Brand.forest, Brand.green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '₹${_receivedFundsTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Received funds recorded on server • $_openAppealsCount open appeal${_openAppealsCount == 1 ? '' : 's'}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Pledge Ledger',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No online payment capture is enabled. Pledges and acknowledgement receipts are tracked via Spring Boot.',
              style: TextStyle(fontSize: 11.5, color: muted),
            ),
            const SizedBox(height: 12),

            // Segmented Tabs: Pledges vs Appeals
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    selected: _activeTab == 0,
                    label: Text('Pledges (${_pledges.length})'),
                    onSelected: (_) => setState(() => _activeTab = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    selected: _activeTab == 1,
                    label: Text('Appeals (${_appeals.length})'),
                    onSelected: (_) => setState(() => _activeTab = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final c = _categories[idx];
                  final selected = _selectedCategory == c;
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedCategory = c);
                      _loadData();
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                            : cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? Brand.forest : border,
                        ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected ? Colors.white : titleColor,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _loadData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (_activeTab == 0) ...[
              if (_pledges.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No donation pledges recorded yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontWeight: FontWeight.w700),
                  ),
                )
              else
                ..._pledges.map((p) {
                  final id = p['id']?.toString() ?? '';
                  final category = p['category']?.toString() ?? 'FOOD';
                  final status = (p['status']?.toString() ?? 'PLEDGED').toUpperCase();
                  final receiptIssued = p['receipt_issued'] == true || p['receiptIssued'] == true;
                  final createdAt = (p['created_at'] ?? p['createdAt'])?.toString() ?? '';
                  final dateLabel = createdAt.length >= 10 ? createdAt.substring(0, 10) : '';
                  final badgeColor = switch (category) {
                    'FOOD' => Brand.green,
                    'MEDICINE' => const Color(0xFF0284C7),
                    _ => const Color(0xFFD97706),
                  };
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$status${dateLabel.isNotEmpty ? ' • $dateLabel' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11.5, color: muted),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                (p['pledge_summary'] ?? p['pledgeSummary'])?.toString() ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p['title']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          (p['donor_name'] ?? p['donorName'])?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                        if ((p['notes']?.toString() ?? '').isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            p['notes'].toString(),
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              receiptIssued
                                  ? Icons.verified_rounded
                                  : Icons.receipt_long_outlined,
                              size: 15,
                              color: receiptIssued ? Brand.green : muted,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                receiptIssued
                                    ? 'Acknowledgement receipt recorded'
                                    : status == 'RECEIVED'
                                        ? 'Received — receipt pending'
                                        : 'Status: $status',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: receiptIssued ? Brand.green : muted,
                                ),
                              ),
                            ),
                            if (status == 'PLEDGED') ...[
                              TextButton(
                                onPressed: _busyId == id
                                    ? null
                                    : () => _updatePledgeStatus(id, 'CANCELLED'),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _busyId == id
                                    ? null
                                    : () => _updatePledgeStatus(id, 'RECEIVED'),
                                child: Text(
                                  'Mark Received',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                  ),
                                ),
                              ),
                            ] else if (status == 'RECEIVED' && !receiptIssued)
                              TextButton(
                                onPressed: _busyId == id
                                    ? null
                                    : () => _issueReceipt(id),
                                child: Text(
                                  'Send Receipt',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ] else ...[
              if (_appeals.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No support appeals published yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontWeight: FontWeight.w700),
                  ),
                )
              else
                ..._appeals.map((a) {
                  final id = a['id']?.toString() ?? '';
                  final category = a['category']?.toString() ?? 'FOOD';
                  final status = (a['status']?.toString() ?? 'OPEN').toUpperCase();
                  final createdAt = (a['created_at'] ?? a['createdAt'])?.toString() ?? '';
                  final dateLabel = createdAt.length >= 10 ? createdAt.substring(0, 10) : '';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '$category • $status',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: status == 'OPEN' ? Brand.green : muted,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              dateLabel,
                              style: TextStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          a['title']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Goal: ${(a['target_summary'] ?? a['targetSummary'])?.toString() ?? ''}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                          ),
                        ),
                        if ((a['notes']?.toString() ?? '').isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            a['notes'].toString(),
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                        if (status == 'OPEN') ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: _busyId == id
                                    ? null
                                    : () => _updateAppealStatus(id, 'CLOSED'),
                                child: Text(
                                  'Close',
                                  style: TextStyle(color: Colors.red.shade700),
                                ),
                              ),
                              TextButton(
                                onPressed: _busyId == id
                                    ? null
                                    : () => _updateAppealStatus(id, 'FULFILLED'),
                                child: const Text('Mark Fulfilled'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 2. VOLUNTEERS SUB-SCREEN — Server-backed Volunteer Management
// =============================================================================

class _VolunteerEntry {
  _VolunteerEntry({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.assignedTask,
    required this.onDuty,
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  String assignedTask;
  bool onDuty;

  factory _VolunteerEntry.fromBackend(Map<String, Object?> row) => _VolunteerEntry(
        id: row['id']?.toString() ?? '',
        name: row['name']?.toString() ?? '',
        role: (row['role_title'] ?? row['roleTitle'])?.toString() ?? '',
        phone: row['phone']?.toString() ?? '',
        assignedTask:
            (row['assigned_task'] ?? row['assignedTask'])?.toString() ??
                'Orientation & Shed Support',
        onDuty: row['on_duty'] == true || row['onDuty'] == true,
      );
}

class GoshalaVolunteersScreen extends StatefulWidget {
  const GoshalaVolunteersScreen({required this.state, super.key});
  final AppState state;

  @override
  State<GoshalaVolunteersScreen> createState() =>
      _GoshalaVolunteersScreenState();
}

class _GoshalaVolunteersScreenState extends State<GoshalaVolunteersScreen> {
  final BackendGoshalaRepository _repository = BackendGoshalaRepository();
  List<_VolunteerEntry> _volunteers = const [];
  bool _loading = true;
  String? _error;

  static const List<String> _availableTasks = [
    'Morning Green Fodder — Sheds A & B',
    'Chakan Highway Injured Cow Rescue',
    'Quarantine Ward Dressing & Vitals',
    'Shed Sanitization & Water Refill',
    'Local Medical Camp Setup',
    'Adopter Home Audit & Follow-up',
  ];

  @override
  void initState() {
    super.initState();
    _loadVolunteers();
  }

  Future<void> _loadVolunteers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _repository.getVolunteers();
      if (!mounted) return;
      setState(() => _volunteers = rows.map(_VolunteerEntry.fromBackend).toList());
    } on BackendApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Object {
      if (mounted) setState(() => _error = 'Could not load volunteers from the server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAssignTaskSheet(_VolunteerEntry v, bool isDark) async {
    String selectedTask = _availableTasks.contains(v.assignedTask)
        ? v.assignedTask
        : _availableTasks.first;

    final chosen = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final titleColor = isDark ? Colors.white : Brand.forest;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assign Task to ${v.name}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedTask,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Shelter Duty',
                    ),
                    items: _availableTasks
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setModalState(() => selectedTask = val ?? selectedTask),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, selectedTask),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Confirm Assignment',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (chosen == null || !mounted) return;
    try {
      await _repository.updateVolunteer(
        volunteerId: v.id,
        assignedTask: chosen,
        onDuty: true,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Assigned "$chosen" to ${v.name}'),
          backgroundColor: Brand.forest,
        ),
      );
      await _loadVolunteers();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  Future<void> _openAddVolunteerSheet(bool isDark) async {
    final result = await showModalBottomSheet<_VolunteerEntry>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddVolunteerSheet(isDark: isDark),
    );
    if (result == null || !mounted) return;
    try {
      await _repository.createVolunteer(
        name: result.name,
        roleTitle: result.role,
        phone: result.phone,
        assignedTask: result.assignedTask,
        onDuty: result.onDuty,
      );
      await _loadVolunteers();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  Future<void> _removeVolunteer(_VolunteerEntry v) async {
    try {
      await _repository.deleteVolunteer(v.id);
      await _loadVolunteers();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final onDutyCount = _volunteers.where((v) => v.onDuty).length;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Volunteers',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openAddVolunteerSheet(isDark),
            icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
            label: const Text(
              'Add',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            style: TextButton.styleFrom(
              foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadVolunteers,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                              onPressed: _loadVolunteers,
                              child: const Text('Retry')),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF102A1E)
                              : const Color(0xFFEAFBF0),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF166534)
                                : const Color(0xFFBBF7D0),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.groups_rounded,
                                color: Brand.green, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${_volunteers.length} Active Volunteers • $onDutyCount On Duty',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.forest,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_volunteers.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Text(
                            'No volunteers registered yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: muted, fontWeight: FontWeight.w700),
                          ),
                        )
                      else
                        ..._volunteers.map((v) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor:
                                          Brand.green.withValues(alpha: 0.14),
                                      child: Text(
                                        v.name.isEmpty
                                            ? '?'
                                            : v.name
                                                .substring(0, 1)
                                                .toUpperCase(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: Brand.green,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            v.name,
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: titleColor,
                                            ),
                                          ),
                                          Text(
                                            '${v.role} • ${v.phone}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize: 11.5, color: muted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove volunteer',
                                      onPressed: () => _removeVolunteer(v),
                                      icon: Icon(Icons.delete_outline_rounded,
                                          size: 19, color: Colors.red.shade600),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(Icons.task_alt_rounded,
                                        size: 15, color: muted),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        v.assignedTask,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? const Color(0xFFCBD5E1)
                                              : Brand.ink,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          _openAssignTaskSheet(v, isDark),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Assign Task',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? const Color(0xFF86EFAC)
                                              : Brand.green,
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
      ),
    );
  }
}

// =============================================================================
// 3. MEDICAL CAMPS SUB-SCREEN — Server-backed Medical Camps
// =============================================================================

class _MedicalCampItem {
  _MedicalCampItem({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.venue,
    required this.partnerTeam,
    required this.services,
    required this.joined,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String venue;
  final String partnerTeam;
  final String services;
  bool joined;

  factory _MedicalCampItem.fromBackend(Map<String, Object?> row) =>
      _MedicalCampItem(
        id: row['id']?.toString() ?? '',
        title: row['title']?.toString() ?? '',
        dateLabel:
            (row['schedule_label'] ?? row['scheduleLabel'])?.toString() ?? '',
        venue: row['venue']?.toString() ?? '',
        partnerTeam:
            (row['partner_team'] ?? row['partnerTeam'])?.toString() ?? '',
        services: row['services']?.toString() ?? '',
        joined: row['is_joined'] == true || row['joined'] == true,
      );
}

class GoshalaMedicalCampsScreen extends StatefulWidget {
  const GoshalaMedicalCampsScreen({required this.state, super.key});
  final AppState state;

  @override
  State<GoshalaMedicalCampsScreen> createState() =>
      _GoshalaMedicalCampsScreenState();
}

class _GoshalaMedicalCampsScreenState extends State<GoshalaMedicalCampsScreen> {
  final BackendGoshalaRepository _repository = BackendGoshalaRepository();
  List<_MedicalCampItem> _camps = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCamps();
  }

  Future<void> _loadCamps() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _repository.getMedicalCamps();
      if (!mounted) return;
      setState(() => _camps = rows.map(_MedicalCampItem.fromBackend).toList());
    } on BackendApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Object {
      if (mounted) setState(() => _error = 'Could not load medical camps from the server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openOrganizeCampSheet(bool isDark) async {
    final result = await showModalBottomSheet<_MedicalCampItem>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _OrganizeCampSheet(
        isDark: isDark,
        shelterName: widget.state.resolvedUserName,
      ),
    );
    if (result == null || !mounted) return;
    try {
      await _repository.createMedicalCamp(
        title: result.title,
        scheduleLabel: result.dateLabel,
        venue: result.venue,
        partnerTeam: result.partnerTeam,
        services: result.services,
        joined: true,
      );
      await _loadCamps();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  Future<void> _toggleParticipation(_MedicalCampItem camp, bool joined) async {
    try {
      await _repository.updateCampParticipation(campId: camp.id, joined: joined);
      await _loadCamps();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Medical Camps',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openOrganizeCampSheet(isDark),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text(
              'Organize',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
            style: TextButton.styleFrom(
              foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadCamps,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                              onPressed: _loadCamps,
                              child: const Text('Retry')),
                        ],
                      ),
                    ),
                  )
                : _camps.isEmpty
                    ? Center(
                        child: Text(
                          'No medical camps scheduled yet.',
                          style: TextStyle(
                              color: muted, fontWeight: FontWeight.w700),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        itemCount: _camps.length,
                        itemBuilder: (_, idx) {
                          final camp = _camps[idx];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Brand.green.withValues(alpha: 0.13),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        camp.joined
                                            ? 'Participating'
                                            : 'Open to Join',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? const Color(0xFF86EFAC)
                                              : Brand.green,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(Icons.event_rounded,
                                        size: 14, color: muted),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        camp.dateLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 11.5, color: muted),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  camp.title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${camp.venue} • ${camp.partnerTeam}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: muted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  camp.services,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.35,
                                    color: isDark
                                        ? const Color(0xFFCBD5E1)
                                        : Brand.ink,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: camp.joined
                                      ? OutlinedButton.icon(
                                          onPressed: () =>
                                              _toggleParticipation(camp, false),
                                          icon: const Icon(
                                              Icons.check_circle_rounded,
                                              size: 17),
                                          label: const Text(
                                            'Registered — Tap to Withdraw',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w800),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: isDark
                                                ? const Color(0xFF86EFAC)
                                                : Brand.forest,
                                            side: BorderSide(color: border),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        )
                                      : ElevatedButton(
                                          onPressed: () =>
                                              _toggleParticipation(camp, true),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Brand.green,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: const Text(
                                            'Participate in Camp',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w800),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}

// =============================================================================
// 4. AWARENESS PROGRAMS SUB-SCREEN — Server-backed Welfare Education
// =============================================================================

class _AwarenessProgramItem {
  const _AwarenessProgramItem({
    required this.id,
    required this.title,
    required this.audience,
    required this.place,
    required this.dateTimeLabel,
    required this.agenda,
    required this.keyPoints,
    this.isCustom = true,
  });

  final String id;
  final String title;
  final String audience;
  final String place;
  final String dateTimeLabel;
  final String agenda;
  final List<String> keyPoints;
  final bool isCustom;

  String get schedule => '$dateTimeLabel • $place';

  factory _AwarenessProgramItem.fromBackend(Map<String, Object?> row) =>
      _AwarenessProgramItem(
        id: row['id']?.toString() ?? '',
        title: row['title']?.toString() ?? '',
        audience: row['audience']?.toString() ?? '',
        place: row['place']?.toString() ?? '',
        dateTimeLabel:
            (row['schedule_label'] ?? row['scheduleLabel'])?.toString() ?? '',
        agenda: row['agenda']?.toString() ?? '',
        keyPoints: (row['keyPoints'] as List?)
                ?.map((e) => e.toString())
                .toList(growable: false) ??
            const <String>[],
      );
}

class GoshalaAwarenessProgramsScreen extends StatefulWidget {
  const GoshalaAwarenessProgramsScreen({required this.state, super.key});
  final AppState state;

  @override
  State<GoshalaAwarenessProgramsScreen> createState() =>
      _GoshalaAwarenessProgramsScreenState();
}

class _GoshalaAwarenessProgramsScreenState
    extends State<GoshalaAwarenessProgramsScreen> {
  final BackendGoshalaRepository _repository = BackendGoshalaRepository();
  List<_AwarenessProgramItem> _programs = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  Future<void> _loadPrograms() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _repository.getAwarenessPrograms();
      if (!mounted) return;
      setState(() =>
          _programs = rows.map(_AwarenessProgramItem.fromBackend).toList());
    } on BackendApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Object {
      if (mounted) {
        setState(() => _error = 'Could not load awareness programs from the server.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAddProgramSheet(bool isDark) async {
    final created = await showModalBottomSheet<_AwarenessProgramItem>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddAwarenessProgramSheet(
        isDark: isDark,
        shelterName: widget.state.resolvedUserName,
      ),
    );
    if (created == null || !mounted) return;
    try {
      await _repository.createAwarenessProgram(
        title: created.title,
        audience: created.audience,
        place: created.place,
        scheduleLabel: created.dateTimeLabel,
        agenda: created.agenda,
        keyPoints: created.keyPoints,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Awareness program saved for ${created.place}.'),
          backgroundColor: Brand.forest,
        ),
      );
      await _loadPrograms();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  void _openGuideSheet(
    BuildContext context,
    _AwarenessProgramItem item,
    bool isDark,
  ) {
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.close_rounded, color: titleColor),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Brand.green.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.audience,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 15, color: muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.dateTimeLabel,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 15, color: muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.place,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Program Agenda',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.agenda,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Key Welfare Takeaways',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              ...item.keyPoints.map(
                (pt) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 15,
                          color: Brand.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pt,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Awareness guide shared with ${widget.state.resolvedUserName} community group.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: Brand.forest,
                        duration: const Duration(seconds: 4),
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text(
                    'Share Awareness Guide',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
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
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Awareness',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        actions: [
          TextButton.icon(
            key: const Key('add_awareness_program_btn'),
            onPressed: () => _openAddProgramSheet(isDark),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text(
              'Add Program',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
            style: TextButton.styleFrom(
              foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPrograms,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                              onPressed: _loadPrograms,
                              child: const Text('Retry')),
                        ],
                      ),
                    ),
                  )
                : _programs.isEmpty
                    ? Center(
                        child: Text(
                          'No awareness programs published yet.',
                          style: TextStyle(
                              color: muted, fontWeight: FontWeight.w700),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        itemCount: _programs.length,
        itemBuilder: (context, idx) {
          final p = _programs[idx];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openGuideSheet(context, p, isDark),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Brand.green.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                p.audience,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.green,
                                ),
                              ),
                            ),
                          ),
                          if (p.isCustom) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7)
                                    .withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Scheduled',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0284C7),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        p.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 14, color: muted),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              p.dateTimeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: muted,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              p.place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.agenda,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'View Welfare Guide',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.green,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      ),
    );
  }
}

// =============================================================================
// SELF-CONTAINED MODAL SHEETS (safe TextEditingController disposal lifecycle)
// =============================================================================

class _CreateAppealSheet extends StatefulWidget {
  const _CreateAppealSheet({
    required this.isDark,
    required this.shelterName,
  });

  final bool isDark;
  final String shelterName;

  @override
  State<_CreateAppealSheet> createState() => _CreateAppealSheetState();
}

class _CreateAppealSheetState extends State<_CreateAppealSheet> {
  final _titleCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _category = 'Food';
  String? _validationError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final qty = _qtyCtrl.text.trim();
    if (title.isEmpty || qty.isEmpty) {
      setState(() {
        _validationError =
            'Please enter both an appeal title and target quantity/amount.';
      });
      return;
    }
    final numericAmount = _category == 'Funds'
        ? double.tryParse(qty.replaceAll(RegExp(r'[^0-9.]'), ''))
        : null;
    FocusScope.of(context).unfocus();
    Navigator.pop(context, <String, Object?>{
      'category': _category.toUpperCase(),
      'title': title,
      'targetSummary': qty,
      if (numericAmount != null && numericAmount > 0)
        'targetAmount': numericAmount,
      'notes': _notesCtrl.text.trim().isNotEmpty
          ? _notesCtrl.text.trim()
          : 'Published by ${widget.shelterName} for community support.',
    });
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.volunteer_activism_rounded, color: Brand.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Request Community Support',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close_rounded, color: titleColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Support Type'),
                items: const ['Food', 'Medicine', 'Funds']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'Food'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Appeal Title *',
                  hintText: 'e.g. Winter Fodder & Mineral Blocks Needed',
                ),
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _qtyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Target Quantity / Amount *',
                  hintText: 'e.g. 500 kg Green Fodder or ₹15,000',
                ),
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Purpose & Drop-off Details',
                  hintText: 'How donors can deliver or contribute',
                ),
              ),
              if (_validationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _validationError!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Publish Support Appeal',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreatePledgeSheet extends StatefulWidget {
  const _CreatePledgeSheet({
    required this.isDark,
    required this.openAppeals,
  });

  final bool isDark;
  final List<Map<String, Object?>> openAppeals;

  @override
  State<_CreatePledgeSheet> createState() => _CreatePledgeSheetState();
}

class _CreatePledgeSheetState extends State<_CreatePledgeSheet> {
  final _donorCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _category = 'Food';
  String? _selectedAppealId;
  String? _error;

  @override
  void dispose() {
    _donorCtrl.dispose();
    _titleCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final donor = _donorCtrl.text.trim();
    final title = _titleCtrl.text.trim();
    final qty = _qtyCtrl.text.trim();
    if (donor.isEmpty || title.isEmpty || qty.isEmpty) {
      setState(() => _error = 'Enter donor name, title, and pledge quantity/amount.');
      return;
    }
    final numericAmount = _category == 'Funds'
        ? double.tryParse(qty.replaceAll(RegExp(r'[^0-9.]'), ''))
        : null;
    FocusScope.of(context).unfocus();
    Navigator.pop(context, <String, Object?>{
      if (_selectedAppealId != null) 'appealId': _selectedAppealId,
      'donorName': donor,
      'category': _category.toUpperCase(),
      'title': title,
      'pledgeSummary': qty,
      if (numericAmount != null && numericAmount > 0)
        'pledgedAmount': numericAmount,
      'notes': _notesCtrl.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Record Donation Pledge',
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),
              if (widget.openAppeals.isNotEmpty) ...[
                DropdownButtonFormField<String?>(
                  initialValue: _selectedAppealId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Link to Open Appeal (Optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Direct / Unlinked Pledge'),
                    ),
                    ...widget.openAppeals.map(
                      (a) => DropdownMenuItem<String?>(
                        value: a['id']?.toString(),
                        child: Text(
                          a['title']?.toString() ?? 'Appeal',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedAppealId = v),
                ),
                const SizedBox(height: 10),
              ],
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Support Type'),
                items: const ['Food', 'Medicine', 'Funds']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'Food'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _donorCtrl,
                decoration: const InputDecoration(labelText: 'Donor Name *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _qtyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Pledge Quantity / Amount *',
                  hintText: 'e.g. 200 kg or ₹5000',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Notes (Optional)'),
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
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Save Pledge',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddVolunteerSheet extends StatefulWidget {
  const _AddVolunteerSheet({required this.isDark});
  final bool isDark;

  @override
  State<_AddVolunteerSheet> createState() => _AddVolunteerSheetState();
}

class _AddVolunteerSheetState extends State<_AddVolunteerSheet> {
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController(text: 'Feeding & Shelter Care');
  final _phoneCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Goshala Volunteer',
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'e.g. Amit Shinde',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _roleCtrl,
                decoration: const InputDecoration(labelText: 'Volunteer Role'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  hintText: '+91 98XXX XXXXX',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = _nameCtrl.text.trim();
                    final phone = _phoneCtrl.text.trim();
                    final digits = phone.replaceAll(RegExp(r'\D'), '');
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter the volunteer name.'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                      return;
                    }
                    if (digits.length < 7) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter a valid mobile number (at least 7 digits).',
                          ),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                      return;
                    }
                    FocusScope.of(context).unfocus();
                    Navigator.pop(
                      context,
                      _VolunteerEntry(
                        id: '',
                        name: name,
                        role: _roleCtrl.text.trim().isNotEmpty
                            ? _roleCtrl.text.trim()
                            : 'Shelter Support',
                        phone: phone,
                        assignedTask: 'Orientation & Shed Support',
                        onDuty: true,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Register Volunteer',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrganizeCampSheet extends StatefulWidget {
  const _OrganizeCampSheet({
    required this.isDark,
    required this.shelterName,
  });

  final bool isDark;
  final String shelterName;

  @override
  State<_OrganizeCampSheet> createState() => _OrganizeCampSheetState();
}

class _OrganizeCampSheetState extends State<_OrganizeCampSheet> {
  final _titleCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: '30 Dec 2026 • 9:30 AM');
  late final TextEditingController _venueCtrl;
  final _servicesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _venueCtrl = TextEditingController(text: widget.shelterName);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _venueCtrl.dispose();
    _servicesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Organize Local Medical Camp',
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Camp Title *',
                  hintText: 'e.g. Free Cattle Vaccination & Health Camp',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _dateCtrl,
                decoration: const InputDecoration(labelText: 'Date & Time'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _venueCtrl,
                decoration: const InputDecoration(labelText: 'Venue / Location'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _servicesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Medical Services Offered',
                  hintText: 'Vaccination, deworming, wound care, vet consultation',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_titleCtrl.text.trim().isEmpty) return;
                    FocusScope.of(context).unfocus();
                    Navigator.pop(
                      context,
                      _MedicalCampItem(
                        id: '',
                        title: _titleCtrl.text.trim(),
                        dateLabel: _dateCtrl.text.trim(),
                        venue: _venueCtrl.text.trim(),
                        partnerTeam: 'Hosted by ${widget.shelterName}',
                        services: _servicesCtrl.text.trim().isNotEmpty
                            ? _servicesCtrl.text.trim()
                            : 'General checkup, vaccination & deworming',
                        joined: true,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Publish Camp Schedule',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAwarenessProgramSheet extends StatefulWidget {
  const _AddAwarenessProgramSheet({
    required this.isDark,
    required this.shelterName,
  });

  final bool isDark;
  final String shelterName;

  @override
  State<_AddAwarenessProgramSheet> createState() =>
      _AddAwarenessProgramSheetState();
}

class _AddAwarenessProgramSheetState extends State<_AddAwarenessProgramSheet> {
  static const List<String> _audiences = [
    'Local Farmers & Villagers',
    'Village Panchayats & Market Vendors',
    'Youth Groups & Schools',
    'Goshala Caretakers & Volunteers',
    'General Community',
  ];

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final _titleCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  late final TextEditingController _dateCtrl;
  final _timeCtrl = TextEditingController(text: '10:00 AM');
  final _agendaCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  String _audience = _audiences.first;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _dateCtrl = TextEditingController(text: _formatDate(_selectedDate));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _placeCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _agendaCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')} ${_monthNames[dt.month - 1]} ${dt.year}';

  String _formatTime(TimeOfDay t) {
    final hour12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: true,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _dateCtrl.text = _formatDate(picked);
        _validationError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      useRootNavigator: true,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
        _timeCtrl.text = _formatTime(picked);
        _validationError = null;
      });
    }
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final place = _placeCtrl.text.trim();
    final date = _dateCtrl.text.trim();
    final time = _timeCtrl.text.trim();
    final rawAgenda = _agendaCtrl.text.trim();

    if (title.isEmpty || place.isEmpty || time.isEmpty || rawAgenda.isEmpty) {
      setState(() {
        _validationError =
            'Please fill in program title, place, specific time, and agenda.';
      });
      return;
    }

    final dateTimeLabel = date.isNotEmpty ? '$date • $time' : time;
    final parsedPoints = rawAgenda
        .split(RegExp(r'[\n;]+'))
        .map((line) => line.replaceFirst(RegExp(r'^[\-\•\*\d\.\)\s]+'), '').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final summaryAgenda = parsedPoints.length > 1
        ? parsedPoints.join(' • ')
        : rawAgenda;
    final keyPoints = parsedPoints.isNotEmpty
        ? parsedPoints
        : <String>[rawAgenda];

    FocusScope.of(context).unfocus();
    Navigator.pop(
      context,
      _AwarenessProgramItem(
        id: '',
        title: title,
        audience: _audience,
        place: place,
        dateTimeLabel: dateTimeLabel,
        agenda: summaryAgenda,
        keyPoints: keyPoints,
        isCustom: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.campaign_rounded, color: Brand.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Add Awareness Program',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close_rounded, color: titleColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Program Title *',
                  hintText: 'e.g. Clean Fodder & Plastic-Free Village Drive',
                ),
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _placeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Place / Venue *',
                  hintText: 'e.g. Gram Panchayat Ground, Wagholi',
                  prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                ),
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _dateCtrl,
                      decoration: InputDecoration(
                        labelText: 'Date *',
                        hintText: 'DD MMM YYYY',
                        suffixIcon: IconButton(
                          tooltip: 'Pick Date',
                          onPressed: _pickDate,
                          icon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _timeCtrl,
                      decoration: InputDecoration(
                        labelText: 'Specific Time *',
                        hintText: 'e.g. 10:30 AM',
                        suffixIcon: IconButton(
                          tooltip: 'Pick Time',
                          onPressed: _pickTime,
                          icon: const Icon(Icons.schedule_rounded, size: 19),
                        ),
                      ),
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _audience,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Target Audience'),
                items: _audiences
                    .map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text(a, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) =>
                    setState(() => _audience = v ?? _audiences.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _agendaCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Specific Agenda *',
                  hintText:
                      'Topics & plan (put each agenda item on a new line)',
                  alignLabelWithHint: true,
                ),
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
              ),
              if (_validationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _validationError!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.event_available_rounded, size: 18),
                  label: const Text(
                    'Schedule Awareness Program',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
