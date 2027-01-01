import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_doctor_model.dart';
import 'consultation_screen.dart';
import 'vet_chat_screen.dart';

class VetProfileScreen extends StatefulWidget {
  const VetProfileScreen({required this.vet, super.key});
  final dynamic vet;

  @override
  State<VetProfileScreen> createState() => _VetProfileScreenState();
}

class _VetProfileScreenState extends State<VetProfileScreen> {
  late VetDoctor _doctor;

  @override
  void initState() {
    super.initState();
    _loadDoctor();
  }

  void _loadDoctor() {
    if (widget.vet is VetDoctor) {
      _doctor = widget.vet as VetDoctor;
    } else {
      _doctor = VetDoctorRegistry.instance.getDoctorByName(widget.vet.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          'Doctor Profile',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Brand.forest,
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.share_outlined,
              color: isDark ? Colors.white : Brand.forest,
            ),
            tooltip: 'Share Profile',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sharing ${_doctor.name} profile with dairy farmers...'),
                  backgroundColor: Brand.forest,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: [
          // 1. Profile Header Card
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: isDark ? Brand.darkPale : Brand.pale,
              child: Text(
                () {
                  final parts = _doctor.name
                      .trim()
                      .split(RegExp(r'\s+'))
                      .where((s) => s.isNotEmpty)
                      .toList();
                  if (parts.isEmpty) return 'V';
                  if (parts.length > 1) return parts[1][0].toUpperCase();
                  return parts[0][0].toUpperCase();
                }(),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _doctor.name,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Center(
            child: Text(
              '${_doctor.qualification} • ${_doctor.experienceYears}+ Years Experience',
              style: TextStyle(fontSize: 12.5, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${_doctor.rating} (${_doctor.reviewCount} reviews)',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Brand.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _doctor.isAvailable ? 'Available Now' : 'On Farm Visit',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _doctor.isAvailable ? (isDark ? const Color(0xFF86EFAC) : Brand.green) : const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 2. Action Buttons: Chat (opens WhatsApp-style VetChatScreen!), Audio, Video
          Row(
            children: [
              _actionTile(
                context,
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Chat',
                subtitle: 'WhatsApp Style',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VetChatScreen(doctor: _doctor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _actionTile(
                context,
                icon: Icons.phone_in_talk_rounded,
                label: 'Audio',
                subtitle: 'Direct Call',
                onTap: _showCallDoctorDialog,
              ),
              const SizedBox(width: 8),
              _actionTile(
                context,
                icon: Icons.videocam_rounded,
                label: 'Video',
                subtitle: 'Live Tele-Vet',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConsultationScreen(doctorName: _doctor.name, initialTab: 0),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 3. Fee & Distance Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Consultation Fee', style: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted, fontSize: 11.5)),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '₹${_doctor.fee}',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Distance', style: TextStyle(color: Brand.muted, fontSize: 11.5)),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${_doctor.distanceKm} km away',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Brand.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 4. Registration & Specialization Credentials
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Brand.pale,
                  child: Icon(Icons.verified_user_rounded, color: Brand.green, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Reg No: ${_doctor.registrationNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Brand.forest),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: Brand.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('VCI Verified', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Brand.green)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _doctor.specialization,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: Brand.muted, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 5. About Doctor Section
          const Text(
            'About Doctor',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: Brand.forest,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _doctor.about,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Brand.ink,
            ),
          ),

          const SizedBox(height: 22),

          // 6. CLINIC & HOSPITAL ADDRESS ON MAP SECTION (Requested by User)
          _buildHospitalAndMapSection(),

          const SizedBox(height: 22),

          // 7. DOCTOR REVIEWS & RATINGS SECTION (Requested by User)
          _buildReviewsSection(),

          const SizedBox(height: 22),

          // 8. Start Consultation Now / Call Button
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ConsultationScreen(doctorName: _doctor.name),
              ),
            ),
            icon: const Icon(Icons.video_call_rounded, size: 21),
            label: const Text('Start Live Consultation Now'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Brand.isDark(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Brand.cream,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 20),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 9.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // CLINIC & HOSPITAL ADDRESS ON MAP WIDGET
  Widget _buildHospitalAndMapSection() {
    final isDark = Brand.isDark(context);
    final clinic = _doctor.clinic;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: Brand.forest.withValues(alpha: 0.04),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: const Border(bottom: BorderSide(color: Brand.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Brand.pale,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.local_hospital_rounded, color: Brand.green, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clinic & Hospital Address on Map',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                        ),
                      ),
                      Text(
                        AppLanguage.tr(en: 'Clinic & Hospital Address (Map)', mr: 'दवाखाना व रुग्णालय पत्ता (नकाशावर)'),
                        style: const TextStyle(fontSize: 10.5, color: Brand.muted, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hospital Name & Category
                Text(
                  clinic.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Brand.forest,
                  ),
                ),
                if (!AppLanguage.isEnglish) ...[
                  const SizedBox(height: 2),
                  Text(
                    clinic.marathiName,
                    style: const TextStyle(fontSize: 11.5, color: Brand.muted, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Brand.pale,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    clinic.hospitalType,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Brand.forest),
                  ),
                ),
                const SizedBox(height: 10),

                // Full Address
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_rounded, color: Color(0xFFDC2626), size: 17),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        clinic.address,
                        style: const TextStyle(fontSize: 12, height: 1.35, color: Brand.ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Landmark
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.near_me_outlined, color: Brand.green, size: 15),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Landmark: ${clinic.landmark}',
                        style: const TextStyle(fontSize: 11, color: Brand.muted, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Timings
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.access_time_rounded, color: Brand.forest, size: 15),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Hours: ${clinic.timings}',
                        style: const TextStyle(fontSize: 11, color: Brand.ink, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (clinic.emergencyAvailable) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.emergency_rounded, color: Color(0xFFDC2626), size: 13),
                        SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '24x7 Emergency On-Call & Mobile Ambulance Available',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFDC2626)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // INTERACTIVE / VISUAL MAP CARD
                _buildMapPreviewWidget(clinic),

                const SizedBox(height: 12),

                // Hospital Facilities
                const Text(
                  'Hospital Diagnostic & Clinical Facilities:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Brand.forest),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: clinic.facilities.map((f) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Brand.cream,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Brand.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Brand.green, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            AppLanguage.clean(f),
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Brand.forest),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                // Directions & Call Hospital Buttons
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: () => _showHospitalContactDialog(clinic),
                        icon: const Icon(Icons.phone_in_talk_rounded, size: 15),
                        label: const Text('Call Desk', maxLines: 1, overflow: TextOverflow.ellipsis),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Brand.forest,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                          side: const BorderSide(color: Brand.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton.icon(
                        onPressed: () => _showDirectionsOnMapModal(clinic),
                        icon: const Icon(Icons.directions_rounded, size: 17),
                        label: Text(AppLanguage.tr(en: 'Get Directions', mr: 'रस्ता दाखवा'), maxLines: 1, overflow: TextOverflow.ellipsis),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Visual Map Card with route, hospital pin, farm location, distance tag
  Widget _buildMapPreviewWidget(VetClinicInfo clinic) {
    return GestureDetector(
      onTap: () => _showDirectionsOnMapModal(clinic),
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Brand.border),
          color: const Color(0xFFE8ECE9),
        ),
        child: Stack(
          children: [
            CustomPaint(
              size: const Size(double.infinity, 160),
              painter: _MapRoadsPainter(),
            ),

            // Farmer Pin
            Positioned(
              left: 24,
              bottom: 22,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 14),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                    ),
                    child: const Text('Your Farm', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                  ),
                ],
              ),
            ),

            // Hospital Pin
            Positioned(
              right: 30,
              top: 20,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFDC2626).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 16),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                    ),
                    child: Text(
                      clinic.name.split(' ').first,
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFFDC2626)),
                    ),
                  ),
                ],
              ),
            ),

            // Top Badge with Distance & Travel Time
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.directions_car_rounded, color: Brand.green, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${clinic.distanceKm} km • ${clinic.travelEstimate}',
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Brand.forest),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Right Map Tap Hint
            Positioned(
              bottom: 6,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.open_in_new_rounded, color: Colors.white, size: 11),
                    SizedBox(width: 3),
                    Text('GPS Route', style: TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // REVIEWS & RATINGS SECTION
  Widget _buildReviewsSection() {
    final isDark = Brand.isDark(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Doctor Reviews & Ratings',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  Text(
                    AppLanguage.tr(en: 'Farmer Feedback & Reviews', mr: 'शेतकरी अभिप्राय व अनुभव'),
                    style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _openWriteReviewModal,
              icon: const Icon(Icons.rate_review_outlined, size: 14),
              label: const Text('Write Review'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Rating Summary Card with Star Breakdown
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Brand.cream,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Big rating score
                  Column(
                    children: [
                      Text(
                        _doctor.rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (i) {
                          final starVal = i + 1;
                          return Icon(
                            starVal <= _doctor.rating.round()
                                ? Icons.star_rounded
                                : (starVal - _doctor.rating < 1 ? Icons.star_half_rounded : Icons.star_outline_rounded),
                            color: const Color(0xFFF59E0B),
                            size: 15,
                          );
                        }),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_doctor.reviewCount} Reviews',
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),

                  // Rating Bars (5 to 1)
                  Expanded(
                    child: Column(
                      children: [5, 4, 3, 2, 1].map((stars) {
                        final count = _doctor.ratingDistribution[stars] ?? 0;
                        final ratio = _doctor.reviewCount > 0 ? count / _doctor.reviewCount : 0.0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1.5),
                          child: Row(
                            children: [
                              Text('$stars★', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: isDark ? Brand.darkMuted : Brand.muted)),
                              const SizedBox(width: 4),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 5,
                                    backgroundColor: isDark ? Brand.darkSurface : Colors.white,
                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 20,
                                child: Text(
                                  '$count',
                                  textAlign: TextAlign.end,
                                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: isDark ? Brand.darkMuted : Brand.muted),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: isDark ? Brand.darkBorder : Brand.border),
              const SizedBox(height: 6),

              // Highlight Tags
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  _ratingPill('⚡ 98% Recovery Rate', isDark),
                  _ratingPill('💰 Fair Consultation Fee', isDark),
                  _ratingPill('🐄 Cattle Specialist', isDark),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // List of Farmer Reviews
        ..._doctor.reviews.map((rev) => _buildReviewCard(rev, isDark)),
      ],
    );
  }

  Widget _ratingPill(String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
        ),
      ),
    );
  }

  Widget _buildReviewCard(VetReview rev, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reviewer Header
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                child: Text(
                  rev.farmerName.substring(0, 1),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            rev.farmerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                          ),
                        ),
                        if (rev.verified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded, color: Brand.green, size: 13),
                        ],
                      ],
                    ),
                    Text(
                      '${rev.farmerLocation} • ${rev.date}',
                      style: TextStyle(fontSize: 10.5, color: isDark ? Brand.darkMuted : Brand.muted),
                    ),
                  ],
                ),
              ),
              // Stars
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  return Icon(
                    i < rev.rating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 14,
                  );
                }),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Animal and Treatment Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : Brand.cream,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '${rev.animalType} • ${rev.treatment}',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
            ),
          ),

          const SizedBox(height: 6),

          // Review Comment
          Text(
            rev.comment,
            style: TextStyle(fontSize: 12, height: 1.35, color: isDark ? const Color(0xFFE2E8F0) : Brand.ink),
          ),

          const SizedBox(height: 6),

          // Verified Farmer label & Helpful action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Brand.green, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    AppLanguage.tr(en: 'Verified Farmer', mr: 'पडताळणी झालेले शेतकरी'),
                    style: TextStyle(fontSize: 9.5, color: isDark ? const Color(0xFF86EFAC) : Brand.green, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.thumb_up_alt_outlined, color: isDark ? Brand.darkMuted : Brand.muted, size: 12),
                  const SizedBox(width: 3),
                  Text('${rev.likesCount} Helpful', style: TextStyle(fontSize: 10, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // WRITE REVIEW MODAL
  void _openWriteReviewModal() {
    double selectedRating = 5.0;
    final nameController = TextEditingController(text: 'Ramesh Jadhav');
    final locationController = TextEditingController(text: 'Khed (Wafgaon)');
    final animalController = TextEditingController(text: 'Gir Cross Cow (Tag #7801)');
    final treatmentController = TextEditingController(text: 'Mastitis & Fever Treatment');
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              color: isDark ? Brand.darkCard : Brand.cream,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      Text(
                        'Rate & Review ${_doctor.name}',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest),
                      ),
                      Text(
                        'Share your experience to help fellow dairy farmers in your taluka.',
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                      const SizedBox(height: 16),

                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(5, (index) {
                            final star = index + 1;
                            return IconButton(
                              iconSize: 32,
                              icon: Icon(
                                star <= selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: const Color(0xFFF59E0B),
                              ),
                              onPressed: () {
                                setModalState(() => selectedRating = star.toDouble());
                              },
                            );
                          }),
                        ),
                      ),
                      Center(
                        child: Text(
                          '${selectedRating.toInt()} / 5 Stars',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      TextField(
                        controller: animalController,
                        style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                        decoration: InputDecoration(
                          labelText: AppLanguage.tr(
                            en: 'Animal Type (e.g. HF Cow, Murrah Buffalo)',
                            mr: 'Animal Type (उदा. HF गाय, मुऱ्हा म्हैस)',
                          ),
                          labelStyle: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                          filled: true,
                          fillColor: isDark ? Brand.darkSurface : Brand.cream,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextField(
                        controller: treatmentController,
                        style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                        decoration: InputDecoration(
                          labelText: AppLanguage.tr(
                            en: 'Condition / Treatment (e.g. Mastitis, Vaccine)',
                            mr: 'Condition / Treatment (उदा. स्तनदाह, लंपी लस)',
                          ),
                          labelStyle: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                          filled: true,
                          fillColor: isDark ? Brand.darkSurface : Brand.cream,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextField(
                        controller: commentController,
                        maxLines: 3,
                        style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                        decoration: InputDecoration(
                          labelText: AppLanguage.tr(
                            en: 'Your Review...',
                            mr: 'आपला अभिप्राय...',
                          ),
                          hintText: 'Describe response time, treatment quality, fees, and animal recovery...',
                          labelStyle: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                          hintStyle: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                          filled: true,
                          fillColor: isDark ? Brand.darkSurface : Brand.cream,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        ),
                      ),
                      const SizedBox(height: 16),

                      ElevatedButton.icon(
                        onPressed: () {
                          if (commentController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please write your review feedback.')),
                            );
                            return;
                          }

                          final existsInRegistry =
                              VetDoctorRegistry.instance.getDoctorById(
                                _doctor.id,
                              ) !=
                              null;
                          if (!existsInRegistry) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Verified doctor reviews are not yet supported by the server.',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          VetDoctorRegistry.instance.submitReview(
                            doctorId: _doctor.id,
                            farmerName: nameController.text.trim(),
                            farmerLocation: locationController.text.trim(),
                            rating: selectedRating,
                            animalType: animalController.text.trim(),
                            treatment: treatmentController.text.trim(),
                            comment: commentController.text.trim(),
                          );

                          Navigator.pop(ctx);
                          setState(() {
                            _loadDoctor();
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Review submitted successfully! Thank you for helping farmers.'),
                              backgroundColor: Brand.forest,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(AppLanguage.tr(en: 'Submit Review', mr: 'अभिप्राय नोंदवा')),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // DIRECTIONS & MAP MODAL
  void _showDirectionsOnMapModal(VetClinicInfo clinic) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return Container(
          color: isDark ? Brand.darkCard : Brand.cream,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Brand.green.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.directions_rounded, color: Brand.green, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Route to Veterinary Hospital',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest),
                          ),
                          Text(
                            '${clinic.distanceKm} km • ${clinic.travelEstimate}',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Brand.green),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Step-by-step route directions
                _routeStep(step: '1', title: 'Start from Wafgaon Dairy Farm', subtitle: 'Head North towards Khed-Alandi Bypass Road (800m)', isDark: isDark),
                _routeStep(step: '2', title: 'Take APMC Kisan Mandi Road', subtitle: 'Turn left at Taluka Dudh Sangh Chilling Gate (900m)', isDark: isDark),
                _routeStep(step: '3', title: 'Arrive at Pashu Sanjeevani Polyclinic', subtitle: 'Shop No. 4-6, Ground Floor, opposite Dairy Cooperative.', isDark: isDark),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkSurface : Brand.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.gps_fixed_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.forest, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('GPS Coordinates', style: TextStyle(fontSize: 10.5, color: isDark ? Brand.darkMuted : Brand.muted)),
                            Text('${clinic.latitude}° N, ${clinic.longitude}° E', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Opening Google Maps route to ${clinic.name}...'),
                        backgroundColor: Brand.forest,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                  icon: const Icon(Icons.navigation_rounded, size: 17),
                  label: Text(AppLanguage.tr(en: 'Open in Google Maps', mr: 'नकाशा उघडा')),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _routeStep({required String step, required String title, required String subtitle, required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: isDark ? Brand.darkPale : Brand.pale,
            child: Text(step, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: isDark ? const Color(0xFF86EFAC) : Brand.forest)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest)),
                Text(subtitle, style: TextStyle(fontSize: 10.5, color: isDark ? Brand.darkMuted : Brand.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHospitalContactDialog(VetClinicInfo clinic) {
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.local_hospital_rounded, color: Brand.green, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Hospital Desk Phone',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(clinic.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: isDark ? Colors.white : Brand.forest)),
            const SizedBox(height: 5),
            Text('Reception: ${clinic.landlineContact}', style: TextStyle(fontSize: 12.5, color: isDark ? Brand.darkText : Brand.ink)),
            Text('Emergency Unit: ${clinic.emergencyContact}', style: const TextStyle(fontSize: 12.5, color: Color(0xFFDC2626), fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Address: ${clinic.address}', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: isDark ? Brand.darkMuted : Brand.ink, fontWeight: FontWeight.w700)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Calling hospital desk at ${clinic.landlineContact}...'),
                  backgroundColor: Brand.forest,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            icon: const Icon(Icons.call_rounded, size: 16),
            label: const Text('Call Desk Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  void _showCallDoctorDialog() {
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.phone_in_talk_rounded, color: Brand.green, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Call Veterinarian',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Doctor: ${_doctor.name}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: isDark ? Colors.white : Brand.forest)),
            const SizedBox(height: 4),
            Text('Direct Mobile: ${_doctor.phone}', style: TextStyle(fontSize: 12.5, color: isDark ? Brand.darkMuted : Brand.muted)),
            const SizedBox(height: 4),
            Text('Hospital: ${_doctor.clinic.name}', style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkSurface : Brand.cream,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Text(
                'Direct phone consultation for livestock emergencies, feed advice and barn visits.',
                style: TextStyle(fontSize: 10.5, color: isDark ? const Color(0xFF86EFAC) : Brand.forest, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: isDark ? Brand.darkMuted : Brand.ink, fontWeight: FontWeight.w700)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Calling ${_doctor.name} (${_doctor.phone})...'),
                  backgroundColor: Brand.forest,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            icon: const Icon(Icons.call_rounded, size: 16),
            label: const Text('Call Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter to draw stylized map roads, rivers and route line
class _MapRoadsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF1F5F0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // River / canal curve
    final riverPaint = Paint()
      ..color = const Color(0xFFCFE4F6)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.1, size.width, size.height * 0.4);
    canvas.drawPath(riverPath, riverPaint);

    // Road network
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;
    final roadBorder = Paint()
      ..color = const Color(0xFFD4DDD4)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;

    final road1 = Path()
      ..moveTo(0, size.height * 0.65)
      ..lineTo(size.width, size.height * 0.45);

    final road2 = Path()
      ..moveTo(size.width * 0.35, 0)
      ..lineTo(size.width * 0.55, size.height);

    canvas.drawPath(road1, roadBorder);
    canvas.drawPath(road1, roadPaint);
    canvas.drawPath(road2, roadBorder);
    canvas.drawPath(road2, roadPaint);

    // Highlighted Driving Route (Farmer -> Hospital)
    final routePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(40, size.height - 35)
      ..lineTo(size.width * 0.35, size.height * 0.6)
      ..lineTo(size.width * 0.55, size.height * 0.48)
      ..lineTo(size.width - 45, 40);

    canvas.drawPath(routePath, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
