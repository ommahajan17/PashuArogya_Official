import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../animals/animal_profile_screen.dart';
import '../community/community_alerts_screen.dart';
import '../goshala/goshala_screen.dart';
import '../milk/milk_nutrition_screen.dart';
import '../notifications/notifications_screen.dart';
import '../preventive/preventive_screen.dart';
import '../vet/find_vet_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.state,
    required this.onNavigate,
    super.key,
  });

  final AppState state;
  final ValueChanged<int> onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  final AnimalsController _animalsController = AnimalsController();

  @override
  void initState() {
    super.initState();
    _animalsController.addListener(_onDataChanged);
    widget.state.addListener(_onDataChanged);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _animController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animalsController.refreshFromBackend();
      }
    });
  }

  void _onDataChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.removeListener(_onDataChanged);
      widget.state.addListener(_onDataChanged);
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    _animalsController.removeListener(_onDataChanged);
    _animalsController.addListener(_onDataChanged);
    widget.state.removeListener(_onDataChanged);
    widget.state.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onDataChanged);
    widget.state.removeListener(_onDataChanged);
    _animController.dispose();
    super.dispose();
  }

  bool get _isMarathi {
    final l = widget.state.language.toLowerCase();
    return l.contains('मराठी') || l.contains('marathi');
  }

  bool get _isHindi {
    final l = widget.state.language.toLowerCase();
    return l.contains('हिन्द') || l.contains('हिंदी') || l.contains('hindi');
  }

  String _tr({required String en, required String mr, required String hi}) {
    if (_isMarathi) return mr;
    if (_isHindi) return hi;
    return en;
  }

  String _translateSpecies(String species) {
    final s = species.toLowerCase();
    if (s.contains('cow')) return _tr(en: 'Cow', mr: 'गाय', hi: 'गाय');
    if (s.contains('buffalo')) return _tr(en: 'Buffalo', mr: 'म्हैस', hi: 'भैंस');
    if (s.contains('goat')) return _tr(en: 'Goat', mr: 'शेळी', hi: 'बकरी');
    if (s.contains('sheep')) return _tr(en: 'Sheep', mr: 'मेंढी', hi: 'भेड़');
    return species;
  }

  String _translateGender(String gender) {
    final g = gender.toLowerCase();
    if (g.contains('female')) return _tr(en: 'Female', mr: 'मादी', hi: 'मादा');
    if (g.contains('male')) return _tr(en: 'Male', mr: 'नर', hi: 'नर');
    return gender;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final name = state.resolvedUserName;
    final animals = _animalsController.animals;
    final totalAnimals = animals.length;
    final healthyCount = _animalsController.healthyCount;
    final attentionCount = _animalsController.attentionCount;
    final farmCapacity = _animalsController.farmCapacity;
    final bool isAllHealthy = totalAnimals > 0 && attentionCount == 0;
    final bool hasAttention = totalAnimals > 0 && attentionCount > 0;
    final bool isEmptyHerd = totalAnimals == 0;

    final bool isDark = Brand.isDark(context);
    final Color herdBgColor = hasAttention
        ? (isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7))
        : (isDark ? Brand.darkCard : Brand.pale);
    final Color herdBorderColor = hasAttention
        ? const Color(0xFFF59E0B).withValues(alpha: 0.45)
        : (isDark ? Brand.darkBorder : Brand.green.withValues(alpha: 0.22));
    final Color herdIconColor = hasAttention
        ? const Color(0xFFF59E0B)
        : (isDark ? const Color(0xFF4ADE80) : Brand.green);
    final IconData herdIcon = isEmptyHerd
        ? Icons.pets_rounded
        : (hasAttention ? Icons.healing_rounded : Icons.shield_rounded);

    final String herdTitle = isEmptyHerd
        ? _tr(
            en: 'Herd Health: 0/$farmCapacity Registered',
            mr: 'कळप आरोग्य: ०/$farmCapacity नोंदणीकृत',
            hi: 'झुंड स्वास्थ्य: 0/$farmCapacity पंजीकृत',
          )
        : _tr(
            en: 'Herd Health: $healthyCount/$totalAnimals Healthy',
            mr: 'कळप आरोग्य: $healthyCount/$totalAnimals निरोगी',
            hi: 'झुंड स्वास्थ्य: $healthyCount/$totalAnimals स्वस्थ',
          );

    final String herdSubtitle = isEmptyHerd
        ? _tr(
            en: 'Add cattle records to monitor live health & triage',
            mr: 'थेट आरोग्य तपासणीसाठी गुरांची नोंदणी करा',
            hi: 'स्वास्थ्य निगरानी के लिए पशुओं का विवरण जोड़ें',
          )
        : (isAllHealthy
            ? _tr(
                en: 'All $totalAnimals livestock in optimal condition (100%)',
                mr: 'सर्व $totalAnimals जनावरे निरोगी व उत्तम स्थितीत (१००%)',
                hi: 'सभी $totalAnimals मवेशी पूर्णतः स्वस्थ हैं (100%)',
              )
            : _tr(
                en: '$attentionCount cattle requires veterinary attention',
                mr: '$attentionCount जनावरास पशुवैद्यकीय काळजी आवश्यक',
                hi: '$attentionCount पशु को चिकित्सीय देखभाल की आवश्यकता',
              ));

    final String herdBadgeText = isEmptyHerd
        ? _tr(en: '+ Add Cattle', mr: '+ जनावर जोडा', hi: '+ पशु जोड़ें')
        : (isAllHealthy
            ? _tr(en: '100% Fit', mr: '१००% सुदृढ', hi: '100% स्वस्थ')
            : _tr(
                en: '$attentionCount Attention',
                mr: '$attentionCount लक्ष द्या',
                hi: '$attentionCount ध्यान दें',
              ));

    final Color herdBadgeBg = hasAttention
        ? (isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A))
        : (isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.15));
    final Color herdBadgeTextColor = hasAttention
        ? const Color(0xFFFDE68A)
        : (isDark ? const Color(0xFF86EFAC) : Brand.forest);

    return SafeArea(
      child: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            children: [
              // Top Brand Header with Farmer Location & Verified Badge
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Brand.pale,
                      shape: BoxShape.circle,
                      border: Border.all(color: Brand.green.withValues(alpha: 0.25), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Brand.forest.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/pashuarogya_logo.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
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
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Brand.green,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                (state.district != null && state.district!.isNotEmpty)
                                    ? '${state.district}, Maharashtra'
                                    : _tr(
                                        en: 'Verified Farm Account',
                                        mr: 'प्रमाणित शेतकरी खाते',
                                        hi: 'सत्यापित किसान खाता',
                                      ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Brand.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_tr(en: "Namaste", mr: "नमस्कार", hi: "नमस्ते")}, $name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Notifications Icon Button
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                      ),
                      icon: Icon(Icons.notifications_none_rounded, color: isDark ? Colors.white : Brand.forest, size: 22),
                      style: IconButton.styleFrom(
                        backgroundColor: isDark ? Brand.darkSurface : Brand.cream,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Auto-Rotating 3-Slide Feature Carousel
              _DashboardHeroCarousel(
                onNavigate: widget.onNavigate,
                language: widget.state.language,
              ),

              const SizedBox(height: 16),

              // Dynamic Herd Health Triage Bar (Accurately Reflects Live Animal Records)
              InkWell(
                onTap: () => widget.onNavigate(1),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: herdBgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: herdBorderColor),
                    boxShadow: [
                      BoxShadow(
                        color: herdIconColor.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: herdIconColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(herdIcon, color: herdIconColor, size: 20),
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
                                    herdTitle,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: herdBadgeBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    herdBadgeText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: herdBadgeTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              herdSubtitle,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 11,
                                color: hasAttention ? const Color(0xFFF59E0B) : (isDark ? Brand.darkMuted : Brand.muted),
                                fontWeight: hasAttention ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios_rounded, color: herdIconColor, size: 14),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Section Title
              Text(
                _tr(en: 'Quick Services', mr: 'त्वरित सेवा', hi: 'त्वरित सेवाएं'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                ),
              ),
              const SizedBox(height: 12),

              // 2x4 Interactive Spring-Tap Grid with ZERO Overflow
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.08,
                children: [
                  _SpringActionCard(
                    icon: Icons.health_and_safety_rounded,
                    title: _tr(en: 'AI Health Check', mr: 'एआय आरोग्य तपासणी', hi: 'एआई स्वास्थ्य जांच'),
                    subtitle: _tr(en: 'Scan & symptoms', mr: 'स्कॅन व लक्षणे', hi: 'स्कैन व लक्षण'),
                    color: Brand.green,
                    badgeText: _tr(en: 'Instant', mr: 'त्वरित', hi: 'तुरंत'),
                    onTap: () => widget.onNavigate(2),
                  ),
                  _SpringActionCard(
                    icon: Icons.pets_rounded,
                    title: _tr(en: 'My Animals', mr: 'माझे पशुधन', hi: 'मेरे पशु'),
                    subtitle: _tr(en: 'Passports & tags', mr: 'पासपोर्ट व टॅग्ज', hi: 'पासपोर्ट व टैग'),
                    color: const Color(0xFFC2611A),
                    onTap: () => widget.onNavigate(1),
                  ),
                  _SpringActionCard(
                    icon: Icons.local_pharmacy_rounded,
                    title: _tr(en: 'Medical Stores', mr: 'औषध दुकाने', hi: 'दवा की दुकानें'),
                    subtitle: _tr(en: 'Order medicine', mr: 'औषधे ऑर्डर करा', hi: 'दवाएं ऑर्डर करें'),
                    color: const Color(0xFF059669),
                    badgeText: _tr(en: 'Order', mr: 'ऑर्डर', hi: 'ऑर्डर'),
                    onTap: () => widget.onNavigate(3),
                  ),
                  _SpringActionCard(
                    icon: Icons.medical_services_rounded,
                    title: _tr(en: 'Find Veterinarian', mr: 'पशुवैद्यकीय डॉक्टर', hi: 'पशु चिकित्सक'),
                    subtitle: _tr(en: 'Nearby doctors', mr: 'जवळचे डॉक्टर', hi: 'निकटतम डॉक्टर'),
                    color: const Color(0xFF7C3AED),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FindVetScreen()),
                    ),
                  ),
                  _SpringActionCard(
                    icon: Icons.home_work_rounded,
                    title: _tr(en: 'Nearby Goshala', mr: 'जवळची गोशाळा', hi: 'निकटतम गौशाला'),
                    subtitle: _tr(en: 'Shelter & care', mr: 'आश्रय व काळजी', hi: 'आश्रय व देखभाल'),
                    color: const Color(0xFFD97706),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => GoshalaScreen(state: widget.state)),
                    ),
                  ),
                  _SpringActionCard(
                    icon: Icons.shield_rounded,
                    title: _tr(en: 'Preventive Care', mr: 'प्रतिबंधक लस', hi: 'निवारक देखभाल'),
                    subtitle: _tr(en: 'Vaccine calendar', mr: 'लसीकरण वेळापत्रक', hi: 'टीकाकरण कैलेंडर'),
                    color: const Color(0xFF2563EB),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PreventiveCareScreen()),
                    ),
                  ),
                  _SpringActionCard(
                    icon: Icons.water_drop_rounded,
                    title: _tr(en: 'Milk & Nutrition', mr: 'दूध व पोषण', hi: 'दूध और पोषण'),
                    subtitle: _tr(en: 'Yield & feed log', mr: 'उत्पादन व चारा नोंद', hi: 'उत्पादन व चारा लॉग'),
                    color: const Color(0xFF0D9488),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MilkNutritionScreen()),
                    ),
                  ),
                  _SpringActionCard(
                    icon: Icons.notifications_active_rounded,
                    title: _tr(en: 'Community Alerts', mr: 'गाव समुदाय सूचना', hi: 'समुदाय अलर्ट'),
                    subtitle: _tr(en: 'Outbreak radar', mr: 'साथरोग सूचना', hi: 'प्रकोप अलर्ट'),
                    color: const Color(0xFFDC2626),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CommunityAlertsScreen(
                          appState: widget.state,
                          farmerName: name,
                          farmerVillage: widget.state.village,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Your Animals Snapshot with Hero Tap
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tr(
                      en: 'Your Livestock Roster',
                      mr: 'आपले पशुधन यादी',
                      hi: 'आपकी पशुधन सूची',
                    ),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigate(1),
                    child: Text(
                      _tr(en: 'View All', mr: 'सर्व पहा', hi: 'सभी देखें'),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF4ADE80) : Brand.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              if (animals.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkCard : Brand.cream,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.pets_rounded, size: 38, color: isDark ? const Color(0xFF4ADE80) : Brand.green),
                      const SizedBox(height: 8),
                      Text(
                        _tr(
                          en: 'No animals registered yet',
                          mr: 'अद्याप जनावरांची नोंदणी केलेली नाही',
                          hi: 'अभी तक कोई पशु पंजीकृत नहीं है',
                        ),
                        style: TextStyle(fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr(
                          en: 'Add your cattle records to track passports, health and daily milk yield',
                          mr: 'आरोग्य, लस आणि दुग्ध नोंदींसाठी जनावरांची नोंद करा',
                          hi: 'स्वास्थ्य, टीकाकरण और दूध उत्पादन रिकॉर्ड के लिए अपने पशु जोड़ें',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => widget.onNavigate(1),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(
                          _tr(en: 'Add Your First Animal', mr: 'पहिले जनावर जोडा', hi: 'पहला पशु जोड़ें'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...animals.take(3).map((animal) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AnimalProfileScreen(animal: animal),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkCard : Brand.cream,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                          boxShadow: [
                            BoxShadow(
                              color: Brand.forest.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                'assets/images/dashboard_reference.png',
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 14),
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
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: isDark ? Colors.white : Brand.forest,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '(${animal.breed})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_translateSpecies(animal.species)} • ${animal.age} • ${_translateGender(animal.gender)}',
                                    style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: animal.isHealthy
                                    ? (isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12))
                                    : (isDark ? const Color(0xFF451A03) : Brand.amber.withValues(alpha: 0.15)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                animal.isHealthy
                                    ? _tr(en: 'Healthy', mr: 'निरोगी', hi: 'स्वस्थ')
                                    : _tr(en: 'Attention', mr: 'लक्ष द्या', hi: 'ध्यान दें'),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: animal.isHealthy
                                      ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                                      : const Color(0xFFF59E0B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 16),

              // Clinical Decision Support Disclaimer
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFFB45309).withValues(alpha: 0.4) : const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _tr(
                          en: 'PashuArogya AI is an assistive decision-support tool. Always consult a registered veterinarian for prescriptions and surgical care.',
                          mr: 'पशुआरोग्य एआय हे एक सहाय्यक निर्णय-समर्थन साधन आहे. औषधे आणि शस्त्रक्रियेसाठी नेहमी नोंदणीकृत पशुवैद्यकीय डॉक्टरांचा सल्ला घ्या.',
                          hi: 'पशुआरोग्य एआई एक सहायक निर्णय उपकरण है। नुस्खे और सर्जरी के लिए हमेशा पंजीकृत पशु चिकित्सक से परामर्श लें।',
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpringActionCard extends StatefulWidget {
  const _SpringActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.badgeText,
  });

  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  final String? badgeText;

  @override
  State<_SpringActionCard> createState() => _SpringActionCardState();
}

class _SpringActionCardState extends State<_SpringActionCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pressController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
    lowerBound: 0.0,
    upperBound: 0.04,
  );

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    _pressController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _pressController.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return AnimatedBuilder(
      animation: _pressController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 - _pressController.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            boxShadow: isDark
                ? []
                : [
                    BoxShadow(
                      color: Brand.forest.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 18),
                  ),
                  if (widget.badgeText != null)
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: widget.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.badgeText!,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: widget.color,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.title,
                  maxLines: 1,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, color: isDark ? Brand.darkMuted : Brand.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeroCarousel extends StatefulWidget {
  const _DashboardHeroCarousel({
    required this.onNavigate,
    required this.language,
  });
  final ValueChanged<int> onNavigate;
  final String language;

  @override
  State<_DashboardHeroCarousel> createState() => _DashboardHeroCarouselState();
}

class _DashboardHeroCarouselState extends State<_DashboardHeroCarousel> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;
  bool _isUserInteracting = false;

  bool get _isMarathi {
    final l = widget.language.toLowerCase();
    return l.contains('मराठी') || l.contains('marathi');
  }

  bool get _isHindi {
    final l = widget.language.toLowerCase();
    return l.contains('हिन्द') || l.contains('हिंदी') || l.contains('hindi');
  }

  List<_HeroSlideData> get _slides {
    if (_isMarathi) {
      return const [
        _HeroSlideData(
          tag: 'एआय प्रतिबंधक सुविधा',
          title: 'निरोगी पशुधन\nसमृद्ध शेतकरी',
          subtitle: 'कासदाह, ताप आणि लंगडेपणासाठी थेट एआय कॅमेरा स्कॅन',
          imagePath: 'assets/images/onboarding_preventive_care.png',
          icon: Icons.bolt_rounded,
          navIndex: 2,
        ),
        _HeroSlideData(
          tag: '२४/७ पशुवैद्यकीय सेवा',
          title: 'तज्ज्ञ डॉक्टर\nआपल्या गोठ्यात',
          subtitle: 'परवानाधारक डॉक्टरांसोबत थेट व्हिडिओ सल्ला व आपत्कालीन सेवा',
          imagePath: 'assets/images/onboarding_healthier_animals.png',
          icon: Icons.support_agent_rounded,
          isFindVet: true,
        ),
        _HeroSlideData(
          tag: 'डिजिटल पशुधन पासपोर्ट',
          title: 'पशु आधार\nआणि लस वेळापत्रक',
          subtitle: 'आरएफआयडी टॅग, लस दिनदर्शिका व दैनंदिन दूध उत्पादन',
          imagePath: 'assets/images/onboarding_better_care.png',
          icon: Icons.badge_outlined,
          navIndex: 1,
        ),
      ];
    } else if (_isHindi) {
      return const [
        _HeroSlideData(
          tag: 'एआई निवारक प्रणाली',
          title: 'स्वस्थ पशु\nसशक्त किसान',
          subtitle: 'थनैला, बुखार और लंगड़ापन के लिए रीयल-टाइम एआई कैमरा स्कैन',
          imagePath: 'assets/images/onboarding_preventive_care.png',
          icon: Icons.bolt_rounded,
          navIndex: 2,
        ),
        _HeroSlideData(
          tag: '24/7 पशु चिकित्सक हेल्पलाइन',
          title: 'विशेषज्ञ डॉक्टर\nआपके बाड़े में',
          subtitle: 'लाइसेंस प्राप्त पशु चिकित्सकों के साथ सीधा वीडियो परामर्श',
          imagePath: 'assets/images/onboarding_healthier_animals.png',
          icon: Icons.support_agent_rounded,
          isFindVet: true,
        ),
        _HeroSlideData(
          tag: 'डिजिटल पशुधन पासपोर्ट',
          title: 'पशु आधार\nऔर टीकाकरण समयरेखा',
          subtitle: 'आरएफआईडी टैग, टीका कैलेंडर और दैनिक दूध रिकॉर्ड',
          imagePath: 'assets/images/onboarding_better_care.png',
          icon: Icons.badge_outlined,
          navIndex: 1,
        ),
      ];
    }
    return const [
      _HeroSlideData(
        tag: 'AI PREVENTIVE SUITE',
        title: 'Healthy Animals\nStronger Farmers',
        subtitle: 'AI scans for mastitis, fever & lameness',
        imagePath: 'assets/images/onboarding_preventive_care.png',
        icon: Icons.bolt_rounded,
        navIndex: 2,
      ),
      _HeroSlideData(
        tag: '24/7 TELE-VET HOTLINE',
        title: 'Expert Doctors\nAt Your Barn',
        subtitle: 'Video triage & emergency vet care',
        imagePath: 'assets/images/onboarding_healthier_animals.png',
        icon: Icons.support_agent_rounded,
        isFindVet: true,
      ),
      _HeroSlideData(
        tag: 'DIGITAL LIVESTOCK PASSPORT',
        title: 'Pashu Aadhaar\n& Vaccine Timeline',
        subtitle: 'RFID tags, vaccine calendar & milk logs',
        imagePath: 'assets/images/onboarding_better_care.png',
        icon: Icons.badge_outlined,
        navIndex: 1,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_isUserInteracting || !mounted) return;
      final next = (_currentPage + 1) % _slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onSlideTap(int index) {
    final slide = _slides[index];
    if (slide.isFindVet) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const FindVetScreen()));
    } else if (slide.navIndex != null) {
      widget.onNavigate(slide.navIndex!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 185,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Brand.forest.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Listener(
              onPointerDown: (_) => _isUserInteracting = true,
              onPointerUp: (_) => _isUserInteracting = false,
              onPointerCancel: (_) => _isUserInteracting = false,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final item = _slides[index];
                  return InkWell(
                    onTap: () => _onSlideTap(index),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          item.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Brand.forest,
                            child: const Center(
                              child: Icon(Icons.pets, color: Colors.white24, size: 48),
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Brand.forest.withValues(alpha: 0.96),
                                Brand.forest.withValues(alpha: 0.55),
                                Colors.black.withValues(alpha: 0.15),
                              ],
                              stops: const [0.0, 0.65, 1.0],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(item.icon, color: const Color(0xFFFFFBEB), size: 13),
                                    const SizedBox(width: 5),
                                    Text(
                                      item.tag,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.subtitle,
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.90),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isSelected = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3.5),
              height: 6,
              width: isSelected ? 22 : 6,
              decoration: BoxDecoration(
                color: isSelected
                    ? Brand.green
                    : Brand.forest.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(12),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HeroSlideData {
  const _HeroSlideData({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.icon,
    this.navIndex,
    this.isFindVet = false,
  });

  final String tag;
  final String title;
  final String subtitle;
  final String imagePath;
  final IconData icon;
  final int? navIndex;
  final bool isFindVet;
}
