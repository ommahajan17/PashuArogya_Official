import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Model/app/brand.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _feedbackController = TextEditingController();

  final List<Map<String, String>> _faqs = [
    {
      'q': 'How does PashuArogya triage disease in cattle?',
      'a':
          'Health cases record visual media and symptoms on the server so verified veterinarians can review them and record diagnoses, prescriptions, and treatment plans. Automated AI inference runs only when the companion AI service is deployed.',
    },
    {
      'q': 'How does ordering from nearby Medical Stores work?',
      'a':
          'You can browse medicines and search nearby verified pharmacies via live location. Prescription-linked requests are submitted directly to the pharmacy.',
    },
    {
      'q': 'What should I do if Foot and Mouth Disease (FMD) breaks out nearby?',
      'a':
          'Immediately quarantine affected cattle, stop grazing in common pastures, disinfect sheds, and contact your local veterinary dispensary or dial toll-free 1962.',
    },
    {
      'q': 'How can I transfer an animal to a verified Goshala?',
      'a':
          'Open the Goshalas section, pick a verified shelter from the live directory, select a server-synced animal, and submit an intake request. The Goshala reviews, accepts, and completes ownership transfer.',
    },
    {
      'q': 'How are animal health records stored?',
      'a':
          'All authoritative animal profiles, transfers, health cases, passports, milk logs, and notifications are stored securely on the PashuArogya server so you never see stale or unconfirmed data.',
    },
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _callNumber(String title, String number) async {
    final clean = number.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: clean);
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open dialer for $title ($number).')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dialer unavailable on this device for $number.')),
        );
      }
    }
  }

  Future<void> _submitEmailInquiry() async {
    final text = _feedbackController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your question or feedback.')),
      );
      return;
    }
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@pashuarogya.in',
      queryParameters: {
        'subject': 'PashuArogya Support Request',
        'body': text,
      },
    );
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No email app found. Call 1962 / 1800-180-1551 or email support@pashuarogya.in.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not launch email app. Please email support@pashuarogya.in.',
            ),
          ),
        );
      }
    }
  }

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
          'Help & Support',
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
          Text(
            'Official Emergency Helplines (24/7)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          _buildHelplineCard(
            title: '1962 (National Animal Ambulance)',
            subtitle: 'Free Government Emergency Mobile Veterinary Units',
            badge: 'Toll-Free 24x7',
            badgeColor: Brand.danger,
            icon: Icons.emergency_rounded,
            onTap: () => _callNumber('National Animal Helpline', '1962'),
          ),
          const SizedBox(height: 10),
          _buildHelplineCard(
            title: '1800-180-1551 (Kisan Call Centre)',
            subtitle: 'Government of India Dairy & Animal Husbandry Advice',
            badge: 'Govt Portal',
            badgeColor: Brand.green,
            icon: Icons.support_agent_rounded,
            onTap: () => _callNumber('Kisan Call Centre', '1800-180-1551'),
          ),
          const SizedBox(height: 24),
          Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: _faqs.map((faq) {
                return ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  iconColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  collapsedIconColor: isDark ? const Color(0xFF94A3B8) : Brand.muted,
                  title: Text(
                    faq['q']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(
                        faq['a']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Send Inquiry via Email',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: headerColor),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Compose a support email to support@pashuarogya.in:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _feedbackController,
                  maxLines: 3,
                  style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                  decoration: InputDecoration(
                    hintText: 'Describe your issue or assistance request...',
                    hintStyle: TextStyle(color: isDark ? const Color(0xFF64748B) : Brand.muted),
                    filled: true,
                    fillColor: isDark ? Brand.darkSurface : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Brand.green, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _submitEmailInquiry,
                  icon: const Icon(Icons.email_outlined, size: 16),
                  label: const Text(
                    'Open Email App',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Brand.green : Brand.forest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelplineCard({
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: isDark ? 0.22 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: badgeColor, size: 20),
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
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: isDark ? 0.25 : 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: badgeColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.call_rounded, color: badgeColor, size: 18),
          ],
        ),
      ),
    );
  }
}
