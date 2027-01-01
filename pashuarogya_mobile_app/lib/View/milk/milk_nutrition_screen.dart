import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_livestock_repository.dart';

/// Clinical Diet Prescription model customized by a Veterinary Doctor
class CustomizedDietPlan {
  final String animalId;
  final String doctorName;
  final String? doctorRegNo;
  final String date;
  final double greenFodderKg;
  final double dryFodderKg;
  final double concentrateKg;
  final int mineralMixtureGm;
  final String? supplements;
  final String? clinicalNotes;
  final bool isCustomizedByDoctor;

  const CustomizedDietPlan({
    required this.animalId,
    required this.doctorName,
    this.doctorRegNo,
    required this.date,
    required this.greenFodderKg,
    required this.dryFodderKg,
    required this.concentrateKg,
    required this.mineralMixtureGm,
    this.supplements,
    this.clinicalNotes,
    this.isCustomizedByDoctor = true,
  });
}

class MilkLogEntry {
  final String animalId;
  final String date;
  final double morningLiters;
  final double eveningLiters;
  final double totalLiters;
  final double? fatPercentage;
  final DateTime? recordDate;

  const MilkLogEntry({
    required this.animalId,
    required this.date,
    required this.morningLiters,
    required this.eveningLiters,
    required this.totalLiters,
    this.fatPercentage,
    this.recordDate,
  });
}

class MilkNutritionScreen extends StatefulWidget {
  final String? initialAnimalId;
  final bool isDoctorMode;

  const MilkNutritionScreen({
    super.key,
    this.initialAnimalId,
    this.isDoctorMode = false,
  });

  @override
  State<MilkNutritionScreen> createState() => _MilkNutritionScreenState();
}

class _MilkNutritionScreenState extends State<MilkNutritionScreen> {
  int _tabIndex = 0; // 0 = Milk Record, 1 = Nutrition & Diet
  final _animalsController = AnimalsController();
  final _livestockRepository = BackendLivestockRepository();
  String? _selectedAnimalId;

  // Milk form controllers
  final _morningController = TextEditingController();
  final _eveningController = TextEditingController();
  final _fatController = TextEditingController(text: '4.2');
  final _snfController = TextEditingController(text: '8.5');
  double _total = 0.0;

  // Saved diet prescriptions per animal (animalId -> CustomizedDietPlan)
  final Map<String, CustomizedDietPlan> _customDietPlans = {};

  // Recent milk logs per animal (animalId -> list of MilkLogEntry)
  final Map<String, List<MilkLogEntry>> _animalMilkLogs = {};
  bool _isLoadingProduction = false;
  bool _isSavingMilk = false;
  bool _isSavingDiet = false;
  String? _productionError;

  String get _currentDateFormatted {
    final now = DateTime.now();
    const months = [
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
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  List<double> _weeklyYields = List<double>.filled(7, 0.0);
  List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool get isDoctor =>
      widget.isDoctorMode ||
      AppState.isVeterinarian ||
      AppState.instance.role == UserRole.veterinarian;

  Animal? get _selectedAnimal {
    if (_animalsController.animals.isEmpty) return null;
    if (_selectedAnimalId == null) return null;
    return _animalsController.animals.firstWhere(
      (a) => a.id == _selectedAnimalId,
      orElse: () => _animalsController.animals.first,
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.initialAnimalId != null &&
        _animalsController.animals.any((a) => a.id == widget.initialAnimalId)) {
      _selectedAnimalId = widget.initialAnimalId;
    } else {
      _selectedAnimalId = null;
    }

    _recalc();
    _morningController.addListener(_recalc);
    _eveningController.addListener(_recalc);

    if (_selectedAnimalId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadServerRecords(_selectedAnimalId!);
      });
    }
  }

  Future<bool> _saveCustomDietPlan(CustomizedDietPlan plan) async {
    if (_isSavingDiet) return false;
    final animal = _animalsController.animals
        .where((a) => a.id == plan.animalId || a.backendId == plan.animalId)
        .firstOrNull;
    final backendId = animal?.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This animal is not yet synced with the server. Reload animals and try again.',
            ),
          ),
        );
      }
      return false;
    }
    setState(() => _isSavingDiet = true);
    try {
      final saved = await _livestockRepository.saveDietPrescription(
        animalId: backendId,
        prescribedDate: _dateOnly(DateTime.now()),
        greenFodderKg: plan.greenFodderKg,
        dryFodderKg: plan.dryFodderKg,
        concentrateKg: plan.concentrateKg,
        mineralMixtureGm: plan.mineralMixtureGm,
        supplements: plan.supplements,
        clinicalNotes: plan.clinicalNotes,
      );
      final serverPlan = _dietPlanFromMap(plan.animalId, saved);
      if (mounted) {
        setState(() => _customDietPlans[plan.animalId] = serverPlan);
      }
      return true;
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
      return false;
    } finally {
      if (mounted) setState(() => _isSavingDiet = false);
    }
  }

  Future<void> _loadServerRecords(String animalId) async {
    final animal = _animalsController.animals
        .where((a) => a.id == animalId || a.backendId == animalId)
        .firstOrNull;
    final backendId = animal?.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _isLoadingProduction = false;
          _productionError =
              'This animal is missing a server ID. Refresh your animal list to load records.';
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _isLoadingProduction = true;
        _productionError = null;
      });
    }

    try {
      final production = await _livestockRepository.getProduction(backendId);
      final diet = await _livestockRepository.getLatestDietPrescription(
        backendId,
      );
      final rawMilkRecords = production['milkRecords'];
      final entries = rawMilkRecords is List
          ? rawMilkRecords
                .whereType<Map>()
                .map((row) => _milkEntryFromMap(animalId, row))
                .toList()
          : <MilkLogEntry>[];

      if (mounted) {
        setState(() {
          _animalMilkLogs[animalId] = entries;
          if (diet == null) {
            _customDietPlans.remove(animalId);
          } else {
            _customDietPlans[animalId] = _dietPlanFromMap(animalId, diet);
          }
          _updateWeeklyYields(entries);
        });
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() => _productionError = error.message);
      }
    } finally {
      if (mounted) setState(() => _isLoadingProduction = false);
    }
  }

  MilkLogEntry _milkEntryFromMap(String animalId, Map<dynamic, dynamic> row) {
    final recordDate = DateTime.tryParse(row['record_date']?.toString() ?? '');
    final morning = (row['morning_quantity'] as num?)?.toDouble() ?? 0.0;
    final evening = (row['evening_quantity'] as num?)?.toDouble() ?? 0.0;
    final total =
        (row['total_quantity'] as num?)?.toDouble() ?? morning + evening;
    return MilkLogEntry(
      animalId: animalId,
      date: recordDate == null ? 'Recorded' : _formatDate(recordDate),
      morningLiters: morning,
      eveningLiters: evening,
      totalLiters: total,
      fatPercentage: (row['fat_percentage'] as num?)?.toDouble(),
      recordDate: recordDate,
    );
  }

  CustomizedDietPlan _dietPlanFromMap(
    String animalId,
    Map<String, Object?> row,
  ) {
    final prescribedDate = DateTime.tryParse(
      row['prescribed_date']?.toString() ?? '',
    );
    return CustomizedDietPlan(
      animalId: animalId,
      doctorName: row['doctor_name']?.toString() ?? 'Veterinarian',
      doctorRegNo: row['registration_number']?.toString(),
      date: prescribedDate == null ? 'Recorded' : _formatDate(prescribedDate),
      greenFodderKg: (row['green_fodder_kg'] as num?)?.toDouble() ?? 0.0,
      dryFodderKg: (row['dry_fodder_kg'] as num?)?.toDouble() ?? 0.0,
      concentrateKg: (row['concentrate_kg'] as num?)?.toDouble() ?? 0.0,
      mineralMixtureGm: (row['mineral_mixture_gm'] as num?)?.toInt() ?? 0,
      supplements: row['supplements']?.toString(),
      clinicalNotes: row['clinical_notes']?.toString(),
      isCustomizedByDoctor: true,
    );
  }

  void _updateWeeklyYields(List<MilkLogEntry> entries) {
    final now = DateTime.now();
    final dates = List<DateTime>.generate(
      7,
      (index) => DateTime(now.year, now.month, now.day - (6 - index)),
    );
    _weeklyYields = dates
        .map(
          (date) => entries
              .where(
                (entry) =>
                    entry.recordDate != null &&
                    entry.recordDate!.year == date.year &&
                    entry.recordDate!.month == date.month &&
                    entry.recordDate!.day == date.day,
              )
              .fold<double>(0.0, (total, entry) => total + entry.totalLiters),
        )
        .toList();
    _days = dates.map((date) => _dayName(date.weekday)).toList();
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String _formatDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _dayName(int weekday) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];

  void _recalc() {
    final m = double.tryParse(_morningController.text) ?? 0.0;
    final e = double.tryParse(_eveningController.text) ?? 0.0;
    setState(() => _total = m + e);
  }

  @override
  void dispose() {
    _morningController.dispose();
    _eveningController.dispose();
    _fatController.dispose();
    _snfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedAnimal = _selectedAnimal;
    final isDark = Brand.isDark(context);

    return PopScope(
      canPop: _selectedAnimalId == null || widget.initialAnimalId != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() => _selectedAnimalId = null);
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
            onPressed: () {
              if (_selectedAnimalId != null && widget.initialAnimalId == null) {
                setState(() => _selectedAnimalId = null);
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            selectedAnimal != null
                ? '${selectedAnimal.name} • Milk & Diet'
                : 'Milk & Nutrition',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Brand.forest,
              fontSize: 18,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
        ),
        body: selectedAnimal == null
            ? _buildAnimalsGrid(isDark)
            : _buildAnimalDetailView(selectedAnimal, isDark),
      ),
    );
  }

  // -------------------------------------------------------------
  // 1. FIRST VIEW: 2 ANIMALS HORIZONTALLY, ARRANGED VERTICALLY IN GRID
  // -------------------------------------------------------------
  Widget _buildAnimalsGrid(bool isDark) {
    final animals = _animalsController.animals;
    if (animals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pets_rounded,
                size: 48,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
              const SizedBox(height: 12),
              Text(
                'No animals registered yet.\nPlease add cattle in Animal Manager.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  AppLanguage.tr(
                    en: 'Add Animal',
                    mr: 'जनावर जोडा',
                    hi: 'पशु जोड़ें',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      children: [
        // Top Information Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Brand.forest, Brand.green],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Brand.forest.withValues(alpha: isDark ? 0.3 : 0.18),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.pets_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLanguage.tr(
                        en: 'Select Animal:',
                        mr: 'जनावराची निवड:',
                        hi: 'पशु चुनें:',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${animals.length} Cattle Available • Click to view Milk & Diet',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 2 Animals in Horizontal, Arranged Vertically
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: animals.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (ctx, index) {
            final animal = animals[index];
            final isCow =
                animal.species.toLowerCase().contains('cow') ||
                animal.species.toLowerCase().contains('गाय');
            return _buildAnimalGridCard(animal, isCow, isDark);
          },
        ),
      ],
    );
  }

  Widget _buildAnimalGridCard(Animal animal, bool isCow, bool isDark) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedAnimalId = animal.id;
        });
        _loadServerRecords(animal.id);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Brand.darkBorder : Brand.border,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Row: Species Avatar & Species Tag
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 140,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkPale : Brand.pale,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isCow
                            ? Icons.agriculture_rounded
                            : Icons.water_drop_rounded,
                        size: 18,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkSurface : Brand.cream,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        animal.species,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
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
            ),

            // Middle: Name, Breed, and Ear Tag ID
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  animal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  animal.breed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFE2E8F0) : Brand.ink,
                  ),
                ),
                Text(
                  animal.tagNumber ?? animal.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
            ),

            // Milk Yield Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkSurface : Brand.pale,
                borderRadius: BorderRadius.circular(10),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.water_drop_rounded,
                      size: 12,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      animal.dailyMilk > 0
                          ? '${animal.dailyMilk.toStringAsFixed(1)} L/day'
                          : 'No yield recorded',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // CTA Button Cue
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF16834B) : Brand.forest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Record & Diet',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // 2. DETAIL VIEW: SHOWN ONLY AFTER CLICKING AN ANIMAL
  // -------------------------------------------------------------
  Widget _buildAnimalDetailView(Animal animal, bool isDark) {
    final isCow =
        animal.species.toLowerCase().contains('cow') ||
        animal.species.toLowerCase().contains('गाय');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      children: [
        // Top Switch Cattle Card
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Brand.cream,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.forest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCow ? Icons.agriculture_rounded : Icons.water_drop_rounded,
                  size: 15,
                  color: isDark ? const Color(0xFF86EFAC) : Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    Text(
                      '${animal.breed} • ${animal.tagNumber ?? animal.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              OutlinedButton.icon(
                onPressed: () => setState(() => _selectedAnimalId = null),
                icon: const Icon(Icons.arrow_back_rounded, size: 14),
                label: Text(
                  AppLanguage.tr(
                    en: 'Change Animal',
                    mr: 'Change Animal\n(दुसरे जनावर)',
                    hi: 'पशु\nबदलें',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark
                      ? const Color(0xFF86EFAC)
                      : Brand.forest,
                  side: BorderSide(
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    width: 1.2,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_isLoadingProduction)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(),
          ),
        if (_productionError != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF3B1D1D) : const Color(0xFFFFF1F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF7F1D1D)
                    : const Color(0xFFFECACA),
              ),
            ),
            child: Text(
              _productionError!,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFFECACA)
                    : const Color(0xFF991B1B),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

        // Segmented Toggle: Milk Record vs Nutrition & Diet
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkSurface : Brand.cream,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tabIndex = 0),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 4,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _tabIndex == 0 ? Brand.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            size: 16,
                            color: _tabIndex == 0
                                ? Colors.white
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Milk Record',
                            style: TextStyle(
                              color: _tabIndex == 0
                                  ? Colors.white
                                  : (isDark ? Brand.darkMuted : Brand.muted),
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tabIndex = 1),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 4,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _tabIndex == 1 ? Brand.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.restaurant_rounded,
                            size: 16,
                            color: _tabIndex == 1
                                ? Colors.white
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Nutrition & Diet',
                            style: TextStyle(
                              color: _tabIndex == 1
                                  ? Colors.white
                                  : (isDark ? Brand.darkMuted : Brand.muted),
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Tab Content
        if (_tabIndex == 0)
          _buildMilkTab(animal, isDark)
        else
          _buildNutritionTab(animal, isDark),
      ],
    );
  }

  // -------------------------------------------------------------
  // 2. TAB 1: MILK RECORD FOR SELECTED ANIMAL
  // -------------------------------------------------------------
  Widget _buildMilkTab(Animal animal, bool isDark) {
    final recentLogs = _animalMilkLogs[animal.id] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Daily Milk Record Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Brand.cream,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Milk Record: ${animal.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Text(
                          '${animal.breed} • ${animal.tagNumber ?? animal.id}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark ? Brand.darkBorder : Brand.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: Brand.green,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _currentDateFormatted,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Morning & Evening Input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _morningController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Morning (Liters)',
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                        prefixIcon: const Icon(
                          Icons.wb_sunny_rounded,
                          color: Color(0xFFF59E0B),
                          size: 18,
                        ),
                        fillColor: isDark ? Brand.darkSurface : Colors.white,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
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
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _eveningController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Evening (Liters)',
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                        prefixIcon: const Icon(
                          Icons.nightlight_round,
                          color: Color(0xFF6366F1),
                          size: 18,
                        ),
                        fillColor: isDark ? Brand.darkSurface : Colors.white,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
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
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Fat and SNF Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fatController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                      decoration: InputDecoration(
                        labelText: AppLanguage.tr(
                          en: 'Fat %',
                          mr: 'Fat % (स्निग्धांश)',
                        ),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                        prefixIcon: const Icon(
                          Icons.opacity_rounded,
                          color: Brand.green,
                          size: 16,
                        ),
                        fillColor: isDark ? Brand.darkSurface : Colors.white,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _snfController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                      decoration: InputDecoration(
                        labelText: AppLanguage.tr(
                          en: 'SNF %',
                          mr: 'SNF % (एस.एन.एफ)',
                        ),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                        prefixIcon: const Icon(
                          Icons.science_rounded,
                          color: Color(0xFF0D9488),
                          size: 16,
                        ),
                        fillColor: isDark ? Brand.darkSurface : Colors.white,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Total Yield Highlight
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkSurface : Brand.pale,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total Daily Yield',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${_total.toStringAsFixed(1)} Liters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              ElevatedButton(
                onPressed: _isSavingMilk
                    ? null
                    : () async {
                        final morning =
                            double.tryParse(_morningController.text.trim()) ??
                            0.0;
                        final evening =
                            double.tryParse(_eveningController.text.trim()) ??
                            0.0;
                        final fat =
                            double.tryParse(_fatController.text.trim()) ?? 4.0;
                        final snf =
                            double.tryParse(_snfController.text.trim()) ?? 8.5;
                        if (morning == 0.0 && evening == 0.0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please enter milk quantity for morning or evening',
                              ),
                            ),
                          );
                          return;
                        }
                        if (fat < 0 || fat > 100 || snf < 0 || snf > 100) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Fat and SNF percentages must be between 0 and 100',
                              ),
                            ),
                          );
                          return;
                        }

                        final backendAnimalId = animal.backendId;
                        if (backendAnimalId == null ||
                            backendAnimalId.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'This animal is not yet synced with the server. Please refresh and try again.',
                              ),
                            ),
                          );
                          return;
                        }
                        setState(() => _isSavingMilk = true);
                        try {
                          final saved = await _livestockRepository.saveMilk(
                            animalId: backendAnimalId,
                            recordDate: _dateOnly(DateTime.now()),
                            morningQuantity: morning,
                            eveningQuantity: evening,
                            fatPercentage: fat,
                            snfPercentage: snf,
                          );
                          final newEntry = _milkEntryFromMap(animal.id, saved);
                          if (!mounted) return;
                          setState(() {
                            final logs = _animalMilkLogs.putIfAbsent(
                              animal.id,
                              () => [],
                            );
                            logs.removeWhere(
                              (entry) =>
                                  entry.recordDate != null &&
                                  newEntry.recordDate != null &&
                                  entry.recordDate!.year ==
                                      newEntry.recordDate!.year &&
                                  entry.recordDate!.month ==
                                      newEntry.recordDate!.month &&
                                  entry.recordDate!.day ==
                                      newEntry.recordDate!.day,
                            );
                            logs.insert(0, newEntry);
                            _updateWeeklyYields(logs);
                            _morningController.clear();
                            _eveningController.clear();
                            _total = 0.0;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Brand.forest,
                              content: Row(
                                children: [
                                  const Icon(
                                    Icons.cloud_done_rounded,
                                    color: Brand.amber,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Milk record of ${newEntry.totalLiters.toStringAsFixed(1)}L saved for ${animal.name}!',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        } on BackendApiException catch (error) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.message)),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => _isSavingMilk = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
                child: Text(
                  AppLanguage.tr(
                    en: 'Save Record',
                    mr: 'नोंद साठवा',
                    hi: 'रिकॉर्ड सेव करें',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Milk Trend Chart Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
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
                  Expanded(
                    child: Text(
                      '7-Day Yield Trend: ${animal.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    animal.dailyMilk > 0
                        ? 'Avg: ${animal.dailyMilk.toStringAsFixed(1)} L/day'
                        : 'No server yield',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Bar Chart
              SizedBox(
                height: 148,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_weeklyYields.length, (i) {
                    final yieldVal = _weeklyYields[i];
                    final normalizedHeight = ((yieldVal / 14.0) * 85).clamp(
                      16.0,
                      90.0,
                    );
                    final isToday = i == _weeklyYields.length - 1;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${yieldVal.toStringAsFixed(0)}L',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isToday
                                ? (isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.green)
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 24,
                          height: normalizedHeight,
                          decoration: BoxDecoration(
                            color: isToday
                                ? Brand.green
                                : (isDark ? Brand.darkPale : Brand.pale),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isToday
                                  ? (isDark
                                        ? const Color(0xFF86EFAC)
                                        : Brand.forest)
                                  : (isDark ? Brand.darkBorder : Brand.border),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _days[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isToday
                                ? FontWeight.w900
                                : FontWeight.w600,
                            color: isToday
                                ? (isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.forest)
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Recent Milk Yield History
        if (recentLogs.isNotEmpty) ...[
          Text(
            AppLanguage.tr(
              en: 'Recent Yield History',
              mr: 'मागील नोंदी (Recent Yield History)',
              hi: 'हाल का दूध रिकॉर्ड',
            ),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          const SizedBox(height: 10),
          ...recentLogs.map(
            (log) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.date,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Text(
                          'Morning: ${log.morningLiters.toStringAsFixed(1)}L • Evening: ${log.eveningLiters.toStringAsFixed(1)}L',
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
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${log.totalLiters.toStringAsFixed(1)} Liters',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                      if (log.fatPercentage != null)
                        Text(
                          'Fat: ${log.fatPercentage!.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // -------------------------------------------------------------
  // 3. TAB 2: NUTRITION & DIET FOR SELECTED ANIMAL (WITH VET CUSTOMIZATION)
  // -------------------------------------------------------------
  Widget _buildNutritionTab(Animal animal, bool isDark) {
    final dietPlan = _customDietPlans[animal.id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Animal Overview & Production Target Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Brand.forest, Color(0xFF0F766E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Brand.forest.withValues(alpha: isDark ? 0.3 : 0.15),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diet Plan for ${animal.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${animal.species} • ${animal.breed} • ${animal.lactationStage}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        animal.dailyMilk > 0
                            ? '🥛 Target: ${animal.dailyMilk.toStringAsFixed(1)} L/day'
                            : '🥛 No server yield target',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                dietPlan == null
                    ? 'No veterinarian-authored diet prescription is on file.'
                    : 'Veterinarian-authored clinical ration loaded from the service.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Doctor Prescription Verification Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkSurface : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Brand.darkBorder : const Color(0xFFBFDBFE),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF2563EB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  dietPlan == null
                      ? Icons.person_off_rounded
                      : Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dietPlan?.doctorName ?? 'No veterinarian prescription',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                        color: isDark ? Colors.white : const Color(0xFF1E3A8A),
                      ),
                    ),
                    Text(
                      dietPlan == null
                          ? 'Server record required'
                          : 'Registration: ${dietPlan.doctorRegNo ?? "Not provided"} • Prescribed: ${dietPlan.date}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isDark
                            ? const Color(0xFF93C5FD)
                            : const Color(0xFF3B82F6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  dietPlan == null ? 'Not prescribed' : 'Verified',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFF1D4ED8),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Fodder & Feed Breakdown Cards
        _buildDietItemCard(
          title: AppLanguage.tr(
            en: 'Green Fodder',
            mr: 'हिरवा चारा (Green Fodder)',
            hi: 'हरा चारा',
          ),
          sub: 'Napier grass, Hybrid Bajra, Maize, or Lucerne for optimal crude protein and ruminal moisture.',
          qty: dietPlan == null
              ? '—'
              : '${dietPlan.greenFodderKg.toStringAsFixed(0)} kg/day',
          icon: Icons.grass_rounded,
          color: Brand.green,
          isDark: isDark,
        ),

        const SizedBox(height: 10),

        _buildDietItemCard(
          title: AppLanguage.tr(
            en: 'Dry Roughage',
            mr: 'सुका चारा (Dry Roughage)',
            hi: 'सूखा चारा',
          ),
          sub: AppLanguage.tr(
            en: 'Wheat straw, Kadba, or clean Paddy straw to maintain rumen pH and stimulate rumination.',
            mr: 'Wheat straw (भुसा), Kadba, or clean Paddy straw to maintain rumen pH and stimulate rumination.',
          ),
          qty: dietPlan == null
              ? '—'
              : '${dietPlan.dryFodderKg.toStringAsFixed(0)} kg/day',
          icon: Icons.agriculture_rounded,
          color: const Color(0xFFD97706),
          isDark: isDark,
        ),

        const SizedBox(height: 10),

        _buildDietItemCard(
          title: AppLanguage.tr(
            en: 'Compound Cattle Feed / Concentrate',
            mr: 'पशुखाद्य व सरकी पेंड (Concentrate)',
            hi: 'पशु आहार / दाना',
          ),
          sub: AppLanguage.tr(
            en: 'Balanced pellet feed + Cottonseed cake: 1.5 kg maintenance base + 400g per liter milk.',
            mr: 'Balanced pellet feed + Cottonseed cake (सरकी पेंड): 1.5 kg maintenance base + 400g per liter milk.',
          ),
          qty: dietPlan == null
              ? '—'
              : '${dietPlan.concentrateKg.toStringAsFixed(1)} kg/day',
          icon: Icons.grain_rounded,
          color: const Color(0xFF854D0E),
          isDark: isDark,
        ),

        const SizedBox(height: 10),

        _buildDietItemCard(
          title: AppLanguage.tr(
            en: 'Chelated Mineral Mixture',
            mr: 'खनिज मिश्रण (Mineral Mixture)',
            hi: 'खनिज मिश्रण',
          ),
          sub: 'Essential trace minerals (Copper, Zinc, Cobalt, Selenium) to ensure continuous fertility and udder immunity.',
          qty: dietPlan == null ? '—' : '${dietPlan.mineralMixtureGm} gm/day',
          icon: Icons.science_rounded,
          color: const Color(0xFF0284C7),
          isDark: isDark,
        ),

        const SizedBox(height: 10),

        _buildDietItemCard(
          title: AppLanguage.tr(
            en: 'Water & Special Supplements',
            mr: 'पाणी व औषधी पूरक (Water & Supplements)',
            hi: 'पानी व विशेष पूरक',
          ),
          sub:
              dietPlan?.supplements ??
              'No veterinarian supplement instructions on file.',
          qty: '60–80 L/day',
          icon: Icons.water_drop_rounded,
          color: const Color(0xFF0D9488),
          isDark: isDark,
        ),

        if (dietPlan?.clinicalNotes != null &&
            dietPlan!.clinicalNotes!.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notes_rounded,
                      size: 16,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Veterinarian Clinical Notes & Advice:',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  dietPlan.clinicalNotes!,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark ? const Color(0xFFE2E8F0) : Brand.ink,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 20),

        // -------------------------------------------------------------
        // VET DOCTOR CUSTOMIZATION CONTROLS
        // (Diet plan can only be changed by the Veterinary Doctor)
        // -------------------------------------------------------------
        if (isDoctor) ...[
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _openCustomizeDietModal(animal),
            icon: const Icon(Icons.edit_note_rounded, size: 20),
            label: Text(
              AppLanguage.tr(
                en: 'Customize Diet Plan',
                mr: 'आहार बदल / प्रिस्क्रिप्शन द्या',
                hi: 'आहार योजना बदलें',
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDietItemCard({
    required String title,
    required String sub,
    required String qty,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.22 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkSurface : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      child: Text(
                        qty,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11.5,
                          color: isDark ? const Color(0xFF86EFAC) : color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // MODAL: VETERINARIAN DIET CUSTOMIZATION (FOR DOCTORS)
  // -------------------------------------------------------------
  void _openCustomizeDietModal(Animal animal) {
    final current = _customDietPlans[animal.id];
    final greenCtrl = TextEditingController(
      text: current?.greenFodderKg.toStringAsFixed(0) ?? '',
    );
    final dryCtrl = TextEditingController(
      text: current?.dryFodderKg.toStringAsFixed(0) ?? '',
    );
    final concCtrl = TextEditingController(
      text: current?.concentrateKg.toStringAsFixed(1) ?? '',
    );
    final mineralCtrl = TextEditingController(
      text: current?.mineralMixtureGm.toString() ?? '',
    );
    final supplementsCtrl = TextEditingController(
      text: current?.supplements ?? '',
    );
    final notesCtrl = TextEditingController(text: current?.clinicalNotes ?? '');
    final docNameCtrl = TextEditingController(
      text: AppState.instance.displayName?.isNotEmpty == true
          ? AppState.instance.displayName
          : (current?.doctorName ?? ''),
    );
    final regNoCtrl = TextEditingController(text: current?.doctorRegNo ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return Container(
          color: isDark ? Brand.darkCard : Brand.cream,
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customize Diet: ${animal.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                            Text(
                              AppLanguage.tr(
                                en: 'Veterinary Prescription Form',
                                mr: 'वैद्यकीय आहार बदल (Prescription Form)',
                                hi: 'पशु चिकित्सा पर्चा फॉर्म',
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: isDark ? Colors.white : Brand.ink,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Doctor Credentials
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: docNameCtrl,
                          style: TextStyle(
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                          decoration: InputDecoration(
                            labelText: AppLanguage.tr(
                              en: 'Doctor Name',
                              mr: 'पशुवैद्यक (Doctor Name)',
                              hi: 'डॉक्टर का नाम',
                            ),
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Brand.darkSurface
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: regNoCtrl,
                          style: TextStyle(
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                          decoration: InputDecoration(
                            labelText: 'VCI Reg. No.',
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Brand.darkSurface
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Green & Dry Fodder
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: greenCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Green Fodder (kg/day)',
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Brand.darkSurface
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: dryCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Dry Straw (kg/day)',
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Brand.darkSurface
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Concentrate & Mineral Mixture
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: concCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Feed/Pend (kg/day)',
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Brand.darkSurface
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: mineralCtrl,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Minerals (gm/day)',
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Brand.darkSurface
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Supplements
                  TextField(
                    controller: supplementsCtrl,
                    style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                    decoration: InputDecoration(
                      labelText:
                          'Supplements (Bypass Fat, Liquid Calcium, Salt)',
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                      filled: true,
                      fillColor: isDark ? Brand.darkSurface : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Clinical Notes
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                    decoration: InputDecoration(
                      labelText: AppLanguage.tr(
                        en: 'Veterinarian Clinical Instructions',
                        mr: 'वैद्यकीय सूचना (Clinical Instructions)',
                        hi: 'पशु चिकित्सक के निर्देश',
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                      filled: true,
                      fillColor: isDark ? Brand.darkSurface : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  ElevatedButton.icon(
                    onPressed: _isSavingDiet
                        ? null
                        : () async {
                            final green = double.tryParse(
                              greenCtrl.text.trim(),
                            );
                            final dry = double.tryParse(dryCtrl.text.trim());
                            final conc = double.tryParse(concCtrl.text.trim());
                            final mineral = int.tryParse(
                              mineralCtrl.text.trim(),
                            );
                            if (green == null ||
                                dry == null ||
                                conc == null ||
                                mineral == null ||
                                green < 0 ||
                                dry < 0 ||
                                conc < 0 ||
                                mineral < 0 ||
                                green > 1000 ||
                                dry > 1000 ||
                                conc > 1000 ||
                                mineral > 100000) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Enter valid non-negative diet quantities within the allowed limits.',
                                  ),
                                ),
                              );
                              return;
                            }

                            final now = DateTime.now();
                            const months = [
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
                            final dateStr =
                                '${now.day} ${months[now.month - 1]} ${now.year}';

                            final newPlan = CustomizedDietPlan(
                              animalId: animal.id,
                              doctorName: docNameCtrl.text.trim().isEmpty
                                  ? 'Veterinarian'
                                  : docNameCtrl.text.trim(),
                              doctorRegNo: regNoCtrl.text.trim().isEmpty
                                  ? null
                                  : regNoCtrl.text.trim(),
                              date: dateStr,
                              greenFodderKg: green,
                              dryFodderKg: dry,
                              concentrateKg: conc,
                              mineralMixtureGm: mineral,
                              supplements: supplementsCtrl.text.trim(),
                              clinicalNotes: notesCtrl.text.trim(),
                              isCustomizedByDoctor: true,
                            );

                            final saved = await _saveCustomDietPlan(newPlan);
                            if (!saved || !ctx.mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Prescription updated: Customized diet plan saved for ${animal.name}!',
                                ),
                                backgroundColor: Brand.forest,
                              ),
                            );
                          },
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: Text(
                      AppLanguage.tr(
                        en: 'Save & Prescribe Diet Plan',
                        mr: 'प्रिस्क्रिप्शन सेव्ह करा',
                        hi: 'आहार योजना सेव करें',
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
