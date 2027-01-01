import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Model/vet/vet_case_detail_model.dart';
import '../../Widgets/app_runtime_states.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';
import 'vet_case_detail_screen.dart';

class VetCasesScreen extends StatefulWidget {
  const VetCasesScreen({this.onNavigate, this.loadCases, super.key});

  final ValueChanged<int>? onNavigate;
  final Future<List<VetCaseDetailData>> Function()? loadCases;

  @override
  State<VetCasesScreen> createState() => _VetCasesScreenState();
}

class _VetCasesScreenState extends State<VetCasesScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasError = false;
  final TextEditingController _searchController = TextEditingController();

  List<VetCaseDetailData> get _allCases => VetClinicalCaseRepository.allCases;

  @override
  void initState() {
    super.initState();
    VetClinicalCaseRepository.casesNotifier.addListener(_onCasesChanged);
    _loadCases(showFullLoader: true);
  }

  void _onCasesChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadCases({bool showFullLoader = true}) async {
    if (showFullLoader && mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }
    try {
      if (widget.loadCases != null) {
        final fetched = await widget.loadCases!();
        VetClinicalCaseRepository.setAssignedCases(fetched);
      } else {
        await VetClinicalCaseRepository.refreshCases();
      }
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
    VetClinicalCaseRepository.casesNotifier.removeListener(_onCasesChanged);
    _searchController.dispose();
    super.dispose();
  }

  List<VetCaseDetailData> get _filteredCases {
    return _allCases.where((c) {
      if (_selectedFilter != 'All' && c.category != _selectedFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final match =
            c.animalName.toLowerCase().contains(q) ||
            c.breed.toLowerCase().contains(q) ||
            c.location.farmerName.toLowerCase().contains(q) ||
            c.tag.toLowerCase().contains(q) ||
            c.farmerDescription.toLowerCase().contains(q) ||
            c.possibleCondition.toLowerCase().contains(q) ||
            c.location.village.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  void _openCaseDetail(BuildContext context, VetCaseDetailData c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            VetCaseDetailScreen(caseData: c, onNavigateTab: widget.onNavigate),
      ),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final all = _allCases;
    final cases = _filteredCases;
    final emergencyCount = all.where((c) => c.category == 'Emergency').length;
    final newHandoffCount = all
        .where((c) => c.category == 'New Handoffs')
        .length;
    final assignedCount = all.where((c) => c.category == 'Assigned').length;
    final activeCount = all.where((c) => c.category == 'Active').length;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          AppLanguage.t('Clinical Cases'),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        actions: [
          IconButton(
            key: const Key('vet_cases_refresh_btn'),
            icon: Icon(
              Icons.refresh_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
            tooltip: AppLanguage.t('Refresh'),
            onPressed: _isLoading
                ? null
                : () => _loadCases(showFullLoader: true),
          ),
          IconButton(
            icon: Icon(
              Icons.tune_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
            tooltip: 'Filter Options',
            onPressed: () {
              setState(() => _selectedFilter = 'All');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const AppLoadingStateView()
          : _hasError
          ? AppErrorStateView(onRetry: () => _loadCases(showFullLoader: true))
          : RefreshIndicator(
              color: Brand.forest,
              onRefresh: () => _loadCases(showFullLoader: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                children: [
                  // Subtitle
                  Text(
                    AppLanguage.tr(
                      en: 'Emergency, new handoffs, assigned and active clinical cases',
                      mr: 'आणीबाणी, नवीन प्रकरणे, नेमलेली आणि सक्रिय क्लिनिकल प्रकरणे',
                      hi: 'आपातकालीन, नए हैंडऑफ़, सौंपे गए और सक्रिय क्लिनिकल मामले',
                    ),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Search input
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: AppLanguage.tr(
                        en: 'Search animal, farmer, or tag',
                        mr: 'प्राणी, शेतकरी किंवा टॅग शोधा',
                        hi: 'पशु, किसान या टैग खोजें',
                      ),
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark ? Brand.darkCard : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Filter chips row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                          'All',
                          AppLanguage.tr(
                            en: 'All (${all.length})',
                            mr: 'सर्व (${all.length})',
                            hi: 'सभी (${all.length})',
                          ),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Emergency',
                          AppLanguage.tr(
                            en: '🚨 Emergency ($emergencyCount)',
                            mr: '🚨 आणीबाणी ($emergencyCount)',
                            hi: '🚨 आपातकाल ($emergencyCount)',
                          ),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'New Handoffs',
                          AppLanguage.tr(
                            en: '⚡ New Handoffs ($newHandoffCount)',
                            mr: '⚡ नवीन प्रकरणे ($newHandoffCount)',
                            hi: '⚡ नए मामले ($newHandoffCount)',
                          ),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Assigned',
                          AppLanguage.tr(
                            en: '📋 Assigned ($assignedCount)',
                            mr: '📋 नेमलेले ($assignedCount)',
                            hi: '📋 सौंपे गए ($assignedCount)',
                          ),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Active',
                          AppLanguage.tr(
                            en: '🩺 Active ($activeCount)',
                            mr: '🩺 सक्रिय ($activeCount)',
                            hi: '🩺 सक्रिय ($activeCount)',
                          ),
                          isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (cases.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      child: AppEmptyCasesStateView(
                        actionLabel: all.isNotEmpty ? 'Show All Cases' : null,
                        onAction: all.isNotEmpty
                            ? () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedFilter = 'All';
                                });
                              }
                            : null,
                      ),
                    )
                  else
                    ...cases.map((c) => _buildCaseCard(context, c, isDark)),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterChip(String key, String label, bool isDark) {
    final isSelected = _selectedFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = key),
      selectedColor: isDark ? Brand.darkPale : Brand.forest,
      backgroundColor: isDark ? Brand.darkCard : Colors.white,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        color: isSelected
            ? (isDark ? const Color(0xFF86EFAC) : Colors.white)
            : (isDark ? Brand.darkText : Brand.ink),
      ),
      side: BorderSide(
        color: isSelected
            ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
            : (isDark ? Brand.darkBorder : Brand.border),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildCaseCard(
    BuildContext context,
    VetCaseDetailData c,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.25)
                : Brand.forest.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openCaseDetail(context, c),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: c.category == 'Emergency'
                    ? Colors.redAccent.withValues(alpha: 0.6)
                    : (isDark ? Brand.darkBorder : Brand.border),
                width: c.category == 'Emergency' ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Animal Name & Triage Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? Brand.darkPale : Brand.pale,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              c.imageAsset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.pets_rounded,
                                color: isDark
                                    ? const Color(0xFF86EFAC)
                                    : Brand.green,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${c.animalName} • ${c.breed}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                                Text(
                                  'Tag: ${c.tag} • ${c.reportedTime}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Brand.darkMuted
                                        : Brand.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.riskColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          c.triage,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: c.riskColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Farmer Location & Direct Map Route Strip
                Material(
                  color: isDark ? Brand.darkBg : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openFarmerDirections(context, c.location),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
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
                            color: c.category == 'Emergency'
                                ? Colors.redAccent
                                : Brand.green,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${c.location.farmerName} • ${c.location.village}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                                Text(
                                  c.location.landmark,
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

                // Symptoms & AI Diagnosis
                Text(
                  'Symptoms: ${c.farmerDescription}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBg : Brand.cream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.psychology_rounded,
                        size: 16,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'AI (${c.aiConfidence}%): ${c.possibleCondition}',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFFCBD5E1)
                                : const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _openCaseDetail(context, c),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          foregroundColor: isDark ? Colors.white : Brand.forest,
                          side: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Review Case',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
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
                                animalName: c.animalDisplayTitle,
                                animalId: c.tag,
                                farmerLocation: c.location,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.videocam_rounded, size: 15),
                        label: const Text(
                          'Start Call',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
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
          ),
        ),
      ),
    );
  }
}
