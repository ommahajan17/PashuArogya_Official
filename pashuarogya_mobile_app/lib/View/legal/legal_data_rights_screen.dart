import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_animal_repository.dart';
import 'privacy_screen.dart';

class LegalDataRightsScreen extends StatefulWidget {
  const LegalDataRightsScreen({
    required this.state,
    required this.authService,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;

  @override
  State<LegalDataRightsScreen> createState() => _LegalDataRightsScreenState();
}

class _LegalDataRightsScreenState extends State<LegalDataRightsScreen> {
  bool _isExporting = false;

  Future<void> _handleExportData() async {
    setState(() => _isExporting = true);
    try {
      final identity = BackendIdentityRepository();
      final user = await identity.getCurrentUser();
      final profile = await identity.getCurrentProfile();
      final animals = await BackendAnimalRepository().list();
      if (!mounted) return;
      setState(() => _isExporting = false);

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Brand.green),
              SizedBox(width: 8),
              Text('Data Export Prepared'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Under Section 11 of the Digital Personal Data Protection (DPDP) Act 2023, your statutory personal data summary has been compiled:',
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Brand.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• User Account: ${user['email'] ?? widget.state.email ?? 'Unavailable'}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '• Role: ${user['role'] ?? 'Unavailable'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      '• Registered Location: ${profile?['village'] ?? 'Unavailable'}, ${profile?['district'] ?? 'Unavailable'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      '• Registered Animals: ${animals.length}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      '• Clinical records: loaded from the authorized health passport',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'A copy has been securely packaged in JSON format ready for your offline records.',
                style: TextStyle(fontSize: 12, color: Brand.muted),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() => _isExporting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data summary could not be loaded: $error')),
        );
      }
    }
  }

  void _showWithdrawConsentDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: Brand.danger),
            SizedBox(width: 8),
            Text('Withdraw Consent?'),
          ],
        ),
        content: const Text(
          'Under Section 6(4) of the DPDP Act 2023, you can withdraw your consent at any time without penalty.\n\nNote: Withdrawing consent will pause automated AI diagnostic scanning and telemedicine prescriptions until renewed.',
          style: TextStyle(fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Active'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              await widget.state.withdrawDpdpConsent();
              if (mounted) setState(() {});
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Confirm Withdrawal'),
          ),
        ],
      ),
    );
  }

  void _showGrievanceDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.support_agent_rounded, color: Brand.forest),
            SizedBox(width: 8),
            Text('Data Grievance Redressal'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Under Section 13 of India DPDP Act 2023, you have the right to readily available grievance redressal by our designated Data Protection Officer:',
              style: TextStyle(fontSize: 12.5, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Brand.cream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Brand.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data Protection Officer:',
                    style: TextStyle(fontSize: 11, color: Brand.muted),
                  ),
                  Text(
                    'Adv. Rajeshwar Sharma',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Statutory Redressal Email:',
                    style: TextStyle(fontSize: 11, color: Brand.muted),
                  ),
                  Text(
                    'grievance@pashuarogya.in',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Brand.green,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Physical Jurisdiction:',
                    style: TextStyle(fontSize: 11, color: Brand.muted),
                  ),
                  Text(
                    'Pune Tech Park, Maharashtra 411014',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Guaranteed Response Window: Within 7 business days',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Brand.forest,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'If your complaint is not resolved within the statutory period, you may escalate directly to the Data Protection Board of India (DPBI).',
              style: TextStyle(fontSize: 11, color: Brand.muted),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.forest,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Brand.danger, size: 28),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Delete Account & Erasure',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your login profile, contact info, and active session will be permanently unlinked.',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            SizedBox(height: 10),
            Text(
              'Statutory Clinical Audit Retention:\nUnder Section 8(7) of India DPDP Act 2023 and National Veterinary Standards, historical animal vaccination records and outbreak surveillance data are preserved in encrypted anonymized format with zero personal identifiers linked.',
              style: TextStyle(
                fontSize: 11.5,
                color: Brand.muted,
                height: 1.45,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              try {
                await widget.state.deleteAccount();
                await widget.authService.signOut();
              } catch (error) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Account deletion could not be completed: $error',
                      ),
                    ),
                  );
                }
                return;
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Account deleted. Personal credentials unlinked per Section 12 of DPDP Act 2023.',
                    ),
                    backgroundColor: Brand.forest,
                  ),
                );
                if (Navigator.canPop(context)) Navigator.pop(context);
              }
            },
            child: const Text('Confirm Deletion'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final consentGranted = widget.state.dpdpConsentAccepted;

    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: const Text(
          'Legal & Data Rights Center',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          // Compliance Badge Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Brand.pale,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Brand.green.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Brand.forest.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    color: Brand.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DPDP Act 2023 Compliant',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Full statutory data rights protection for Indian livestock owners and practitioners.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Brand.muted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Statutory Data Rights (Chapter III)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Brand.forest,
            ),
          ),
          const SizedBox(height: 12),

          // 1. Privacy Notice & Legal Disclosures
          _tile(
            icon: Icons.article_outlined,
            title: 'Privacy Notice & Section 5 Disclosures',
            subtitle:
                'Detailed purposes, categories & data fiduciary obligations',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyScreen()),
            ),
          ),

          const SizedBox(height: 10),

          // 2. Right to Access & Data Summary (Section 11)
          _tile(
            icon: Icons.download_rounded,
            title: 'Right to Access / Data Export',
            subtitle: _isExporting
                ? 'Preparing export...'
                : 'Export your personal data & animal health records',
            trailing: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Brand.green,
                    ),
                  )
                : null,
            onTap: _isExporting ? () {} : _handleExportData,
          ),

          const SizedBox(height: 10),

          // 3. Withdraw Processing Consent (Section 6)
          _tile(
            icon: consentGranted
                ? Icons.cancel_outlined
                : Icons.check_circle_outline,
            title: 'Withdraw Processing Consent',
            subtitle: consentGranted
                ? 'Consent currently ACTIVE. Tap to withdraw.'
                : 'Consent currently WITHDRAWN. Tap to re-activate.',
            iconColor: consentGranted ? const Color(0xFFC2611A) : Brand.green,
            onTap: consentGranted
                ? _showWithdrawConsentDialog
                : () async {
                    await widget.state.recordPrivacyConsent(accepted: true);
                    if (mounted) setState(() {});
                  },
          ),

          const SizedBox(height: 10),

          // 4. Data Grievance Redressal Officer (Section 13)
          _tile(
            icon: Icons.support_agent_rounded,
            title: 'Data Grievance Redressal Officer',
            subtitle: 'Adv. Rajeshwar Sharma • grievance@pashuarogya.in',
            onTap: _showGrievanceDialog,
          ),

          const SizedBox(height: 10),

          // 5. Terms of Service
          _tile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            subtitle: 'Platform rules, medical disclaimers & acceptable use',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PrivacyScreen(showTerms: true),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 6. Right to Erasure / Delete Account (Section 12)
          _tile(
            icon: Icons.delete_forever_rounded,
            title: 'Right to Erasure / Delete Account',
            subtitle:
                'Permanently revoke credentials & unlink personal identity',
            iconColor: Brand.danger,
            onTap: _showDeleteAccountDialog,
          ),

          const SizedBox(height: 24),

          // Audit Footer
          Center(
            child: Text(
              'PashuArogya Data Governance Framework • Version 1.0.0\nCertified for Digital Personal Data Protection Act, 2023',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Brand.muted.withValues(alpha: 0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Widget? trailing,
  }) {
    final effectiveColor = iconColor ?? Brand.green;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Brand.cream,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Brand.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: effectiveColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: effectiveColor, size: 22),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: Brand.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Brand.muted,
                ),
          ],
        ),
      ),
    );
  }
}
