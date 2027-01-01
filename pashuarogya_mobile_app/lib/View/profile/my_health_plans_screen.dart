import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_treatment_repository.dart';
import '../preventive/preventive_screen.dart';
import '../vet/find_vet_screen.dart';

class MyHealthPlansScreen extends StatelessWidget {
  const MyHealthPlansScreen({super.key});

  Future<Map<String, Object?>> _loadPreventiveRecords() async {
    final animals = AnimalsController().animals
        .where((a) => a.backendId != null && a.backendId!.isNotEmpty)
        .toList(growable: false);
    if (animals.isEmpty) {
      return const <String, Object?>{
        'vaccinations': <Object?>[],
        'dewormingRecords': <Object?>[],
        'preventiveTasks': <Object?>[],
      };
    }
    final repo = BackendTreatmentRepository();
    final results = await Future.wait(
      animals.map((a) => repo.getPreventiveRecords(a.backendId!)),
    );
    final vaccinations = <Object?>[];
    final dewormingRecords = <Object?>[];
    final preventiveTasks = <Object?>[];
    for (final res in results) {
      if (res['vaccinations'] is List) {
        vaccinations.addAll(res['vaccinations'] as List);
      }
      if (res['dewormingRecords'] is List) {
        dewormingRecords.addAll(res['dewormingRecords'] as List);
      }
      if (res['preventiveTasks'] is List) {
        preventiveTasks.addAll(res['preventiveTasks'] as List);
      }
    }
    return <String, Object?>{
      'vaccinations': vaccinations,
      'dewormingRecords': dewormingRecords,
      'preventiveTasks': preventiveTasks,
    };
  }

  @override
  Widget build(BuildContext context) {
    final animals = AnimalsController().animals;
    final totalAnimals = animals.length;
    final healthyCount = animals.where((a) => a.isHealthy).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Health Plans',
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
          // Herd Coverage Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0A4D34), Color(0xFF107C41)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Herd Preventive Status',
                        maxLines: 2,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Server-backed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '$healthyCount of $totalAnimals registered livestock in optimal clinical condition.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _buildStatPill(
                      'Total Herd: $totalAnimals',
                      Icons.pets_rounded,
                    ),
                    const SizedBox(width: 8),
                    _buildStatPill(
                      'Veterinarian records',
                      Icons.notification_important_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Text(
            'Active Disease Prevention Plans',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
          ),
          const SizedBox(height: 12),

          FutureBuilder<Map<String, Object?>>(
            future: _loadPreventiveRecords(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                final error = snapshot.error;
                final message = error is BackendApiException
                    ? error.message
                    : 'Preventive records could not be loaded.';
                return Text(
                  message,
                  style: TextStyle(
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                );
              }
              final data = snapshot.data ?? const <String, Object?>{};
              final vaccinations = data['vaccinations'];
              final deworming = data['dewormingRecords'];
              final rows = <Map<String, Object?>>[
                if (vaccinations is List)
                  ...vaccinations.whereType<Map>().map(
                    (row) => Map<String, Object?>.from(row),
                  ),
                if (deworming is List)
                  ...deworming.whereType<Map>().map(
                    (row) => Map<String, Object?>.from(row),
                  ),
              ];
              if (rows.isEmpty) {
                return Text(
                  'No veterinarian-authored preventive records are on file.',
                  style: TextStyle(
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                );
              }
              return Column(
                children: rows.map((row) {
                  final isVaccination = row.containsKey('vaccine');
                  final title = isVaccination
                      ? row['vaccine']?.toString() ?? 'Vaccination'
                      : row['product']?.toString() ?? 'Deworming';
                  final date = isVaccination
                      ? row['administered_at']?.toString()
                      : row['administered_at']?.toString();
                  final nextDue = row['next_due_date']?.toString();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildPlanCard(
                      isDark: isDark,
                      title: title,
                      marathiTitle: '',
                      season: nextDue == null
                          ? 'No next due date'
                          : 'Next due: $nextDue',
                      status: date == null
                          ? 'Server record'
                          : 'Administered: $date',
                      statusColor: Brand.green,
                      description:
                          row['notes']?.toString() ??
                          'Veterinarian-authored preventive record.',
                      icon: isVaccination
                          ? Icons.vaccines_rounded
                          : Icons.medication_rounded,
                      iconBg: const Color(0xFFDCFCE7),
                      iconColor: const Color(0xFF15803D),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),

          // Action Buttons
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PreventiveCareScreen()),
            ),
            icon: const Icon(Icons.calendar_month_rounded, size: 18),
            label: const Text('Open Full Vaccine Calendar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FindVetScreen()),
            ),
            icon: Icon(
              Icons.medical_services_rounded,
              size: 18,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
            label: Text(
              'Consult Veterinary Doctor for Plan',
              style: TextStyle(color: isDark ? Colors.white : Brand.forest),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required bool isDark,
    required String title,
    required String marathiTitle,
    required String season,
    required String status,
    required Color statusColor,
    required String description,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E3A2F) : iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: isDark ? const Color(0xFF86EFAC) : iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14.5,
                    color: isDark ? Colors.white : Brand.forest,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: isDark ? 0.25 : 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
                if (!AppLanguage.isEnglish) ...[
                  const SizedBox(height: 2),
                  Text(
                    marathiTitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? const Color(0xFF94A3B8) : Brand.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF475569),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cadence: $season',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF64748B)
                        : const Color(0xFF94A3B8),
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
