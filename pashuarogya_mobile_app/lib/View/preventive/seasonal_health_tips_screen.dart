import 'package:material_ui/material_ui.dart';

import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';

class SeasonalHealthTipsScreen extends StatefulWidget {
  const SeasonalHealthTipsScreen({required this.animal, super.key});
  final Animal animal;

  @override
  State<SeasonalHealthTipsScreen> createState() => _SeasonalHealthTipsScreenState();
}

class _SeasonalHealthTipsScreenState extends State<SeasonalHealthTipsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Interactive daily checklist state
  final Map<String, bool> _summerChecklist = {
    'Shed shade net / thatch roof deployed': true,
    'Clean cool drinking water refilled (80-100L)': true,
    'Green fodder fed during cool hours (morning/evening)': false,
    'Fans / foggers / water splashing done': false,
    'Mineral mixture & electrolyte added': true,
  };

  final Map<String, bool> _monsoonChecklist = {
    'Dry slaked lime powder dusted on shed floor': true,
    'Teat dipping done post-milking (1% Povidone Iodine)': true,
    'Dry roughage mixed with lush young green grass': false,
    'Animal hooves inspected for mud foot-rot': true,
    'Feed bags stored on wooden pallets away from moisture': true,
  };

  final Map<String, bool> _winterChecklist = {
    'Gunny bag curtains closed on windward side': true,
    'Dry straw bedding provided for calves': true,
    'Lukewarm water offered for morning drinking': false,
    'Additional 10% energy feed / grain provided': true,
    'Morning dew allowed to dry before grazing': true,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seasonal Health Tips',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            Text(
              'For ${widget.animal.name} (${widget.animal.breed})',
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
          unselectedLabelColor: isDark ? Brand.darkMuted : Brand.muted,
          indicatorColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          tabs: [
            Tab(icon: const Icon(Icons.wb_sunny_rounded, size: 20), text: AppLanguage.tr(en: 'Summer', mr: 'Summer (उन्हाळा)')),
            Tab(icon: const Icon(Icons.water_drop_rounded, size: 20), text: AppLanguage.tr(en: 'Monsoon', mr: 'Monsoon (पावसाळा)')),
            Tab(icon: const Icon(Icons.ac_unit_rounded, size: 20), text: AppLanguage.tr(en: 'Winter', mr: 'Winter (हिवाळा)')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSummerTab(isDark),
          _buildMonsoonTab(isDark),
          _buildWinterTab(isDark),
        ],
      ),
    );
  }

  Widget _buildSummerTab(bool isDark) {
    final isBuffalo = widget.animal.species.toLowerCase().contains('buff');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      children: [
        // Seasonal Highlight Banner
        _buildHeroBanner(
          season: AppLanguage.tr(en: 'Summer Season (March to June)', mr: 'Summer Season (मार्च ते जून)'),
          temperature: '38°C - 44°C Peak Heat',
          color1: const Color(0xFFEA580C),
          color2: const Color(0xFFF97316),
          icon: Icons.wb_sunny_rounded,
          summary: 'Heat stress severely drops milk yield by 20-30% and delays conception. Prioritize cooling and hydration.',
        ),
        const SizedBox(height: 16),

        // Breed specific advisory
        _buildBreedTipCard(
          title: isBuffalo ? 'Buffalo Heat Vulnerability' : 'Breed Heat Adaptation',
          detail: isBuffalo
              ? 'Buffaloes possess dark skin with 1/6th the sweat glands of cattle. Splash cool water or allow wallowing 2-3 times daily between 11 AM and 3 PM.'
              : '${widget.animal.breed} has natural heat resilience, but high yielders still require good ventilation, open sheds, and shaded paddocks.',
          badge: isBuffalo ? 'High Risk' : 'Moderate',
          badgeColor: isBuffalo ? Brand.danger : Brand.amber,
          isDark: isDark,
        ),
        const SizedBox(height: 14),

        // Core Management Directives
        Text(
          'Critical Summer Management',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),
        _buildTipTile(
          icon: Icons.water_drop_outlined,
          title: 'Abundant Clean Water',
          desc: 'Ensure 80-100 liters of cool, clean drinking water per animal daily. Place water troughs under dense tree shade.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.roofing_rounded,
          title: 'Shed Temperature Control',
          desc: 'Cover tin roofs with thatch, straw, or green agro-net. Install ceiling fans or mist foggers to bring shed temp down by 5°C.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.schedule_rounded,
          title: 'Feed Timing Shift',
          desc: 'Feed 70% of daily ration during cooler evening (6 PM - 10 PM) and early morning (5 AM - 7 AM) hours when appetite is highest.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.science_outlined,
          title: 'Electrolytes & Mineral Mixture',
          desc: 'Add 50-60g mineral mixture and sodium bicarbonate (baking soda, 30g) in feed to combat metabolic heat acidosis.',
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        // Interactive Checklist
        _buildChecklistSection('Summer Daily Routine Checklist', _summerChecklist, isDark),
        const SizedBox(height: 16),

        // Emergency Remedies
        _buildEmergencyCard(
          title: 'First Aid: Heat Stroke & Panting',
          steps: [
            '1. Immediately move animal under tree shade.',
            '2. Pour cool water continuously over the forehead and spine.',
            '3. Offer oral rehydration solution (50g Jaggery + 10g Salt in 5L water).',
            '4. Contact veterinary doctor if body temperature exceeds 104°F.',
          ],
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildMonsoonTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      children: [
        _buildHeroBanner(
          season: AppLanguage.tr(en: 'Monsoon Season (July to October)', mr: 'Monsoon Season (जुलै ते ऑक्टोबर)'),
          temperature: 'High Humidity & Dampness',
          color1: const Color(0xFF0284C7),
          color2: const Color(0xFF38BDF8),
          icon: Icons.thunderstorm_rounded,
          summary: 'Excess moisture breeds bacteria, flies, and foot-rot. Keep stall floor strictly dry and clean.',
        ),
        const SizedBox(height: 16),

        _buildBreedTipCard(
          title: 'Hoof & Udder Protection for ${widget.animal.name}',
          detail: 'Wet muddy floors soften hooves, leading to interdigital necrobacillosis (Foot-rot). Teat canals stay open longer in humid conditions, increasing subclinical mastitis.',
          badge: 'High Vigilance',
          badgeColor: const Color(0xFF0284C7),
          isDark: isDark,
        ),
        const SizedBox(height: 14),

        Text(
          'Monsoon Health Protocol',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),
        _buildTipTile(
          icon: Icons.cleaning_services_rounded,
          title: 'Slaked Lime Floor Dusting',
          desc: AppLanguage.tr(
            en: 'Sprinkle dry slaked lime on the floor daily to absorb moisture, eliminate fly larvae, and disinfect bacterial puddles.',
            mr: 'Sprinkle dry slaked lime (कळीचा चुना) on the floor daily to absorb moisture, eliminate fly larvae, and disinfect bacterial puddles.',
          ),
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.sanitizer_rounded,
          title: 'Post-Milking Teat Dipping',
          desc: 'Dip all 4 teats in 1% Povidone Iodine solution immediately after every milking. Keep animal standing for 30 minutes after milking.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.grass_rounded,
          title: 'Bloat Prevention with Young Grass',
          desc: 'Excessive feeding of fresh lush rainwater grass causes sudden frothy bloat. Always feed 3-4 kg dry sorghum/wheat straw before green fodder.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.inventory_2_outlined,
          title: 'Aflatoxin Control in Wet Feed',
          desc: 'Keep cattle feed bags dry on wooden pallets. Never feed moldy or clumped concentrate feed to prevent liver toxicity.',
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        _buildChecklistSection('Monsoon Care Checklist', _monsoonChecklist, isDark),
        const SizedBox(height: 16),

        _buildEmergencyCard(
          title: AppLanguage.tr(en: 'First Aid: Acute Bloat', mr: 'First Aid: Acute Bloat (पोटफुगी)'),
          steps: [
            '1. Mix 50 ml turpentine oil with 500 ml edible sweet/mustard oil and drench carefully.',
            '2. Tie a wooden stick horizontally in the animal’s mouth to stimulate continuous chewing and belching.',
            '3. Keep animal’s front legs on higher ground to ease lung pressure.',
            '4. Call vet immediately if severe breathing distress occurs.',
          ],
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildWinterTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      children: [
        _buildHeroBanner(
          season: AppLanguage.tr(en: 'Winter Season (November to February)', mr: 'Winter Season (नोव्हेंबर ते फेब्रुवारी)'),
          temperature: '8°C - 18°C Cold Waves',
          color1: const Color(0xFF4338CA),
          color2: const Color(0xFF6366F1),
          icon: Icons.ac_unit_rounded,
          summary: 'Cold drafts trigger pneumonia in calves and energy diversion from milk production in lactating cows.',
        ),
        const SizedBox(height: 16),

        _buildBreedTipCard(
          title: 'Calf & Cow Winter Insulation',
          detail: 'Calves have poor thermoregulation. Providing dry straw bedding reduces floor chill conduction by 80% and cuts pneumonia mortality.',
          badge: 'Preventive Care',
          badgeColor: const Color(0xFF4338CA),
          isDark: isDark,
        ),
        const SizedBox(height: 14),

        Text(
          'Winter Care Recommendations',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),
        _buildTipTile(
          icon: Icons.curtains_rounded,
          title: 'Windbreak Curtains at Night',
          desc: 'Hang gunny bags or tarpaulin on the north-east side of the shed between 7 PM and 8 AM to block icy nocturnal winds.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.local_fire_department_rounded,
          title: 'Boost Energy Density in Feed',
          desc: 'Animals burn more calories to maintain 38.5°C body heat. Increase crushed maize or oil cakes by 10-15% during peak winter.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.water_drop_rounded,
          title: 'Offer Lukewarm Drinking Water',
          desc: 'Cows drink significantly less water if it is freezing cold, causing reduced milk yield. Provide fresh well water or lukewarm water.',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildTipTile(
          icon: Icons.nature_people_rounded,
          title: 'Avoid Grazing on Cold Dew',
          desc: 'Do not release animals to graze early morning when grass has cold dew drops, which can cause indigestion and hypothermia.',
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        _buildChecklistSection('Winter Routine Checklist', _winterChecklist, isDark),
        const SizedBox(height: 16),

        _buildEmergencyCard(
          title: 'First Aid: Calf Hypothermia / Shivering',
          steps: [
            '1. Vigorously rub calf’s body with dry gunny bags to stimulate blood circulation.',
            '2. Wrap calf in warm blankets or install a safe 100W warming bulb above the pen.',
            '3. Administer warm colostrum or warm milk with 2 spoons of glucose.',
            '4. Prevent wet bedding—change straw immediately when damp.',
          ],
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildHeroBanner({
    required String season,
    required String temperature,
    required Color color1,
    required Color color2,
    required IconData icon,
    required String summary,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      temperature,
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildBreedTipCard({
    required String title,
    required String detail,
    required String badge,
    required Color badgeColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(14),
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
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: isDark ? 0.25 : 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: badgeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFFE2E8F0) : Brand.ink, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildTipTile({
    required IconData icon,
    required String title,
    required String desc,
    required bool isDark,
  }) {
    return Container(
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
              color: isDark ? Brand.darkPale : Brand.pale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: isDark ? const Color(0xFF86EFAC) : Brand.forest, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistSection(String title, Map<String, bool> checklist, bool isDark) {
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
              Icon(Icons.checklist_rounded, size: 20, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...checklist.keys.map(
            (key) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: isDark ? const Color(0xFF4ADE80) : Brand.green,
                  checkColor: Colors.white,
                  title: Text(key, style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFFE2E8F0) : Brand.ink)),
                  value: checklist[key],
                  onChanged: (val) {
                    setState(() {
                      checklist[key] = val ?? false;
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyCard({required String title, required List<String> steps, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.amber.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medical_services_rounded, color: Brand.danger, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                step,
                style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFFE2E8F0) : Brand.ink, height: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
