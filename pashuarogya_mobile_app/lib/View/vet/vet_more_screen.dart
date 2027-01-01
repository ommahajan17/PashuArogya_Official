import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_knowledge_item.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_veterinary_repository.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/user_role_service.dart';
import 'vet_resource_detail_screen.dart';

/// Screen 5: More — Profile, reports, resources and settings with professional animations
class VetMoreScreen extends StatefulWidget {
  const VetMoreScreen({
    required this.state,
    required this.authService,
    this.onNavigate,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;
  final ValueChanged<int>? onNavigate;

  @override
  State<VetMoreScreen> createState() => _VetMoreScreenState();
}

class _VetMoreScreenState extends State<VetMoreScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  Map<String, dynamic>? _vetDetails;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _animController.forward();
    _loadVetDetails();
  }

  Future<void> _loadVetDetails() async {
    final email = (widget.state.email?.trim().isNotEmpty ?? false)
        ? widget.state.email!.trim()
        : await UserRoleService().getLastRegisteredVetEmail();
    if (email == null || email.isEmpty) return;
    final details = await UserRoleService().getVeterinarianApplication(email);
    if (mounted && details != null) {
      setState(() => _vetDetails = details);
    }
  }

  String _resolveDoctorName() {
    final stateName = widget.state.displayName?.trim() ?? '';
    if (stateName.isNotEmpty) return AppState.formatDoctorName(stateName);
    final appDocName = _vetDetails?['doctor_name']?.toString().trim() ?? '';
    if (appDocName.isNotEmpty) return AppState.formatDoctorName(appDocName);
    return widget.state.resolvedDoctorName;
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context) || widget.state.isDarkMode;
    final doctorName = _resolveDoctorName();
    final councilReg = (_vetDetails?['council_reg_no']?.toString().trim().isNotEmpty ?? false)
        ? _vetDetails!['council_reg_no'].toString().trim()
        : '';
    final councilName = (_vetDetails?['council_name']?.toString().trim().isNotEmpty ?? false)
        ? _vetDetails!['council_name'].toString().trim()
        : 'State Veterinary Council';

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          'More Options',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 90),
        children: [
          // Doctor Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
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
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                  child: Icon(
                    Icons.medical_services_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    size: 30,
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
                              doctorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 13,
                                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'VCI Verified',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Reg: $councilReg',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                      Text(
                        councilName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Veterinary Management Services',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          const SizedBox(height: 12),

          // 1. Profile Option Card with Animation
          _buildAnimatedOption(
            index: 0,
            title: 'Doctor Profile & Credentials',
            subtitle: 'Registration numbers, qualification degrees, clinic details and bio',
            icon: Icons.person_pin_rounded,
            badge: 'Verified',
            color: Brand.forest,
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VetProfileDetailView(
                    doctorName: doctorName,
                    councilReg: councilReg,
                    councilName: councilName,
                    isDark: isDark,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // 2. Reports Option Card with Animation
          _buildAnimatedOption(
            index: 1,
            title: 'Clinical Reports & Case Analytics',
            subtitle: 'Monthly patient treatments, triage breakdown and prescription audits',
            icon: Icons.analytics_rounded,
            badge: '84 Cases',
            color: const Color(0xFF2563EB),
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VetReportsDetailView(isDark: isDark),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // 3. Resources Option Card with Animation
          _buildAnimatedOption(
            index: 2,
            title: 'Veterinary Resources & Formulary',
            subtitle: 'Dosage guidelines, VCI statutory ethics, and disease advisories',
            icon: Icons.menu_book_rounded,
            badge: 'Updated 2026',
            color: const Color(0xFFD97706),
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VetResourcesDetailView(isDark: isDark),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // 4. Settings Option Card with Animation
          _buildAnimatedOption(
            index: 3,
            title: 'Practice & Application Settings',
            subtitle: 'Clinic hours, emergency ringtones, dark mode and sign out',
            icon: Icons.settings_rounded,
            badge: null,
            color: const Color(0xFF475569),
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VetSettingsDetailView(
                    state: widget.state,
                    authService: widget.authService,
                    isDark: isDark,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedOption({
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
    required String? badge,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final start = 0.15 * index;
    final end = (start + 0.5).clamp(0.0, 1.0);
    final curve = CurvedAnimation(
      parent: _animController,
      curve: Interval(start, end, curve: Curves.easeOutBack),
    );

    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1.0 - curve.value) * 35),
          child: Opacity(
            opacity: curve.value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.2)
                      : Brand.forest.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.25 : 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: isDark ? Colors.white : color,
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
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                          ),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badge,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: color,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.3,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 1. Doctor Profile Detail View (Within persistent bottom navigation)
class VetProfileDetailView extends StatefulWidget {
  const VetProfileDetailView({
    required this.doctorName,
    required this.councilReg,
    required this.councilName,
    required this.isDark,
    this.onBack,
    super.key,
  });

  final String doctorName;
  final String councilReg;
  final String councilName;
  final bool isDark;
  final VoidCallback? onBack;

  @override
  State<VetProfileDetailView> createState() => _VetProfileDetailViewState();
}

class _VetProfileDetailViewState extends State<VetProfileDetailView> {
  late String _doctorName;
  late String _councilReg;
  late String _councilName;
  String _qualification = 'Not provided';
  String _college = 'Not provided';
  final String _experience = 'Not provided';
  String _clinicName = 'Not provided';
  String _clinicAddress = 'Not provided';
  bool _emergency24x7 = true;
  int _teleconsultFee = 200;
  int _farmVisitFee = 400;

  @override
  void initState() {
    super.initState();
    final stateName = AppState.instance.displayName?.trim() ?? '';
    if (stateName.isNotEmpty) {
      _doctorName = AppState.formatDoctorName(stateName);
    } else if (widget.doctorName.trim().isNotEmpty) {
      _doctorName = AppState.formatDoctorName(widget.doctorName);
    } else {
      _doctorName = AppState.instance.resolvedDoctorName;
    }
    _councilReg = widget.councilReg;
    _councilName = widget.councilName;
    AppState.instance.addListener(_onAppStateChanged);
    _hydrateVetProfile();
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    final stateName = AppState.instance.displayName?.trim() ?? '';
    if (stateName.isNotEmpty && mounted) {
      final formatted = AppState.formatDoctorName(stateName);
      if (formatted != _doctorName) {
        setState(() => _doctorName = formatted);
      }
    }
  }

  Future<void> _hydrateVetProfile() async {
    final state = AppState.instance;
    final email = (state.email?.trim().isNotEmpty ?? false)
        ? state.email!.trim()
        : await UserRoleService().getLastRegisteredVetEmail();
    if (email == null || email.isEmpty) return;

    final details = await UserRoleService().getVeterinarianApplication(email);
    if (!mounted || details == null) return;

    setState(() {
      final hasStateName = state.displayName?.trim().isNotEmpty ?? false;
      final appName = details['doctor_name']?.toString().trim() ?? '';
      if (!hasStateName && appName.isNotEmpty) {
        _doctorName = AppState.formatDoctorName(appName);
      }
      final appReg = details['council_reg_no']?.toString().trim() ?? '';
      if (appReg.isNotEmpty) _councilReg = appReg;
      final appCouncil = details['council_name']?.toString().trim() ?? '';
      if (appCouncil.isNotEmpty) _councilName = appCouncil;
      final appDegree = details['primary_degree']?.toString().trim() ?? '';
      if (appDegree.isNotEmpty) _qualification = appDegree;
      final appCollege = details['college_name']?.toString().trim() ?? '';
      if (appCollege.isNotEmpty) _college = appCollege;
      final appClinic = details['clinic_name']?.toString().trim() ?? '';
      if (appClinic.isNotEmpty) _clinicName = appClinic;
      final appAddress = details['clinic_address']?.toString().trim() ?? '';
      if (appAddress.isNotEmpty) _clinicAddress = appAddress;
    });
  }

  void _openEditClinicSheet() {
    final isDark = Brand.isDark(context);
    final nameCtrl = TextEditingController(text: _doctorName);
    final clinicCtrl = TextEditingController(text: _clinicName);
    final addressCtrl = TextEditingController(text: _clinicAddress);
    final feeCtrl = TextEditingController(text: _teleconsultFee.toString());
    final visitCtrl = TextEditingController(text: _farmVisitFee.toString());
    bool tempEmergency = _emergency24x7;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Practice & Clinic Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: isDark ? Colors.white70 : Brand.forest),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                decoration: InputDecoration(
                  labelText: 'Doctor Full Name',
                  labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: clinicCtrl,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                decoration: InputDecoration(
                  labelText: 'Clinic / Hospital Name',
                  labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                decoration: InputDecoration(
                  labelText: 'Clinic Physical Address',
                  labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: feeCtrl,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                      decoration: InputDecoration(
                        labelText: 'Consult Fee (₹)',
                        labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: visitCtrl,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                      decoration: InputDecoration(
                        labelText: 'Farm Visit Fee (₹)',
                        labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '24x7 Emergency On-Call Duty',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                value: tempEmergency,
                activeThumbColor: Brand.green,
                onChanged: (v) => setSheetState(() => tempEmergency = v),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final rawName = nameCtrl.text.trim();
                    final updatedName = rawName.isNotEmpty
                        ? AppState.formatDoctorName(rawName)
                        : _doctorName;
                    setState(() {
                      _doctorName = updatedName;
                      _clinicName = clinicCtrl.text.trim().isNotEmpty ? clinicCtrl.text.trim() : _clinicName;
                      _clinicAddress = addressCtrl.text.trim().isNotEmpty ? addressCtrl.text.trim() : _clinicAddress;
                      _teleconsultFee = int.tryParse(feeCtrl.text) ?? _teleconsultFee;
                      _farmVisitFee = int.tryParse(visitCtrl.text) ?? _farmVisitFee;
                      _emergency24x7 = tempEmergency;
                    });
                    if (rawName.isNotEmpty) {
                      await AppState.instance.updateProfile(
                        name: updatedName,
                        villageName: AppState.instance.village ?? '',
                        districtName: AppState.instance.district ?? '',
                      );
                    }
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Clinic & Practice information updated successfully!'),
                        backgroundColor: Brand.forest,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.forest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Save Practice Changes', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCertificateDialog() {
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.verified_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.green),
            const SizedBox(width: 8),
            Text('VCI Verification', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: isDark ? Colors.white : Brand.ink)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Practitioner: $_doctorName', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: isDark ? Colors.white : Brand.ink)),
            const SizedBox(height: 4),
            Text('Registration No: $_councilReg', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: isDark ? const Color(0xFF86EFAC) : Brand.green)),
            Text('Council: $_councilName', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
            Divider(height: 20, color: isDark ? Brand.darkBorder : Brand.border),
            Text(
              'Status: Actively Registered & Audited under Indian Veterinary Council Act 1984.',
              style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: '$_doctorName | Reg: $_councilReg | $_councilName'));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Doctor registration credentials copied to clipboard!')),
              );
            },
            child: Text('Copy Credentials', style: TextStyle(color: isDark ? const Color(0xFF86EFAC) : Brand.forest)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: Brand.forest, foregroundColor: Colors.white),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.onBack?.call();
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: Text(
            'Doctor Profile',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
          leading: BackButton(
            color: isDark ? Colors.white : Brand.forest,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              widget.onBack?.call();
            },
          ),
          actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 26),
            tooltip: 'Edit Clinic Details',
            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            onPressed: _openEditClinicSheet,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _doctorName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.qr_code_2_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                      tooltip: 'View Digital Certificate',
                      onPressed: _showCertificateDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Council Registration: $_councilReg',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                ),
                Text(
                  _councilName,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
                Divider(height: 24, color: isDark ? Brand.darkBorder : Brand.border),
                _buildInfoRow('Primary Qualification', _qualification, isDark),
                _buildInfoRow('University / College', _college, isDark),
                _buildInfoRow('Clinical Experience', _experience, isDark),
                _buildInfoRow('Clinic Name', _clinicName, isDark),
                _buildInfoRow('Clinic Address', _clinicAddress, isDark),
                _buildInfoRow('Emergency Service', _emergency24x7 ? '24x7 Emergency Call Available' : 'Clinic Hours Only', isDark),
                _buildInfoRow('Teleconsultation Fee', '₹$_teleconsultFee per digital session', isDark),
                _buildInfoRow('Farm Visit Charge', '₹$_farmVisitFee + travel allowance', isDark),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Working Edit Button
          OutlinedButton.icon(
            onPressed: _openEditClinicSheet,
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text('Update Clinic & Consultation Pricing', style: TextStyle(fontWeight: FontWeight.w800)),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              side: BorderSide(color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 14),

          // Official verification seal
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Verified Veterinary Practitioner registered under Section 44 of Indian Veterinary Council Act 1984.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark ? Brand.darkText : Brand.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// 2. Clinical Reports & Case Analytics View (Live Server Metrics)
class VetReportsDetailView extends StatefulWidget {
  const VetReportsDetailView({required this.isDark, this.onBack, super.key});
  final bool isDark;
  final VoidCallback? onBack;

  @override
  State<VetReportsDetailView> createState() => _VetReportsDetailViewState();
}

class _VetReportsDetailViewState extends State<VetReportsDetailView> {
  final _repo = BackendVeterinaryRepository();
  bool _loading = true;
  String? _error;
  List<Map<String, Object?>> _assignments = const [];
  List<Map<String, Object?>> _consultations = const [];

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
      final results = await Future.wait([
        _repo.getAssignments(),
        _repo.getConsultations(),
      ]);
      if (!mounted) return;
      setState(() {
        _assignments = results[0];
        _consultations = results[1];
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
        _error = 'Could not load clinical metrics from server.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final total = _assignments.length;
    final completed = _assignments
        .where(
          (a) => (a['assignment_status']?.toString() ?? '').toUpperCase() ==
              'COMPLETED',
        )
        .length;
    final accepted = _assignments
        .where(
          (a) => (a['assignment_status']?.toString() ?? '').toUpperCase() ==
              'ACCEPTED',
        )
        .length;
    final pending = _assignments
        .where(
          (a) => (a['assignment_status']?.toString() ?? '').toUpperCase() ==
              'PENDING',
        )
        .length;
    final resolutionRate =
        total == 0 ? '—' : '${((completed / total) * 100).toStringAsFixed(0)}%';

    final speciesCounts = <String, int>{};
    for (final a in _assignments) {
      final sp = (a['species']?.toString().trim().isNotEmpty == true)
          ? a['species']!.toString().trim()
          : 'Other';
      speciesCounts[sp] = (speciesCounts[sp] ?? 0) + 1;
    }

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.onBack?.call();
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: Text(
            AppLanguage.t('Clinical Reports & Analytics'),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
          leading: BackButton(
            color: isDark ? Colors.white : Brand.forest,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              widget.onBack?.call();
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              onPressed: _load,
            ),
          ],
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
                      const SizedBox(height: 8),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _load,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: _load,
                color: Brand.green,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 90),
                  children: [
                    Row(
                      children: [
                        _metricTile('$total', 'Total Assigned', Brand.forest, isDark),
                        const SizedBox(width: 8),
                        _metricTile(resolutionRate, 'Completion Rate', Brand.green, isDark),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _metricTile('$accepted', 'Active / Accepted', const Color(0xFF2563EB), isDark),
                        const SizedBox(width: 8),
                        _metricTile('$pending', 'Pending Response', const Color(0xFFD97706), isDark),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Species Breakdown',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      child: speciesCounts.isEmpty
                          ? Text(
                              'No assigned cases recorded yet.',
                              style: TextStyle(
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            )
                          : Column(
                              children: speciesCounts.entries.map((e) {
                                final ratio = total == 0 ? 0.0 : e.value / total;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _progressRow(
                                    e.key,
                                    ratio,
                                    '${e.value} case${e.value == 1 ? '' : 's'}',
                                    Brand.green,
                                    isDark,
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Recent Consultations (${_consultations.length})',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_consultations.isEmpty)
                      Text(
                        'No consultations recorded yet.',
                        style: TextStyle(
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      )
                    else
                      ..._consultations.take(15).map((c) {
                        final animal = (c['animal_name'] ?? 'Animal').toString();
                        final farmer = (c['farmer_name'] ?? 'Farmer').toString();
                        final status = (c['status'] ?? '').toString();
                        final type = (c['type'] ?? '').toString();
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? Brand.darkBorder : Brand.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$animal • $farmer',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: isDark ? Colors.white : Brand.forest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$type • $status',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark ? Brand.darkMuted : Brand.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _metricTile(String value, String label, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? Brand.darkMuted : Brand.muted)),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(String label, double ratio, String count, Color color, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Brand.darkText : Brand.ink,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              count,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: ratio,
          backgroundColor: isDark ? Brand.darkBg : const Color(0xFFE2E8F0),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}

/// 3. Veterinary Resources & Knowledge Base View matching exact image specification
class VetResourcesDetailView extends StatefulWidget {
  const VetResourcesDetailView({required this.isDark, this.onBack, super.key});
  final bool isDark;
  final VoidCallback? onBack;

  @override
  State<VetResourcesDetailView> createState() => _VetResourcesDetailViewState();
}

class _VetResourcesDetailViewState extends State<VetResourcesDetailView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'Diseases'; // Default matching screenshot

  // Live getter ensures Hot Reload immediately picks up all government guidelines
  List<VetKnowledgeItem> get _allKnowledgeItems => VetKnowledgeRepository.getItems();

  // Dosage calculator state
  final TextEditingController _weightCtrl = TextEditingController(text: '350');
  String _calcDrug = 'Meloxicam (0.5 mg/kg)';
  String? _calcResult;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _calculateDosage(StateSetter setModalState) {
    final weight = double.tryParse(_weightCtrl.text);
    if (weight == null || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid animal weight in kg.')),
      );
      return;
    }

    setModalState(() {
      if (_calcDrug.contains('Meloxicam')) {
        final ml = (weight * 0.5 / 5.0).toStringAsFixed(1);
        final mg = (weight * 0.5).toStringAsFixed(0);
        _calcResult = 'Dose: $mg mg ($ml ml of 5mg/ml) IM/SC route once daily.';
      } else if (_calcDrug.contains('Ivermectin')) {
        final ml = (weight / 50.0).toStringAsFixed(1);
        _calcResult = 'Dose: $ml ml subcutaneous only (SC) single dose.';
      } else if (_calcDrug.contains('Oxytetracycline')) {
        final ml = (weight * 10 / 100.0).toStringAsFixed(1);
        _calcResult = 'Dose: $ml ml deep IM once daily (split sites if >20ml).';
      } else {
        _calcResult = 'Dose: 350-450 ml slow IV warmed to body temperature.';
      }
    });
  }

  void _openDosageCalculatorSheet() {
    final isDark = Brand.isDark(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calculate_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                      const SizedBox(width: 8),
                      Text(
                        'Quick Dosage Calculator',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: isDark ? Colors.white70 : Brand.forest),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _calcDrug,
                isExpanded: true,
                dropdownColor: isDark ? Brand.darkCard : Colors.white,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13.5, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Select Medication',
                  labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: const [
                  DropdownMenuItem(value: 'Meloxicam (0.5 mg/kg)', child: Text('Meloxicam (NSAID / Anti-inflammatory)')),
                  DropdownMenuItem(value: 'Oxytetracycline (10 mg/kg)', child: Text('Oxytetracycline LA (Broad Spectrum)')),
                  DropdownMenuItem(value: 'Ivermectin (1ml / 50kg)', child: Text('Ivermectin 1% (Anthelmintic)')),
                  DropdownMenuItem(value: 'Calcium Borogluconate', child: Text('Calcium Borogluconate 25% (Milk Fever)')),
                ],
                onChanged: (val) {
                  if (val != null) setModalState(() => _calcDrug = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                decoration: InputDecoration(
                  labelText: 'Livestock Body Weight (kg)',
                  labelStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                  hintText: 'e.g. 350',
                  hintStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _calculateDosage(setModalState),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.forest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Calculate Exact Dose', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              if (_calcResult != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _calcResult!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final query = _searchCtrl.text.toLowerCase().trim();

    // Filter knowledge base items by search query and active category pill
    final filtered = _allKnowledgeItems.where((item) {
      final matchesSearch = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.species.toLowerCase().contains(query) ||
          item.pathogen.toLowerCase().contains(query) ||
          (item.govtAuthority?.toLowerCase().contains(query) ?? false) ||
          (item.circularNumber?.toLowerCase().contains(query) ?? false) ||
          item.symptoms.any((s) => s.toLowerCase().contains(query)) ||
          item.treatment.any((t) => t.medication.toLowerCase().contains(query));

      // When doctor searches, search across all categories; otherwise filter by active category pill
      final matchesCategory = query.isNotEmpty ||
          _selectedCategory == 'All' ||
          item.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.onBack?.call();
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: Text(
            AppLanguage.tr(
              en: 'Knowledge Base',
              mr: 'पशुवैद्यकीय ज्ञान भांडार',
              hi: 'पशुचिकित्सा ज्ञान भंडार',
            ),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 19,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
          leading: BackButton(
            color: isDark ? Colors.white : Brand.forest,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              widget.onBack?.call();
            },
          ),
          actions: [
            IconButton(
              key: const Key('kb_appbar_guidelines_btn'),
              icon: const Icon(Icons.account_balance_rounded),
              tooltip: AppLanguage.t('Government Disease Guidelines'),
              color: _selectedCategory == 'Guidelines'
                  ? Brand.green
                  : (isDark ? const Color(0xFF86EFAC) : Brand.forest),
              onPressed: () {
                _searchCtrl.clear();
                setState(() => _selectedCategory = 'Guidelines');
              },
            ),
            IconButton(
              icon: const Icon(Icons.calculate_outlined),
              tooltip: 'Dosage Calculator',
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              onPressed: _openDosageCalculatorSheet,
            ),
          ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
        children: [
          // 1. Search Bar matching 2nd image specification
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Brand.forest,
              ),
              decoration: InputDecoration(
                hintText: 'Search diseases, treatment, guidelines...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: isDark ? Brand.darkMuted : const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF64748B),
                  size: 21,
                ),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Category Filter Pills: [Diseases] [Treatment] [Prevention] [Guidelines]
          Row(
            children: [
              _buildCategoryPill('Diseases', isDark),
              const SizedBox(width: 6),
              _buildCategoryPill('Treatment', isDark),
              const SizedBox(width: 6),
              _buildCategoryPill('Prevention', isDark),
              const SizedBox(width: 6),
              _buildCategoryPill('Guidelines', isDark),
            ],
          ),
          const SizedBox(height: 14),

          // Official Government Disease Guidelines Banner (shown on Guidelines tab)
          if (_selectedCategory == 'Guidelines' && query.isEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF166534)
                      : Brand.green.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      size: 22,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLanguage.t('Government Disease Guidelines'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AppLanguage.t(
                            'Official DAHD & State Govt. disease-wise treatment, prevention & quarantine SOPs',
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.35,
                            color: isDark ? Brand.darkText : Brand.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 3. Resource Cards List
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 48, color: isDark ? Brand.darkMuted : Brand.muted),
                    const SizedBox(height: 10),
                    Text(
                      'No matching resources found for "${_searchCtrl.text}"',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _selectedCategory = 'Diseases');
                      },
                      child: const Text('Reset Search & Filters'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filtered.map((item) => _buildResourceListItem(item, isDark)),

          const SizedBox(height: 14),

          // Quick Dosage Calculator Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.forest.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Brand.forest.withValues(alpha: isDark ? 0.25 : 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.calculate_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Veterinary Drug Dosage Calculator',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Instant mg/kg to ml conversions for livestock',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _openDosageCalculatorSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.forest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Open', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildCategoryPill(String category, bool isDark) {
    final isSelected = _selectedCategory == category;

    return Expanded(
      child: GestureDetector(
        key: Key('kb_tab_$category'),
        onTap: () {
          setState(() {
            // If already selected, allow tapping to toggle to 'All', otherwise select
            if (_selectedCategory == category) {
              _selectedCategory = 'All';
            } else {
              _selectedCategory = category;
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? Brand.forest
                : (isDark ? Brand.darkCard : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? Brand.forest
                  : (isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
              width: 1.1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Brand.forest.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              AppLanguage.t(category),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : const Color(0xFF475569)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResourceListItem(VetKnowledgeItem item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VetResourceDetailScreen(
                  item: item,
                  isDark: isDark,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Green rounded square icon badge matching screenshot
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkPale : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF86EFAC).withValues(alpha: 0.3)
                          : const Color(0xFF86EFAC),
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      item.icon,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.isNewDiseaseGuideline) ...[
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF172554)
                                    : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'GOVT SOP',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: isDark
                                      ? const Color(0xFF93C5FD)
                                      : const Color(0xFF1D4ED8),
                                ),
                              ),
                            ),
                            if (item.circularNumber != null) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  item.circularNumber!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Brand.darkMuted : Brand.muted,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: isDark ? Brand.darkMuted : const Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 4. Practice & Application Settings View
class VetSettingsDetailView extends StatefulWidget {
  const VetSettingsDetailView({
    required this.state,
    required this.authService,
    required this.isDark,
    this.onBack,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;
  final bool isDark;
  final VoidCallback? onBack;

  @override
  State<VetSettingsDetailView> createState() => _VetSettingsDetailViewState();
}

class _VetSettingsDetailViewState extends State<VetSettingsDetailView> {
  bool _loudEmergencyRingtone = true;
  bool _smsAlerts = true;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChange);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context) || widget.state.isDarkMode;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.onBack?.call();
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: Text(
            AppLanguage.t('Settings & Preferences'),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
          leading: BackButton(
            color: isDark ? Colors.white : Brand.forest,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              widget.onBack?.call();
            },
          ),
        ),
        body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 90),
        children: [
          Material(
            color: isDark ? Brand.darkCard : Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(
                    AppLanguage.t('Dark Mode Appearance'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                  subtitle: Text(
                    AppLanguage.t('High contrast night mode for field night visits'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                  value: widget.state.isDarkMode,
                  activeThumbColor: Brand.green,
                  onChanged: (v) => widget.state.setDarkMode(v),
                ),
                Divider(height: 1, color: isDark ? Brand.darkBorder : Brand.border),
                SwitchListTile(
                  title: Text(
                    AppLanguage.t('Loud Emergency Ringtone'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                  subtitle: Text(
                    AppLanguage.t('Audible siren for critical 1962 animal triage'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                  value: _loudEmergencyRingtone,
                  activeThumbColor: Brand.green,
                  onChanged: (v) {
                    setState(() => _loudEmergencyRingtone = v);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          v
                              ? AppLanguage.tr(
                                  en: 'Emergency triage alarm enabled.',
                                  mr: 'आणीबाणी अलार्म सुरू केला.',
                                  hi: 'आपातकालीन अलार्म चालू किया गया।',
                                )
                              : AppLanguage.tr(
                                  en: 'Emergency triage alarm muted.',
                                  mr: 'आणीबाणी अलार्म बंद केला.',
                                  hi: 'आपातकालीन अलार्म बंद किया गया।',
                                ),
                        ),
                      ),
                    );
                  },
                ),
                Divider(height: 1, color: isDark ? Brand.darkBorder : Brand.border),
                SwitchListTile(
                  title: Text(
                    AppLanguage.t('SMS Dispatch Alerts'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                  subtitle: Text(
                    AppLanguage.t('Instant SMS ping on urgent livestock requests'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                  value: _smsAlerts,
                  activeThumbColor: Brand.green,
                  onChanged: (v) => setState(() => _smsAlerts = v),
                ),
                Divider(height: 1, color: isDark ? Brand.darkBorder : Brand.border),

                // App Language Selector (English / मराठी / हिंदी)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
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
                          Expanded(
                            child: Text(
                              AppLanguage.t('App Language'),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: isDark ? Colors.white : Brand.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        AppLanguage.t(
                          'Translate the entire app to English, Marathi or Hindi',
                        ),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildLanguageChip(
                            key: const Key('vet_lang_en'),
                            label: 'English',
                            value: 'English',
                            selected: widget.state.isEnglish,
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8),
                          _buildLanguageChip(
                            key: const Key('vet_lang_mr'),
                            label: 'मराठी',
                            value: 'मराठी',
                            selected: widget.state.isMarathi,
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8),
                          _buildLanguageChip(
                            key: const Key('vet_lang_hi'),
                            label: 'हिंदी',
                            value: 'हिन्दी',
                            selected: widget.state.isHindi,
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sign out button
          ElevatedButton.icon(
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(
              AppLanguage.t('Sign Out from Veterinary Portal'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildLanguageChip({
    required Key key,
    required String label,
    required String value,
    required bool selected,
    required bool isDark,
  }) {
    return Expanded(
      child: GestureDetector(
        key: key,
        onTap: () async {
          if (selected) return;
          await widget.state.setLanguage(value);
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  AppLanguage.tr(
                    en: 'App language changed to English',
                    mr: 'अॅपची भाषा मराठीमध्ये बदलली आहे',
                    hi: 'ऐप की भाषा हिंदी में बदल दी गई है',
                  ),
                ),
                backgroundColor: Brand.forest,
                duration: const Duration(seconds: 3),
              ),
            );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                : (isDark ? Brand.darkBg : Brand.cream),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                  : (isDark ? Brand.darkBorder : Brand.border),
              width: selected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? Colors.white
                        : (isDark ? Brand.darkText : Brand.ink),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    final isDark = Brand.isDark(context) || widget.state.isDarkMode;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkCard : Colors.white,
        title: Text(
          AppLanguage.t('Sign Out'),
          style: TextStyle(
            color: isDark ? Colors.white : Brand.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          AppLanguage.t(
            'Are you sure you want to sign out from your veterinary account?',
          ),
          style: TextStyle(
            color: isDark ? Brand.darkMuted : Brand.muted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppLanguage.t('Cancel'),
              style: TextStyle(color: isDark ? Colors.white70 : Brand.forest),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await widget.authService.signOut();
              await widget.state.signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: Text(AppLanguage.t('Sign Out')),
          ),
        ],
      ),
    );
  }
}
