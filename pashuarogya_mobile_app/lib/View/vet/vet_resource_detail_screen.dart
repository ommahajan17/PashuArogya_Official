import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_knowledge_item.dart';
import '../../Services/prescription_storage_service.dart';
import 'vet_clinical_video_player.dart';

/// Comprehensive Veterinary Resource Detail Screen
/// Displays clinical overview, playable video with audio, detailed symptoms,
/// prescription treatment protocols, and prevention/vaccination guidelines.
class VetResourceDetailScreen extends StatelessWidget {
  const VetResourceDetailScreen({
    required this.item,
    this.isDark = false,
    super.key,
  });

  final VetKnowledgeItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final isDark = this.isDark || Brand.isDark(context);
    final bgColor = isDark ? Brand.darkBg : Brand.cream;
    final cardColor = isDark ? Brand.darkCard : Colors.white;
    final borderColor = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: titleColor,
          ),
        ),
        backgroundColor: bgColor,
        elevation: 0,
        leading: BackButton(color: titleColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share Protocol with Farmer',
            onPressed: () {
              final summary = '''
PashuArogya Clinical Protocol: ${item.title}
Pathogen: ${item.pathogen}
Key Symptoms:
${item.symptoms.take(3).map((s) => '• $s').join('\n')}
Immediate Advice: Consult registered veterinary doctor immediately. Isolate affected animals.
''';
              Clipboard.setData(ClipboardData(text: summary));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Disease protocol summary copied to clipboard!'),
                  backgroundColor: Brand.forest,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Download Clinical Guide (PDF)',
            onPressed: () async {
              final safeTitle = item.title.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
              final body = [
                if (item.govtAuthority != null) 'Authority: ${item.govtAuthority}',
                if (item.circularNumber != null) 'Circular: ${item.circularNumber}',
                'Species: ${item.species}',
                'Pathogen: ${item.pathogen}',
                'Treatment: ${item.treatment.map((t) => '${t.medication} (${t.dosage})').join('; ')}',
                'Prevention: ${item.prevention.join(' | ')}',
                if (item.quarantineAndReporting.isNotEmpty)
                  'Quarantine & Reporting: ${item.quarantineAndReporting.join(' | ')}',
                'Statutory: ${item.statutoryGuidelines}',
              ].join('\n');
              final saved = await PrescriptionStorageService.instance
                  .saveChatDocumentToDevice(
                fileName: 'PashuArogya_Guideline_$safeTitle.pdf',
                doctorName: item.govtAuthority ?? 'PashuArogya Clinical Knowledge Base',
                caption: body,
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Saved ${saved.fileName} to ${saved.folderLabel}',
                  ),
                  backgroundColor: Brand.forest,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
        children: [
          // 0. Official Government New-Disease Guideline Banner (when applicable)
          if (item.govtAuthority != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF166534)
                      : Brand.green.withValues(alpha: 0.4),
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.account_balance_rounded,
                        size: 19,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.govtAuthority!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.circularNumber != null || item.issuedDate != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (item.circularNumber != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark ? Brand.darkCard : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Circular: ${item.circularNumber}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                              ),
                            ),
                          ),
                        if (item.issuedDate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Brand.green.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.issuedDate!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          // 1. Playable Clinical Video Player with Audio
          VetClinicalVideoPlayer(
            videoAssetPath: item.videoAssetPath,
            videoNetworkUrl: item.videoNetworkUrl,
            videoTitle: item.videoTitle,
            videoDescription: item.videoDescription,
            isDark: isDark,
          ),

          // 2. High-level Metadata Chips (Species, Pathogen, Severity)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Brand.forest.withValues(alpha: isDark ? 0.3 : 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.category.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.severity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: item.severity.contains('Alert') || item.severity.contains('Emergency')
                              ? Colors.redAccent
                              : Brand.green,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildMetaRow('Target Host Species', item.species, isDark),
                _buildMetaRow('Etiology / Pathogen', item.pathogen, isDark),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. Clinical Symptoms Section
          _buildSectionHeader(
            icon: Icons.checklist_rounded,
            title: 'Clinical Symptoms & Triage Signs',
            color: Brand.forest,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...item.symptoms.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                color: isDark ? Brand.darkText : Brand.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(height: 16),
                Text(
                  'Differential Diagnosis & Testing:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white70 : Brand.forest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.diagnosis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    fontStyle: FontStyle.italic,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 4. Clinical Treatment Protocol
          _buildSectionHeader(
            icon: Icons.medical_services_rounded,
            title: 'Veterinary Treatment Protocol (Rx)',
            color: const Color(0xFF2563EB),
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          ...item.treatment.map((t) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            t.drugClass,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            t.route,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.medication,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dosage: ${t.dosage}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Brand.darkText : Brand.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Note: ${t.notes}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 14),

          // 5. Prevention & Vaccination Guidelines
          _buildSectionHeader(
            icon: Icons.shield_rounded,
            title: 'Prevention, Vaccination & Biosafety',
            color: Brand.green,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: item.prevention
                  .map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: Brand.green,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                p,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: isDark ? Brand.darkText : Brand.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 18),

          // 5b. Mandatory Quarantine & Govt Reporting Directives (when present)
          if (item.quarantineAndReporting.isNotEmpty) ...[
            _buildSectionHeader(
              icon: Icons.policy_rounded,
              title: AppLanguage.t('Mandatory Quarantine & Reporting'),
              color: const Color(0xFFDC2626),
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF7F1D1D)
                      : const Color(0xFFFECACA),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: item.quarantineAndReporting
                    .map(
                      (rule) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.report_gmailerrorred_rounded,
                              size: 16,
                              color: Color(0xFFDC2626),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                rule,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Brand.darkText : Brand.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 18),
          ],

          // 6. Statutory Compliance & Regulations
          _buildSectionHeader(
            icon: Icons.gavel_rounded,
            title: 'Statutory Directives & VCI Regulations',
            color: const Color(0xFFD97706),
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              item.statutoryGuidelines,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: isDark ? Brand.darkText : Brand.ink,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Prescribe Protocol Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Treatment protocol for ${item.title} loaded into digital prescription workflow.'),
                    backgroundColor: Brand.forest,
                  ),
                );
              },
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: const Text('Prescribe This Protocol to Patient', style: TextStyle(fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.forest,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetaRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isDark ? Brand.darkText : Brand.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

