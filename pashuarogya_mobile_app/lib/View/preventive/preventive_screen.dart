import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import 'automated_reminders_screen.dart';
import 'deworming_tracker_screen.dart';
import 'nutrition_guidance_screen.dart';
import 'seasonal_health_tips_screen.dart';
import 'vaccination_schedule_screen.dart';

class PreventiveCareScreen extends StatefulWidget {
  const PreventiveCareScreen({this.selectedAnimal, super.key});
  final Animal? selectedAnimal;

  @override
  State<PreventiveCareScreen> createState() => _PreventiveCareScreenState();
}

class _PreventiveCareScreenState extends State<PreventiveCareScreen> {
  Animal? _selectedAnimal;
  bool _startedWithAnimal = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.selectedAnimal != null) {
      _selectedAnimal = widget.selectedAnimal;
      _startedWithAnimal = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onAnimalSelected(Animal animal) {
    setState(() {
      _selectedAnimal = animal;
    });
  }

  void _openAnimalPickerSheet() {
    final animals = AnimalsController().animals;

    showModalBottomSheet(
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
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Select Animal for Preventive Care',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              Text(
                'Switch to view care schedule for another animal.',
                style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.5,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: animals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final a = animals[i];
                    final isSelected = _selectedAnimal?.id == a.id;
                    return InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        _onAnimalSelected(a);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? Brand.darkPale : Brand.pale)
                              : (isDark ? Brand.darkSurface : Brand.cream),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? Brand.green : (isDark ? Brand.darkBorder : Brand.border),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                              child: Icon(
                                a.species.toLowerCase().contains('buff')
                                    ? Icons.pets_rounded
                                    : Icons.grass_rounded,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                  Text(
                                    '${a.breed} • Tag: ${a.tagNumber ?? a.id}',
                                    style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle_rounded, color: Brand.green, size: 22)
                            else
                              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isDark ? Brand.darkMuted : Brand.muted),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedAnimal == null) {
      return _buildAnimalSelectionScreen();
    }
    return _buildPreventiveDashboard();
  }

  // 1. Animal Selection Screen
  Widget _buildAnimalSelectionScreen() {
    final allAnimals = AnimalsController().animals;
    final filtered = allAnimals.where((a) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return a.name.toLowerCase().contains(q) ||
          a.breed.toLowerCase().contains(q) ||
          (a.tagNumber?.toLowerCase().contains(q) ?? false) ||
          a.species.toLowerCase().contains(q);
    }).toList();

    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          'Preventive Care',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Brand.forest,
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          // Header Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Brand.forest, Brand.green],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Brand.forest.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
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
                  child: const Icon(Icons.pets_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Animal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Select an animal first to view vaccination calendar, deworming & nutrition guidance.',
                        style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search Field
          TextField(
            controller: _searchController,
            onChanged: (val) {
              setState(() => _searchQuery = val);
            },
            style: TextStyle(
              color: isDark ? Colors.white : Brand.ink,
              fontSize: 13,
            ),
            decoration: InputDecoration(
              hintText: 'Search animal name, breed or ear tag...',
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
                      icon: Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: isDark ? Brand.darkSurface : Brand.cream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: isDark ? const Color(0xFF86EFAC) : Brand.forest, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLanguage.tr(en: 'Your Registered Animals', mr: 'Your Registered Animals (तुमचे पशू)'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${filtered.length} Animals',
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

          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Center(
                child: Text(
                  'No animals found matching your search.',
                  style: TextStyle(
                    color: isDark ? Brand.darkMuted : Brand.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            ...filtered.map((a) => _buildAnimalSelectionCard(a, isDark)),
        ],
      ),
    );
  }

  Widget _buildAnimalSelectionCard(Animal animal, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onAnimalSelected(animal),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                  child: Icon(
                    animal.species.toLowerCase().contains('buff')
                        ? Icons.pets_rounded
                        : Icons.grass_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    size: 28,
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
                              animal.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: animal.isHealthy
                                  ? (isDark ? const Color(0xFF052e16) : Brand.green.withValues(alpha: 0.15))
                                  : (isDark ? const Color(0xFF451a03) : Brand.amber.withValues(alpha: 0.15)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              animal.status,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: animal.isHealthy
                                    ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                                    : (isDark ? const Color(0xFFFBBF24) : Brand.amber),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${animal.breed} • ${animal.age}',
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildMiniBadge('Tag: ${animal.tagNumber ?? animal.id}', Brand.muted, isDark),
                          _buildMiniBadge(animal.lastVaccine, Brand.green, isDark),
                          if (animal.dailyMilk > 0)
                            _buildMiniBadge('${animal.dailyMilk} L/day', const Color(0xFF0D9488), isDark),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: isDark ? Brand.darkMuted : Brand.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniBadge(String text, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isDark ? (color == Brand.muted ? Brand.darkMuted : const Color(0xFF86EFAC)) : color,
        ),
      ),
    );
  }

  // 2. Personalized Preventive Care Dashboard
  Widget _buildPreventiveDashboard() {
    final animal = _selectedAnimal!;
    final isDark = Brand.isDark(context);

    return PopScope(
      canPop: _startedWithAnimal,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_startedWithAnimal) {
          setState(() {
            _selectedAnimal = null;
          });
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: Text(
            'Preventive Care',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: isDark ? Colors.white : Brand.forest,
            ),
            onPressed: () {
              if (_startedWithAnimal) {
                Navigator.pop(context);
              } else {
                setState(() {
                  _selectedAnimal = null;
                });
              }
            },
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: [
            // 1. Position 1 (Top): "Keep Gauri healthy" hero banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Brand.forest, Brand.green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Brand.forest.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
                    child: const Icon(Icons.shield_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Keep ${animal.name} healthy',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Prevention stops disease before costly treatment begins.',
                          style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Position 2: Selected Animal Profile Card (Below banner)
            _buildActiveAnimalCard(animal),
            const SizedBox(height: 18),

            // 3. The 5 Care Modules
            _itemTile(
              context,
              icon: Icons.vaccines_rounded,
              title: 'Vaccination Schedule',
              subtitle: 'View & set national livestock vaccination reminders (FMD, HS, BQ)',
              badge: '2 Due Soon',
              badgeColor: Brand.amber,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VaccinationScheduleScreen(animal: animal),
                ),
              ),
            ),
            const SizedBox(height: 12),

            _itemTile(
              context,
              icon: Icons.medication_liquid_rounded,
              title: 'Deworming Tracker',
              subtitle: 'Quarterly parasite control schedule for calves, cows, and small ruminants',
              badge: 'Up to date',
              badgeColor: Brand.green,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DewormingTrackerScreen(animal: animal),
                ),
              ),
            ),
            const SizedBox(height: 12),

            _itemTile(
              context,
              icon: Icons.wb_sunny_outlined,
              title: 'Seasonal Health Tips',
              subtitle: 'Summer heatstroke prevention, monsoon foot care & winter calf insulation',
              badge: 'Spring / Summer',
              badgeColor: const Color(0xFF4B88C6),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SeasonalHealthTipsScreen(animal: animal),
                ),
              ),
            ),
            const SizedBox(height: 12),

            _itemTile(
              context,
              icon: Icons.grass_rounded,
              title: 'Nutrition Guidance',
              subtitle: 'Green fodder, dry roughage, and mineral mixture ratios by lactation stage',
              badge: 'Diet Plans',
              badgeColor: Brand.forest,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NutritionGuidanceScreen(animal: animal),
                ),
              ),
            ),
            const SizedBox(height: 12),

            _itemTile(
              context,
              icon: Icons.notifications_active_outlined,
              title: 'Automated Reminders',
              subtitle: 'Push notifications delivered directly to your device via FCM',
              badge: 'Active',
              badgeColor: Brand.green,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AutomatedRemindersScreen(animal: animal),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveAnimalCard(Animal animal) {
    final isDark = Brand.isDark(context);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openAnimalPickerSheet,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                  child: Icon(
                    animal.species.toLowerCase().contains('buff')
                        ? Icons.pets_rounded
                        : Icons.grass_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            animal.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Brand.darkSurface
                                  : Brand.green.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              animal.breed,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: animal.isHealthy
                                  ? (isDark ? const Color(0xFF052e16) : Brand.green.withValues(alpha: 0.15))
                                  : (isDark ? const Color(0xFF451a03) : Brand.amber.withValues(alpha: 0.15)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: animal.isHealthy
                                        ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                                        : (isDark ? const Color(0xFFFBBF24) : Brand.amber),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  animal.status,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: animal.isHealthy
                                        ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                                        : (isDark ? const Color(0xFFFBBF24) : Brand.amber),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tag: ${animal.tagNumber ?? animal.id} • ${animal.age} • ${animal.lactationStage}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    final isDark = Brand.isDark(context);
    final effectiveBadgeColor = isDark && badgeColor == Brand.forest
        ? const Color(0xFF86EFAC)
        : (isDark && badgeColor == Brand.green ? const Color(0xFF4ADE80) : badgeColor);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Brand.cream,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : Brand.pale,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                size: 24,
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
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: effectiveBadgeColor.withValues(alpha: isDark ? 0.25 : 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: effectiveBadgeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ],
        ),
      ),
    );
  }
}
