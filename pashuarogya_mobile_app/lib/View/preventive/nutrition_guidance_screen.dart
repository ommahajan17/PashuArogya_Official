import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';

/// ICAR-calibrated nutritional profile & ration calculation for a specific animal.
class _AnimalNutritionAnalysis {
  const _AnimalNutritionAnalysis({
    required this.categoryLabel,
    required this.stageBadge,
    required this.canProduceMilk,
    required this.isUnderCare,
    required this.isPregnant,
    required this.estimatedWeightKg,
    required this.maxMilkYield,
    required this.sliderDivisions,
    required this.effectiveMilkYield,
    required this.greenFodderKg,
    required this.dryRoughageKg,
    required this.concentrateFeedKg,
    required this.mineralMixtureGm,
    required this.saltGm,
    required this.waterMinLiters,
    required this.waterMaxLiters,
    required this.dryMatterKg,
    required this.crudeProteinGm,
    required this.tdnKg,
    required this.estimatedCostInr,
    required this.greenPct,
    required this.dryPct,
    required this.concentratePct,
    required this.greenSources,
    required this.drySources,
    required this.concentrateSources,
    required this.clinicalInsight,
    required this.feedingScheduleTip,
  });

  final String categoryLabel;
  final String stageBadge;
  final bool canProduceMilk;
  final bool isUnderCare;
  final bool isPregnant;
  final int estimatedWeightKg;
  final double maxMilkYield;
  final int sliderDivisions;
  final double effectiveMilkYield;

  final double greenFodderKg;
  final double dryRoughageKg;
  final double concentrateFeedKg;
  final double mineralMixtureGm;
  final double saltGm;
  final int waterMinLiters;
  final int waterMaxLiters;

  final double dryMatterKg;
  final int crudeProteinGm;
  final double tdnKg;
  final int estimatedCostInr;

  final int greenPct;
  final int dryPct;
  final int concentratePct;

  final String greenSources;
  final String drySources;
  final String concentrateSources;
  final String clinicalInsight;
  final String feedingScheduleTip;

  static double _parseAgeYears(String rawAge) {
    final lower = rawAge.toLowerCase().trim();
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(lower);
    if (match == null) return 3.0;
    final val = double.tryParse(match.group(1) ?? '') ?? 3.0;
    if (lower.contains('month') || lower.contains('mo')) {
      return val / 12.0;
    }
    if (lower.contains('week') || lower.contains('wk')) {
      return val / 52.0;
    }
    return val;
  }

  static _AnimalNutritionAnalysis compute(Animal animal, double requestedMilk) {
    final speciesLower = animal.species.toLowerCase();
    final breedLower = animal.breed.toLowerCase();
    final genderLower = animal.gender.toLowerCase();
    final stageLower = animal.lactationStage.toLowerCase();
    final pregLower = animal.pregnancyStatus.toLowerCase();
    final ageYears = _parseAgeYears(animal.age);

    final isGoatOrSheep = speciesLower.contains('goat') ||
        speciesLower.contains('sheep') ||
        speciesLower.contains('bakri');
    final isBuffalo = speciesLower.contains('buff') ||
        breedLower.contains('murrah') ||
        breedLower.contains('jafarabadi') ||
        breedLower.contains('mehsana') ||
        breedLower.contains('surti') ||
        breedLower.contains('pandharpuri');
    final isCrossbred = breedLower.contains('hf') ||
        breedLower.contains('holstein') ||
        breedLower.contains('jersey') ||
        breedLower.contains('cross');
    final isCalf = speciesLower.contains('calf') ||
        (!isGoatOrSheep && ageYears < 1.5);
    final isMale = genderLower == 'male' ||
        speciesLower.contains('bull') ||
        speciesLower.contains('ox');
    final isPregnant =
        pregLower.contains('pregnant') && !pregLower.contains('non');
    final isUnderCare = !animal.isHealthy;
    final canProduceMilk = !isMale && !isCalf;

    final int weightKg;
    if (isGoatOrSheep) {
      weightKg = ageYears < 1.0 ? 18 : 42;
    } else if (isCalf) {
      weightKg = ageYears < 0.5 ? 75 : (ageYears < 1.0 ? 120 : 175);
    } else if (isBuffalo) {
      weightKg = isMale ? 540 : 490;
    } else if (isCrossbred) {
      weightKg = isMale ? 500 : 450;
    } else {
      weightKg = isMale ? 440 : 380;
    }

    final double maxMilk;
    final int divisions;
    if (!canProduceMilk) {
      maxMilk = 0.0;
      divisions = 1;
    } else if (isGoatOrSheep) {
      maxMilk = 6.0;
      divisions = 24;
    } else if (isBuffalo || isCrossbred) {
      maxMilk = 30.0;
      divisions = 60;
    } else {
      maxMilk = 25.0;
      divisions = 50;
    }

    final milk = canProduceMilk ? requestedMilk.clamp(0.0, maxMilk) : 0.0;

    double greenKg;
    double dryKg;
    double concKg;
    double mineralGm;
    double saltGm;
    double waterBase;

    if (isGoatOrSheep) {
      greenKg = (ageYears < 1.0 ? 1.5 : 2.8) + (milk * 0.45);
      dryKg = (ageYears < 1.0 ? 0.35 : 0.7) + (milk * 0.12);
      concKg = (ageYears < 1.0 ? 0.2 : 0.3) +
          (milk * 0.35) +
          (isPregnant ? 0.15 : 0.0);
      mineralGm = 12.0 + (milk > 2 ? 5.0 : 0.0);
      saltGm = 8.0;
      waterBase = 4.5 + (milk * 2.2);
    } else if (isCalf) {
      greenKg = (weightKg * 0.055).clamp(4.0, 11.0);
      dryKg = (weightKg * 0.015).clamp(1.0, 3.0);
      concKg = (weightKg * 0.012).clamp(0.8, 2.2);
      mineralGm = 25.0 + (isUnderCare ? 10.0 : 0.0);
      saltGm = 15.0;
      waterBase = (weightKg * 0.11).clamp(10.0, 24.0);
    } else {
      final weightFactor = weightKg / 400.0;
      final milkGreenRate = isBuffalo ? 0.65 : 0.55;
      final milkConcRate = isBuffalo ? 0.45 : 0.40;
      final baseConc = isMale ? 2.0 : (isBuffalo ? 1.8 : 1.4);

      greenKg = (16.0 * weightFactor) +
          (milk * milkGreenRate) +
          (isPregnant ? 2.5 : 0.0);
      dryKg = (4.0 * weightFactor) +
          (milk * 0.12) +
          (isPregnant ? 0.5 : 0.0);
      concKg = baseConc + (milk * milkConcRate) + (isPregnant ? 1.5 : 0.0);
      mineralGm = 45.0 +
          (milk > 10 ? 25.0 : (milk > 0 ? 10.0 : 0.0)) +
          (isPregnant || isUnderCare ? 15.0 : 0.0);
      saltGm = 25.0 + (milk > 10 ? 10.0 : 0.0);
      waterBase = (weightKg * 0.095) + (milk * 3.5);
    }

    if (isUnderCare) {
      // Gentle rumen-friendly diet during illness/treatment/recovery
      concKg = (concKg * 0.90).clamp(0.3, 18.0);
      waterBase += isGoatOrSheep ? 1.5 : 8.0;
    }

    final waterMin = waterBase.round();
    final waterMax = (waterBase + (isGoatOrSheep ? 3 : (isCalf ? 6 : 14))).round();

    // True Dry Matter (DM), Crude Protein (CP), and TDN calculations
    final greenDm = greenKg * 0.22;
    final dryDm = dryKg * 0.90;
    final concDm = concKg * 0.88;
    final totalDm = greenDm + dryDm + concDm;
    final cpGm = ((greenDm * 95) + (dryDm * 40) + (concDm * 200)).round();
    final tdnKg = (greenDm * 0.60) + (dryDm * 0.45) + (concDm * 0.72);

    // Practical Indian shelter/farm daily cost estimate (₹)
    final costInr =
        ((greenKg * 4.0) + (dryKg * 7.0) + (concKg * 32.0) + (mineralGm * 0.18))
            .round();

    // Dynamic proportional feed mass split
    final totalMass = (greenKg + dryKg + concKg).clamp(0.1, 999.0);
    final greenPct = ((greenKg / totalMass) * 100).round().clamp(1, 98);
    final dryPct = ((dryKg / totalMass) * 100).round().clamp(1, 98 - greenPct);
    final concPct = (100 - greenPct - dryPct).clamp(1, 98);

    final String categoryLabel;
    final String stageBadge;
    if (isCalf) {
      categoryLabel = 'Growing Calf Ration';
      stageBadge = 'Growing Calf';
    } else if (isMale) {
      categoryLabel = isBuffalo
          ? 'Adult Breeding / Maintenance Bull'
          : 'Adult Male Maintenance Ration';
      stageBadge = 'Maintenance';
    } else if (isPregnant) {
      categoryLabel = 'Pregnant / Steaming-Up Ration';
      stageBadge = 'Pregnant';
    } else if (milk <= 0.0 || stageLower.contains('dry')) {
      categoryLabel = 'Dry / Non-Milking Maintenance';
      stageBadge = 'Dry Period';
    } else {
      categoryLabel = isBuffalo
          ? 'High-Fat Lactating Buffalo Ration'
          : 'Lactating Dairy Cow Ration';
      stageBadge =
          (animal.lactationStage.isNotEmpty && stageLower != 'n/a')
              ? animal.lactationStage
              : 'Milking';
    }

    final greenSources = isCalf
        ? 'Tender Lucerne, Berseem, young Super Napier (finely chaffed)'
        : (isGoatOrSheep
            ? 'Subabul, Mulberry leaves, Lucerne, green Cowpea'
            : 'Maize, Super Napier, Sorghum, Lucerne (3:1 cereal-legume)');
    final drySources = isCalf
        ? 'Soft legume hay & clean fine wheat straw'
        : 'Sorghum kadba, Wheat straw, Soybean straw (chaffed 1-2 inch)';
    final concentrateSources = isCalf
        ? 'High-protein Calf Starter (20% CP), crushed maize & soybean meal'
        : (isBuffalo
            ? 'Cottonseed cake, bypass protein, groundnut cake & grain mix'
            : 'Balanced cattle pellet, cottonseed cake, bran & grain mix');

    final String insight;
    if (isUnderCare) {
      insight =
          '${animal.name} is currently "${animal.status}". Offer finely chaffed tender green fodder, slightly lighter concentrate (${concKg.toStringAsFixed(1)} kg split into 3 small feeds), extra hydration ($waterMin–$waterMax L), and probiotics/electrolytes as advised by the veterinarian.';
    } else if (isCalf) {
      insight =
          'Growing calf (~$weightKg kg) requires high-protein calf starter (${concKg.toStringAsFixed(1)} kg/day) and calcium-rich mineral mix (${mineralGm.round()}g) for strong bone and rumen development. Milk yield slider is locked at 0 L/day for calves.';
    } else if (isMale) {
      insight =
          'Adult male ${animal.breed} (~$weightKg kg) is evaluated on ICAR maintenance & breeding energy standards without lactation allowance. Provide balanced roughage and ${concKg.toStringAsFixed(1)} kg concentrate to maintain ideal body condition.';
    } else if (isPregnant) {
      insight =
          'Pregnant ${animal.breed} includes +1.5 kg steaming-up concentrate and boosted chelated minerals (${mineralGm.round()}g/day) to support fetal growth and prevent post-calving Milk Fever.';
    } else if (milk <= 0.0) {
      insight =
          '${animal.name} currently has 0.0 L/day recorded milk yield. Calculated maintenance ration meets ~${totalDm.toStringAsFixed(1)} kg dry matter. Move the yield slider above if ${animal.name} resumes milking.';
    } else if (isBuffalo) {
      insight =
          '${animal.breed} milk has higher butterfat (6.5–8%). Ration applies 0.45 kg concentrate per liter (${concKg.toStringAsFixed(1)} kg/day) with bypass protein and $waterMin–$waterMax L cool water to sustain peak yield.';
    } else {
      insight =
          'Customized ICAR dairy ration for ${animal.name} (${animal.breed}, ~$weightKg kg) at ${milk.toStringAsFixed(1)} L/day supplies ${totalDm.toStringAsFixed(1)} kg Dry Matter and ${cpGm}g Crude Protein for steady lactation without energy deficit.';
    }

    final feedingScheduleTip = isUnderCare
        ? 'Split daily ration into 3–4 gentle small meals; keep lukewarm/clean water accessible at all times.'
        : (milk >= 12.0
            ? 'Split ${concKg.toStringAsFixed(1)} kg concentrate into 3 feeds (morning, noon, evening) to prevent rumen acidosis.'
            : 'Feed roughage after soaking concentrate 30 min prior; divide evenly across morning & evening feeding.');

    return _AnimalNutritionAnalysis(
      categoryLabel: categoryLabel,
      stageBadge: stageBadge,
      canProduceMilk: canProduceMilk,
      isUnderCare: isUnderCare,
      isPregnant: isPregnant,
      estimatedWeightKg: weightKg,
      maxMilkYield: maxMilk,
      sliderDivisions: divisions,
      effectiveMilkYield: milk,
      greenFodderKg: greenKg,
      dryRoughageKg: dryKg,
      concentrateFeedKg: concKg,
      mineralMixtureGm: mineralGm,
      saltGm: saltGm,
      waterMinLiters: waterMin,
      waterMaxLiters: waterMax,
      dryMatterKg: totalDm,
      crudeProteinGm: cpGm,
      tdnKg: tdnKg,
      estimatedCostInr: costInr,
      greenPct: greenPct,
      dryPct: dryPct,
      concentratePct: concPct,
      greenSources: greenSources,
      drySources: drySources,
      concentrateSources: concentrateSources,
      clinicalInsight: insight,
      feedingScheduleTip: feedingScheduleTip,
    );
  }
}

class NutritionGuidanceScreen extends StatefulWidget {
  const NutritionGuidanceScreen({required this.animal, super.key});
  final Animal animal;

  @override
  State<NutritionGuidanceScreen> createState() =>
      _NutritionGuidanceScreenState();
}

class _NutritionGuidanceScreenState extends State<NutritionGuidanceScreen> {
  final AnimalsController _animalsController = AnimalsController();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  late Animal _selectedAnimal;
  late double _milkYield;

  @override
  void initState() {
    super.initState();
    _selectedAnimal = _resolveLatestAnimal(widget.animal);
    _milkYield = _initialYieldFor(_selectedAnimal);
    _animalsController.addListener(_onAnimalsUpdated);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onAnimalsUpdated);
    super.dispose();
  }

  void _onAnimalsUpdated() {
    if (!mounted) return;
    final latest = _resolveLatestAnimal(_selectedAnimal);
    if (latest.id == _selectedAnimal.id &&
        (latest.dailyMilk != _selectedAnimal.dailyMilk ||
            latest.status != _selectedAnimal.status ||
            latest.name != _selectedAnimal.name)) {
      setState(() {
        _selectedAnimal = latest;
      });
    } else {
      setState(() {});
    }
  }

  Animal _resolveLatestAnimal(Animal candidate) {
    for (final a in _animalsController.animals) {
      if (a.id == candidate.id) return a;
    }
    return candidate;
  }

  double _initialYieldFor(Animal animal) {
    final preview = _AnimalNutritionAnalysis.compute(animal, animal.dailyMilk);
    return preview.effectiveMilkYield;
  }

  List<Animal> get _availableAnimals {
    final list = List<Animal>.from(_animalsController.animals);
    if (!list.any((a) => a.id == _selectedAnimal.id)) {
      list.insert(0, _selectedAnimal);
    }
    return list;
  }

  void _selectAnimal(Animal animal) {
    setState(() {
      _selectedAnimal = animal;
      _milkYield = _initialYieldFor(animal);
    });
  }

  void _saveAdjustedMilkYield() {
    final updatedStage = _milkYield > 0.0
        ? (_selectedAnimal.lactationStage.toLowerCase() == 'dry' ||
                _selectedAnimal.lactationStage.toLowerCase() == 'n/a'
            ? 'Milking'
            : _selectedAnimal.lactationStage)
        : 'Dry';
    final updated = _selectedAnimal.copyWith(
      dailyMilk: double.parse(_milkYield.toStringAsFixed(1)),
      lactationStage: updatedStage,
    );
    _animalsController.update(updated);
    setState(() {
      _selectedAnimal = updated;
    });
    final messenger = _messengerKey.currentState;
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          'Saved ${_milkYield.toStringAsFixed(1)} L/day yield for ${updated.name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        backgroundColor: Brand.forest,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openAnimalPicker(bool isDark) {
    final animals = _availableAnimals;
    final sheetBg = isDark ? Brand.darkSurface : Colors.white;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : Brand.border;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10, bottom: 12),
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Icon(
                        Icons.pets_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Select Animal for Diet Plan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                      ),
                      Text(
                        '${animals.length} total',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: border),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                    itemCount: animals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final animal = animals[index];
                      final isSelected = animal.id == _selectedAnimal.id;
                      final preview = _AnimalNutritionAnalysis.compute(
                        animal,
                        animal.dailyMilk,
                      );
                      return InkWell(
                        key: Key('nutrition_pick_animal_${animal.id}'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.pop(ctx);
                          _selectAnimal(animal);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark
                                    ? const Color(0xFF14532D)
                                        .withValues(alpha: 0.45)
                                    : Brand.pale)
                                : (isDark ? Brand.darkCard : Brand.cream),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? (isDark
                                      ? const Color(0xFF4ADE80)
                                      : Brand.green)
                                  : border,
                              width: isSelected ? 1.4 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: isSelected
                                    ? Brand.green.withValues(alpha: 0.2)
                                    : Brand.green.withValues(alpha: 0.1),
                                child: Text(
                                  animal.name.isNotEmpty
                                      ? animal.name[0].toUpperCase()
                                      : 'A',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: isDark
                                        ? const Color(0xFF86EFAC)
                                        : Brand.forest,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            animal.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: titleColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: preview.isUnderCare
                                                ? const Color(0xFFFEF3C7)
                                                : Brand.green
                                                    .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            preview.stageBadge,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: preview.isUnderCare
                                                  ? const Color(0xFFB45309)
                                                  : (isDark
                                                      ? const Color(0xFF86EFAC)
                                                      : Brand.forest),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${animal.species} • ${animal.breed} • ${animal.age} • ${animal.gender}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          TextStyle(fontSize: 11.5, color: muted),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      preview.canProduceMilk
                                          ? 'Yield: ${animal.dailyMilk.toStringAsFixed(1)} L/day • ${animal.status}'
                                          : 'Non-Milking • ${animal.status}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? const Color(0xFF86EFAC)
                                            : Brand.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Brand.green,
                                  size: 22,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final analysis = _AnimalNutritionAnalysis.compute(
      _selectedAnimal,
      _milkYield,
    );

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nutrition Guidance',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              Text(
                'Diet Plan for ${_selectedAnimal.name} (${_selectedAnimal.breed})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
            ],
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          iconTheme: IconThemeData(
            color: isDark ? Colors.white : Brand.forest,
          ),
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // Selectable Animal Identity Card with Change button
            _buildAnimalIdentityCard(isDark, analysis),
            const SizedBox(height: 14),

            // Dynamic Daily Milk Yield & Live Feed Ratio Card
            _buildRationFormulationCard(isDark, analysis),
            const SizedBox(height: 16),

            // Daily Ration Breakdown Header
            Row(
              children: [
                Icon(
                  Icons.restaurant_rounded,
                  size: 20,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppLanguage.tr(
                      en: 'Calculated Daily Rations',
                      mr: 'Calculated Daily Rations (दैनिक आहार)',
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              analysis.canProduceMilk
                  ? 'Analyzed for ${_selectedAnimal.name} (${_selectedAnimal.breed}, ~${analysis.estimatedWeightKg} kg) at ${analysis.effectiveMilkYield.toStringAsFixed(1)} L/day.'
                  : 'Analyzed for ${_selectedAnimal.name} (${_selectedAnimal.species} • ${_selectedAnimal.breed}, ~${analysis.estimatedWeightKg} kg • ${analysis.categoryLabel}).',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
            const SizedBox(height: 12),

            _buildNutrientTile(
              key: const Key('nutrition_tile_green_fodder'),
              title: AppLanguage.tr(
                en: 'Green Fodder',
                mr: 'Green Fodder (हिरवा चारा)',
              ),
              sub: analysis.greenSources,
              amount: '${analysis.greenFodderKg.toStringAsFixed(1)} kg',
              color: isDark ? const Color(0xFF4ADE80) : Brand.green,
              icon: Icons.grass_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 8),

            _buildNutrientTile(
              key: const Key('nutrition_tile_dry_roughage'),
              title: AppLanguage.tr(
                en: 'Dry Roughage',
                mr: 'Dry Roughage (सुका चारा)',
              ),
              sub: analysis.drySources,
              amount: '${analysis.dryRoughageKg.toStringAsFixed(1)} kg',
              color: const Color(0xFFD97706),
              icon: Icons.grain_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 8),

            _buildNutrientTile(
              key: const Key('nutrition_tile_concentrate'),
              title: AppLanguage.tr(
                en: 'Concentrate Feed',
                mr: 'Concentrate Feed (संतुलित पशुखाद्य)',
              ),
              sub: analysis.concentrateSources,
              amount: '${analysis.concentrateFeedKg.toStringAsFixed(1)} kg',
              color: const Color(0xFF8A6BB7),
              icon: Icons.inventory_2_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 8),

            _buildNutrientTile(
              key: const Key('nutrition_tile_minerals'),
              title: AppLanguage.tr(
                en: 'Mineral Mixture & Salt',
                mr: 'Mineral Mixture & Salt (खनिज मिश्रण व मीठ)',
              ),
              sub: 'Chelated vitamins, calcium, phosphorus & sodium chloride',
              amount:
                  '${analysis.mineralMixtureGm.round()}g + ${analysis.saltGm.round()}g',
              color: const Color(0xFF0284C7),
              icon: Icons.science_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 8),

            _buildNutrientTile(
              key: const Key('nutrition_tile_water'),
              title: AppLanguage.tr(
                en: 'Clean Drinking Water',
                mr: 'Clean Drinking Water (स्वच्छ पिण्याचे पाणी)',
              ),
              sub: 'Unlimited cool drinking water in shed shade',
              amount:
                  '${analysis.waterMinLiters} - ${analysis.waterMaxLiters} Liters',
              color: const Color(0xFF0D9488),
              icon: Icons.water_drop_rounded,
              isDark: isDark,
            ),

            const SizedBox(height: 18),

            // Analyzed Nutritional Profile Card for the Selected Animal
            _buildNutritionAnalysisCard(isDark, analysis),

            const SizedBox(height: 18),

            // Stage-Specific Nutrition Guidance
            _buildLactationStageCard(isDark, analysis),

            const SizedBox(height: 16),

            // Fodder Management Tips
            _buildFodderTipsCard(isDark, analysis),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimalIdentityCard(
    bool isDark,
    _AnimalNutritionAnalysis analysis,
  ) {
    final border = isDark ? Brand.darkBorder : Brand.border;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Material(
      color: isDark ? Brand.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openAnimalPicker(isDark),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                child: Icon(
                  Icons.grass_rounded,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _selectedAnimal.name,
                            key: const Key('nutrition_selected_animal_name'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: analysis.isUnderCare
                                ? (isDark
                                    ? const Color(0xFF78350F)
                                    : const Color(0xFFFEF3C7))
                                : (isDark
                                    ? const Color(0xFF052e16)
                                    : Brand.green.withValues(alpha: 0.14)),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            analysis.stageBadge,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: analysis.isUnderCare
                                  ? (isDark
                                      ? const Color(0xFFFDE68A)
                                      : const Color(0xFFB45309))
                                  : (isDark
                                      ? const Color(0xFF4ADE80)
                                      : Brand.green),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_selectedAnimal.species} • ${_selectedAnimal.breed} • ${_selectedAnimal.age}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      analysis.canProduceMilk
                          ? 'Recorded Yield: ${_selectedAnimal.dailyMilk.toStringAsFixed(1)} L/day • ${_selectedAnimal.status}'
                          : 'Non-Milking (${_selectedAnimal.gender}) • ${_selectedAnimal.status}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                key: const Key('nutrition_change_animal_btn'),
                onPressed: () => _openAnimalPicker(isDark),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  side: BorderSide(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                  backgroundColor: isDark ? Brand.darkBg : Brand.pale,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Change',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRationFormulationCard(
    bool isDark,
    _AnimalNutritionAnalysis analysis,
  ) {
    final yieldChanged = analysis.canProduceMilk &&
        (_milkYield - _selectedAnimal.dailyMilk).abs() >= 0.05;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tune_rounded,
                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLanguage.tr(
                    en: 'Adjust Daily Milk Yield',
                    mr: 'Adjust Daily Milk Yield (दूध उत्पादन)',
                  ),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              if (yieldChanged)
                TextButton.icon(
                  key: const Key('nutrition_save_yield_btn'),
                  onPressed: _saveAdjustedMilkYield,
                  icon: const Icon(Icons.check_rounded, size: 15),
                  label: const Text(
                    'Save Yield',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Brand.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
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
          const SizedBox(height: 6),
          Text(
            analysis.canProduceMilk
                ? 'Adjusted for ${_selectedAnimal.name} (${_selectedAnimal.breed}). Move slider to recalculate fodder, concentrate & water.'
                : '${_selectedAnimal.name} is a ${analysis.categoryLabel.toLowerCase()} (non-milking). Rations are calibrated to ~${analysis.estimatedWeightKg} kg body weight.',
            style: TextStyle(
              fontSize: 11.5,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
          const SizedBox(height: 12),

          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                analysis.canProduceMilk ? 'Target Milk Yield:' : 'Milk Yield:',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  analysis.canProduceMilk
                      ? '${analysis.effectiveMilkYield.toStringAsFixed(1)} Liters / Day'
                      : '0.0 Liters / Day (Non-Milking)',
                  key: const Key('nutrition_target_milk_label'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          if (analysis.canProduceMilk)
            Slider(
              key: const Key('nutrition_milk_yield_slider'),
              value: analysis.effectiveMilkYield,
              min: 0,
              max: analysis.maxMilkYield,
              divisions: analysis.sliderDivisions,
              activeColor: isDark ? const Color(0xFF4ADE80) : Brand.green,
              inactiveColor: isDark ? Brand.darkBorder : Brand.border,
              onChanged: (val) {
                setState(() => _milkYield = val);
              },
            )
          else
            const SizedBox(height: 12),

          // Live Proportional Diet Bar reflecting exact calculated kg mix
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  flex: analysis.greenPct,
                  child: Container(height: 10, color: Brand.green),
                ),
                Expanded(
                  flex: analysis.dryPct,
                  child: Container(height: 10, color: const Color(0xFFD97706)),
                ),
                Expanded(
                  flex: analysis.concentratePct,
                  child: Container(height: 10, color: const Color(0xFF8A6BB7)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Green Fodder (${analysis.greenPct}%)',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Brand.green,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Dry Straw (${analysis.dryPct}%)',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFFD97706),
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Concentrate (${analysis.concentratePct}%)',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF8A6BB7),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionAnalysisCard(
    bool isDark,
    _AnimalNutritionAnalysis analysis,
  ) {
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Container(
      key: const Key('nutrition_analysis_card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: analysis.isUnderCare
              ? const Color(0xFFD97706).withValues(alpha: 0.45)
              : border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 19,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Animal Nutrition Analysis',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '~${analysis.estimatedWeightKg} kg',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricChip(
                  label: 'Dry Matter',
                  value: '${analysis.dryMatterKg.toStringAsFixed(1)} kg',
                  color: Brand.green,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricChip(
                  label: 'Protein (CP)',
                  value: '${analysis.crudeProteinGm} g',
                  color: const Color(0xFF8A6BB7),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricChip(
                  label: 'Energy (TDN)',
                  value: '${analysis.tdnKg.toStringAsFixed(1)} kg',
                  color: const Color(0xFFD97706),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricChip(
                  label: 'Est. Cost',
                  value: '₹${analysis.estimatedCostInr}/d',
                  color: const Color(0xFF0284C7),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: analysis.isUnderCare
                  ? (isDark
                      ? const Color(0xFF451A03).withValues(alpha: 0.45)
                      : const Color(0xFFFFFBEB))
                  : (isDark ? Brand.darkBg : Brand.cream),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  analysis.clinicalInsight,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: isDark ? const Color(0xFFE2E8F0) : Brand.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Feeding Plan: ${analysis.feedingScheduleTip}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientTile({
    Key? key,
    required String title,
    required String sub,
    required String amount,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.25 : 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLactationStageCard(
    bool isDark,
    _AnimalNutritionAnalysis analysis,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_rounded, color: Brand.amber, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Stage-Specific Guidelines (${analysis.stageBadge})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildStageBullet(
            stage: 'Early Lactation (First 90 Days)',
            rule:
                'Negative energy balance period. Add 100g bypass fat and high quality grain to prevent ketosis and body condition loss.',
            isDark: isDark,
          ),
          const SizedBox(height: 6),
          _buildStageBullet(
            stage: 'Mid & Late Lactation',
            rule:
                'Maintain consistent milk persistency. Prevent overfeeding concentrates to avoid excessive body fat.',
            isDark: isDark,
          ),
          const SizedBox(height: 6),
          _buildStageBullet(
            stage: 'Dry Period (60 Days Pre-calving)',
            rule:
                'Steaming up: Stop milking, feed 2-3 kg concentrate and restricted calcium 2 weeks before calving to prevent Milk Fever.',
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildStageBullet({
    required String stage,
    required String rule,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          stage,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          rule,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? const Color(0xFFE2E8F0) : Brand.ink,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildFodderTipsCard(
    bool isDark,
    _AnimalNutritionAnalysis analysis,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tips_and_updates_rounded,
                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Scientific Feeding Best Practices',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '• Chaff fodder into 1-2 inch pieces before feeding to reduce 25% wastage.\n• Mix legume fodder (Cowpea/Lucerne) with cereal fodder (Maize/Sorghum) in 1:3 ratio.\n• Always soak cattle feed concentrate 30 minutes before feeding for better rumen digestibility.\n• Provide ${analysis.mineralMixtureGm.round()}g mineral mixture + ${analysis.saltGm.round()}g salt daily for ${_selectedAnimal.name}.',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? const Color(0xFFE2E8F0) : Brand.ink,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
