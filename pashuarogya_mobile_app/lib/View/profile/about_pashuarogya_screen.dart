import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';

class AboutPashuArogyaScreen extends StatelessWidget {
  const AboutPashuArogyaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerColor = isDark ? const Color(0xFF86EFAC) : Brand.forest;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Brand.forest),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'About PashuArogya',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          // Brand Logo Header
          Center(
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? const Color(0xFF86EFAC).withValues(alpha: 0.4) : Brand.green.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/pashuarogya_logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.pets_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'PashuArogya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Digital Veterinary Health & Livestock Welfare Ecosystem',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : Brand.muted),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E3A2F) : Brand.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Version 1.0.0 (Build 1)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Mission Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Our Mission for Indian Farmers',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: headerColor),
                ),
                const SizedBox(height: 6),
                Text(
                  'PashuArogya empowers smallholder dairy farmers and cattle owners across India with AI-powered disease triage, digital livestock health passports, verified medicine marketplace access, and 24/7 tele-veterinary consultations.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Compliance & Clinical Integrity
          Text(
            'Standards & Regulatory Compliance',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),

          _buildComplianceTile(
            isDark: isDark,
            icon: Icons.verified_user_rounded,
            title: 'DPDP Act 2023 Certified',
            subtitle: 'Statutory compliance under India Digital Personal Data Protection Act 2023.',
          ),
          const SizedBox(height: 8),

          _buildComplianceTile(
            isDark: isDark,
            icon: Icons.health_and_safety_rounded,
            title: 'Veterinary Clinical Standards',
            subtitle: 'Diagnostic triage aligned with Animal Husbandry & Dairying protocol.',
          ),
          const SizedBox(height: 8),

          _buildComplianceTile(
            isDark: isDark,
            icon: Icons.cloud_done_rounded,
            title: 'Cloud-Backed Health Records',
            subtitle: 'Synchronized with your encrypted PashuArogya account when online.',
          ),
          const SizedBox(height: 24),

          // Footer
          Center(
            child: Text(
              '© 2026 PashuArogya Technologies India Pvt. Ltd.\nDedicated to the welfare of farmers and livestock.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? const Color(0xFF64748B) : Colors.grey.shade500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplianceTile({
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
