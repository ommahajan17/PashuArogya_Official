import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({this.showTerms = false, super.key});
  final bool showTerms;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        title: Text(
          showTerms ? 'Terms of Service' : 'DPDP Privacy Notice & Rights',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          // Header Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Brand.pale,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Brand.green.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: Brand.green, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Compliant with Digital Personal Data Protection (DPDP) Act, 2023',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text(
            showTerms
                ? 'PashuArogya Platform Terms'
                : 'Notice of Collection & Data Processing',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Brand.forest,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            showTerms
                ? 'These terms govern your use of the PashuArogya ecosystem connecting livestock farmers, veterinary professionals, and goshala shelters.'
                : 'In accordance with Section 5 of India’s Digital Personal Data Protection Act, 2023, this notice explains the categories of personal data collected, specific purposes, your statutory rights, and grievance redressal.',
            style: const TextStyle(fontSize: 13, height: 1.5, color: Brand.muted),
          ),
          const SizedBox(height: 22),

          if (!showTerms) ...[
            _sectionTitle('1. Data Fiduciary & Identity'),
            _bodyText(
              'PashuArogya operates as a Data Fiduciary under the DPDP Act 2023. We collect only data strictly necessary for preventive animal healthcare, digital health passports, and tele-veterinary consultations.',
            ),

            _sectionTitle('2. Specific, Purpose-Limited Data Collected'),
            _bulletPoint(
              'Account Data: Name, mobile number, village, district, state for identity and service delivery.',
            ),
            _bulletPoint(
              'Livestock Profile: Species, breed, age, sex, weight, permanent Animal ID (e.g. PA-COW-000124), ear-tag details.',
            ),
            _bulletPoint(
              'Health & Clinical Records: Farmer observations, voice descriptions (Marathi, Hindi, English), photos of skin lesions/wounds, short gait videos, veterinarian diagnoses, prescriptions, vaccinations, and deworming logs.',
            ),
            _bulletPoint(
              'Geospatial Data: Approximate location to discover nearby registered veterinarians, Goshalas, and pharmacies, and to detect aggregated community health patterns via PostGIS without exposing individual farm identities.',
            ),

            _sectionTitle('3. Your Statutory Rights as Data Principal'),
            _bodyText(
              'Under Chapter III of the DPDP Act, you have the following enforceable rights:',
            ),
            _bulletPoint(
              'Right to Access & Summary: Request a readable summary of all personal and animal health data processed by PashuArogya.',
            ),
            _bulletPoint(
              'Right to Correction & Updating: Rectify incomplete, outdated, or inaccurate personal or profile information at any time.',
            ),
            _bulletPoint(
              'Right to Erasure (Right to be Forgotten): Request complete deletion of your account and personal identifiers from our systems.',
            ),
            _bulletPoint(
              'Right to Withdraw Consent: Withdraw your consent with the same ease as it was provided. Upon withdrawal, processing of your personal data will cease immediately.',
            ),
            _bulletPoint(
              'Right to Nominate: Appoint another individual to exercise your rights in case of death or incapacity.',
            ),

            _sectionTitle('4. Grievance Redressal Officer (Mandatory)'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Brand.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Brand.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Designated Data Grievance Officer',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Brand.forest,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Officer: Adv. Rajeshwar Sharma (Head of Legal & Compliance)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Email: grievance@pashuarogya.in',
                    style: TextStyle(fontSize: 12, color: Brand.green, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Jurisdiction: Pune, Maharashtra, India',
                    style: TextStyle(fontSize: 12, color: Brand.muted),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Statutory Resolution Timeline: 7 business days from receipt.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.forest),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _bodyText(
              'If your grievance is not resolved satisfactorily by our Grievance Officer within statutory limits, you have the right to file a complaint before the Data Protection Board of India (DPBI).',
            ),
          ] else ...[
            _sectionTitle('1. Decision Support, Not Veterinary Diagnosis'),
            _bodyText(
              'PashuArogya AI health assessments are preliminary decision-support tools and do not substitute examination, clinical judgment, or diagnosis by a qualified, registered veterinary practitioner. AI does not autonomously prescribe medicines, antibiotics, or dosages.',
            ),
            _sectionTitle('2. User Responsibilities & Emergency Care'),
            _bodyText(
              'Livestock owners must seek immediate professional veterinary care for critical, high-risk, or worsening health conditions. Users agree to provide truthful information and not misuse emergency response queues.',
            ),
            _sectionTitle('3. Prescription & Medicine Safety'),
            _bodyText(
              'Only verified veterinary doctors can issue electronic prescriptions. Pharmacies on the platform display availability only and cannot autonomously dispense scheduled veterinary medicines without valid prescriptions.',
            ),
          ],

          const SizedBox(height: 30),
          Center(
            child: Text(
              'PashuArogya Platform • Version 1.0.0 Production',
              style: TextStyle(fontSize: 11, color: Brand.muted.withValues(alpha: 0.8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: Brand.forest,
        ),
      ),
    );
  }

  Widget _bodyText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, height: 1.5, color: Brand.ink),
      ),
    );
  }

  Widget _bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Brand.green, fontWeight: FontWeight.w900)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12.5, height: 1.45, color: Brand.ink),
            ),
          ),
        ],
      ),
    );
  }
}
