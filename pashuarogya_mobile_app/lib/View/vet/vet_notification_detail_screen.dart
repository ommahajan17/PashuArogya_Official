import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';

/// Notification details screen that doctors navigate to when clicking a notification
class VetNotificationDetailScreen extends StatelessWidget {
  const VetNotificationDetailScreen({
    required this.title,
    required this.desc,
    required this.time,
    required this.color,
    required this.animalName,
    required this.animalTag,
    required this.farmerName,
    required this.farmerPhone,
    required this.village,
    required this.clinicalDetails,
    required this.aiAdvice,
    required this.primaryActionLabel,
    this.initialConsultationTab = 0,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    super.key,
  });

  final String title;
  final String desc;
  final String time;
  final Color color;
  final String animalName;
  final String animalTag;
  final String farmerName;
  final String farmerPhone;
  final String village;
  final String clinicalDetails;
  final String aiAdvice;
  final String primaryActionLabel;
  final int initialConsultationTab;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          AppLanguage.t('Clinical Notification'),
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
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Alert Header Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.4 : 0.25),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppLanguage.t('Active Alert'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Brand.darkText : Brand.ink,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Animal & Owner Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLanguage.t('Patient & Livestock Information'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Brand.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.pets_rounded, color: Brand.green, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            animalName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Ear Tag: $animalTag',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner / Farmer',
                      style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      farmerName,
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      village,
                      style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              final loc = FarmerLocationDirectory.resolve(
                                farmerName: farmerName,
                                village: village,
                                phone: farmerPhone,
                                animalSummary: '$animalName • Tag: $animalTag',
                                accentColor: color,
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FarmerLocationMapScreen(location: loc),
                                ),
                              );
                            },
                            icon: const Icon(Icons.directions_rounded, size: 16, color: Brand.green),
                            label: Text(
                              AppLanguage.t('Directions'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark ? Colors.white : Brand.forest,
                              side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Calling farmer $farmerName ($farmerPhone)...'),
                                  backgroundColor: Brand.forest,
                                ),
                              );
                            },
                            icon: const Icon(Icons.phone_rounded, size: 16, color: Brand.green),
                            label: Text(
                              AppLanguage.t('Call Farmer'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark ? Colors.white : Brand.forest,
                              side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Clinical Symptoms & Observations Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.medical_information_rounded, size: 18, color: Brand.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Reported Symptoms & Vitals',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  clinicalDetails,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Brand.darkText : Brand.ink,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. AI Diagnostic Intelligence & Triage Advice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.pale,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, size: 18, color: Brand.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI Diagnostic Intelligence & Protocol',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  aiAdvice,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Colors.white : Brand.forest,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 5. Direct Action Buttons
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConsultationScreen(
                    doctorName: 'Dr. Priya Sharma',
                    animalName: animalName,
                    animalId: animalTag,
                    initialTab: initialConsultationTab,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.videocam_rounded, size: 18),
            label: Text(
              primaryActionLabel,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color == Colors.redAccent ? const Color(0xFFE11D48) : Brand.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
          ),
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context); // Close detail screen
                onSecondaryAction?.call(); // Navigate to Cases / Schedule tab
              },
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(
                secondaryActionLabel!,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? Colors.white : Brand.forest,
                side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
}
