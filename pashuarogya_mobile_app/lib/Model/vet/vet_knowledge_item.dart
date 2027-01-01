import 'package:material_ui/material_ui.dart';

/// Clinical Knowledge Base Item containing disease information,
/// veterinary treatment protocols, prevention/vaccination guidelines,
/// and clinical examination video with audio.
class VetKnowledgeItem {
  const VetKnowledgeItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category, // 'Diseases', 'Treatment', 'Prevention', 'Guidelines'
    required this.species,
    required this.pathogen,
    required this.severity,
    required this.videoTitle,
    required this.videoDescription,
    required this.videoAssetPath,
    this.videoNetworkUrl,
    required this.symptoms,
    required this.diagnosis,
    required this.treatment,
    required this.prevention,
    required this.statutoryGuidelines,
    this.govtAuthority,
    this.circularNumber,
    this.issuedDate,
    this.isNewDiseaseGuideline = false,
    this.quarantineAndReporting = const [],
    this.icon = Icons.medical_services_rounded,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String species;
  final String pathogen;
  final String severity;
  final String videoTitle;
  final String videoDescription;
  final String videoAssetPath;
  final String? videoNetworkUrl;
  final List<String> symptoms;
  final String diagnosis;
  final List<ClinicalTreatmentStep> treatment;
  final List<String> prevention;
  final String statutoryGuidelines;
  final String? govtAuthority;
  final String? circularNumber;
  final String? issuedDate;
  final bool isNewDiseaseGuideline;
  final List<String> quarantineAndReporting;
  final IconData icon;
}

/// Structured Treatment Protocol Step for Field Veterinarians
class ClinicalTreatmentStep {
  const ClinicalTreatmentStep({
    required this.drugClass,
    required this.medication,
    required this.dosage,
    required this.route,
    required this.notes,
  });

  final String drugClass;
  final String medication;
  final String dosage;
  final String route;
  final String notes;
}

/// Comprehensive Repository of Animal Diseases, Treatments and Preventions
class VetKnowledgeRepository {
  static List<VetKnowledgeItem> getItems() {
    return [
      // 1. Lumpy Skin Disease (LSD)
      const VetKnowledgeItem(
        id: 'lsd',
        title: 'Lumpy Skin Disease (LSD)',
        subtitle: 'Symptoms, diagnosis, treatment',
        category: 'Diseases',
        species: 'Bovine (Cattle, Buffalo, Exotic crosses)',
        pathogen: 'Capripoxvirus (Neethling strain, Poxviridae)',
        severity: 'High Epizootic Alert (Statutory Notifiable)',
        videoTitle: 'Clinical Examination & Cutaneous Nodule Assessment (With Audio)',
        videoDescription:
            'Educational footage demonstrating tactile palpation of circumscribed cutaneous nodules (2-5 cm), prescapular lymph node swelling, and topical antiseptic treatment on dairy cattle.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.shield_outlined,
        symptoms: [
          'High biphasic fever (40°C - 41.5°C / 104°F - 106°F) lasting 3 to 14 days.',
          'Sudden, severe reduction in milk yield (up to 70% decrease).',
          'Characteristic hard, circumscribed cutaneous nodules (1 to 5 cm) erupting on neck, back, perineum, udder, and limbs.',
          'Marked enlargement of superficial lymph nodes, especially prescapular and precrural nodes.',
          'Necrotic ulceration of nodules ("sitfasts") predisposing animal to secondary bacterial infection and myiasis (maggot infestation).',
          'Edema of limbs, dewlap, and brisket causing severe stiffness and lameness.',
        ],
        diagnosis:
            'Differential diagnosis includes Pseudo-lumpy skin disease (Bovine herpesvirus-2), Demodicosis, Dermatophilosis, and insect bite hypersensitivity. Confirmed via Real-time PCR and serological virus neutralization.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Secondary Infection Control',
            medication: 'Oxytetracycline LA (Terramycin LA) or Ceftiofur Sodium',
            dosage: 'Oxytetracycline @ 20 mg/kg deep IM, repeat at 72 hours; OR Ceftiofur @ 1.1-2.2 mg/kg IM once daily for 3 days',
            route: 'Deep Intramuscular (IM)',
            notes: 'Prevents secondary necrotic skin sepsis and secondary pasteurella pneumonia.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'NSAID & Antipyretic',
            medication: 'Meloxicam (Melonex) or Flunixin Meglumine',
            dosage: 'Meloxicam @ 0.5 mg/kg (15-20 ml for adult cow); Flunixin @ 1.1 mg/kg IV',
            route: 'SC / IM / IV',
            notes: 'Reduces high pyrexia, inflammatory edema, and systemic pain.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Antihistaminic',
            medication: 'Chlorpheniramine Maleate (Anistamin / Cadistin)',
            dosage: '10 ml IM once daily for 3-5 days',
            route: 'Intramuscular (IM)',
            notes: 'Alleviates cutaneous allergic flare and edema.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Immunomodulator & Support',
            medication: 'Belamyl (B-Complex with Liver Extract) & Vitamin A, D3, E',
            dosage: '10 ml Belamyl IM on alternate days; Vitamin A, E & Selenium @ 5 ml IM',
            route: 'Intramuscular (IM)',
            notes: 'Promotes rapid epithelial repair and counters oxidative stress.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Topical Wound Care',
            medication: 'Topicure / Charmil herbal spray & Povidone Iodine 5%',
            dosage: 'Apply twice daily on sloughing nodules; Potassium permanganate (1:1000) for oral ulcers',
            route: 'Topical Application',
            notes: 'Repels flies, prevents maggot infestation, and dries ulcerated lesions.',
          ),
        ],
        prevention: [
          'Heterologous Vaccination: Goat Pox Vaccine (Uttarkashi strain) @ 3 ml SC in cattle (>4 months age) provides robust cross-protection against LSD.',
          'Vector Eradication: Spray sheds and livestock with Deltamethrin (Butox) @ 2 ml/litre water to eliminate biting flies (Stomoxys calcitrans), mosquitoes, and ticks.',
          'Strict Isolation: Isolate infected animals in a vector-proof shed for at least 28 days.',
          'Movement Restrictions: Strictly prohibit movement of cattle, animal markets, and animal fairs from affected zones.',
          'Shed Sanitization: Disinfect stalls, feed troughs, and milking equipment with 1% Virkon-S, 2% Sodium Hypochlorite, or 2% Caustic Soda.',
          'Milk Safety: Thoroughly boil or pasteurize milk; virus is destroyed by heat above 65°C.',
        ],
        statutoryGuidelines:
            'Statutory Notifiable Disease under the Prevention and Control of Infectious and Contagious Diseases in Animals Act 2009. Field vets must report suspected outbreaks to the District Veterinary Officer within 24 hours.',
      ),

      // 2. Mastitis in Cattle
      const VetKnowledgeItem(
        id: 'mastitis',
        title: 'Mastitis in Cattle',
        subtitle: 'Causes, management, prevention',
        category: 'Treatment',
        species: 'Dairy Cattle & Buffalo',
        pathogen: 'Staphylococcus aureus, Streptococcus uberis, E. coli, Klebsiella',
        severity: 'Critical Economic Impact (Production Loss)',
        videoTitle: 'California Mastitis Test (CMT) & Intramammary Infusion Technique',
        videoDescription:
            'Clinical video showing reagent paddle California Mastitis Test (CMT) scoring (gel formation), aseptic teat preparation, and correct intramammary antibiotic infusion with audio commentary.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.sanitizer_outlined,
        symptoms: [
          'Swelling, heat, redness, and severe pain in one or more affected quarters of udder.',
          'Visual abnormalities in milk: presence of clots, flakes, blood, or watery secretion.',
          'Drastic drop in milk production and high somatic cell count (>200,000 cells/ml).',
          'Systemic signs in acute coliform mastitis: high fever (105°F), anorexia, dehydration, recumbency, and toxemia.',
        ],
        diagnosis:
            'California Mastitis Test (CMT), Electrical Conductivity of milk, Somatoscol strip testing, and milk culture with antibiotic sensitivity testing (ABST).',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Intramammary Infusion',
            medication: 'Cefoperazone Sodium (Mastalone / Cobactan LC) or Ceftiofur',
            dosage: 'One intramammary syringe per affected quarter every 12-24 hours for 3 days',
            route: 'Intramammary (IMM)',
            notes: 'Completely milk out quarter before aseptic teat sanitization and infusion.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Systemic Antibiotic',
            medication: 'Enrofloxacin 10% (Floxidin) or Ceftiofur Sodium',
            dosage: 'Enrofloxacin @ 5 mg/kg IM/SC; Ceftiofur @ 1.1-2.2 mg/kg IM',
            route: 'Intramuscular / Subcutaneous',
            notes: 'Essential in acute parenchymal and coliform mastitis to stop systemic endotoxemia.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Anti-inflammatory',
            medication: 'Flunixin Meglumine or Meloxicam',
            dosage: 'Flunixin @ 2.2 mg/kg IV; Meloxicam @ 0.5 mg/kg IM',
            route: 'IV / IM',
            notes: 'Rapidly reduces udder pain, edema, and counters endotoxins.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Diuretic & Decongestant',
            medication: 'Furosemide with Dexamethasone or Trisodium Citrate',
            dosage: 'Oral Trisodium Citrate 30-50g daily; Furosemide 5-10 ml IM if udder edema is severe',
            route: 'Oral / IM',
            notes: 'Restores milk pH balance and expels inflammatory udder edema.',
          ),
        ],
        prevention: [
          'Post-Milking Teat Dipping: Dip all 4 teats in 0.5% - 1% Povidone Iodine or chlorhexidine teat dip immediately after every milking.',
          'Dry Cow Therapy (DCT): Infuse long-acting dry cow intramammary antibiotic (e.g. Cloxacillin / Ampicillin) at the start of drying-off period.',
          'Milking Order: Milk young, healthy cows first, and mastitic cows last to eliminate cross-contamination.',
          'Keep Cows Standing: Feed fresh green fodder immediately after milking so cows remain standing for 30-45 minutes while teat sphincters close.',
          'Clean Bedding: Ensure dry, well-drained stall floors with dry sand or straw bedding.',
        ],
        statutoryGuidelines:
            'Strict adherence to Milk Withdrawal Periods (typically 72-96 hours after last antibiotic infusion) under Food Safety and Standards Authority of India (FSSAI) regulations.',
      ),

      // 3. Foot and Mouth Disease
      const VetKnowledgeItem(
        id: 'fmd',
        title: 'Foot and Mouth Disease',
        subtitle: 'Clinical signs & control',
        category: 'Diseases',
        species: 'Cloven-hoofed animals (Cattle, Buffalo, Sheep, Goats, Pigs)',
        pathogen: 'Aphthovirus (Picornaviridae family, Serotypes O, A, Asia-1)',
        severity: 'Emergency Outbreak Status (Highly Contagious)',
        videoTitle: 'Vesicular Oral Lesion Inspection & Antiseptic Foot Bathing Protocol',
        videoDescription:
            'Video covering physical examination of ruptured oral lingual vesicles, interdigital ulcers, and potassium permanganate foot bath procedure with voice explanation.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.coronavirus_outlined,
        symptoms: [
          'High fever (104°F - 106°F) and profound depression.',
          'Profuse, continuous ropy drooling of saliva (stringy frothy salivation) and lip smacking.',
          'Vesicles (blisters) on the tongue, dental pad, gums, inner lips, and muzzle, which rupture leaving painful raw ulcers.',
          'Painful vesicular lesions in the interdigital space and coronary band of feet, leading to severe lameness.',
          'Vesicles on teats causing painful milking and secondary mastitis.',
          'Severe milk drop, abortion in pregnant cows, and myocarditis (tiger heart) mortality in young calves.',
        ],
        diagnosis:
            'Clinical presentation of oral and interdigital vesicles. Differential diagnosis includes Vesicular Stomatitis, Bovine Viral Diarrhea, and Rinderpest. Laboratory antigen ELISA and RT-PCR confirmation.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Topical Oral Antiseptic',
            medication: 'Potassium Permanganate (1:1000) or 2% Sodium Bicarbonate wash',
            dosage: 'Wash mouth thoroughly 2-3 times daily; apply boro-glycerine paste on raw ulcers',
            route: 'Oral Rinse / Topical',
            notes: 'Accelerates healing of agonizing oral erosion so animal resumes feeding.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Foot Lesion Disinfection',
            medication: 'Copper Sulphate (4%) or Potassium Permanganate foot bath',
            dosage: 'Walk animal through foot bath twice daily; apply fly repellent spray on feet',
            route: 'Foot Bath / Spray',
            notes: 'Prevents secondary bacterial pododermatitis and fatal maggot strike.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Secondary Bacterial Prevention',
            medication: 'Long-Acting Oxytetracycline LA or Amoxicillin-Sulbactam',
            dosage: 'Oxytetracycline @ 20 mg/kg IM single dose, or Amoxicillin @ 10-15 mg/kg IM daily',
            route: 'Intramuscular (IM)',
            notes: 'Prevents secondary foot rot and pneumonia.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Analgesic & Antipyretic',
            medication: 'Meloxicam or Paracetamol-Meloxicam injection',
            dosage: 'Meloxicam @ 0.5 mg/kg IM for 3 consecutive days',
            route: 'Intramuscular (IM)',
            notes: 'Relieves intense pain from ruptured foot and oral vesicles.',
          ),
        ],
        prevention: [
          'National FMD Vaccination Program (NADCP): Bi-annual vaccination of all cattle and buffalo above 4 months with trivalent oil adjuvant vaccine (O, A, Asia-1).',
          'Primary Calf Vaccination: First dose at 3-4 months, followed by booster at 1 month, then every 6 months.',
          'Quarantine: Minimum 21 days quarantine for new animals before introduction into existing herd.',
          'Biosecurity & Foot Dips: Install 4% Sodium Carbonate or 2% Sodium Hydroxide vehicle tire and foot dip baths at farm entrances.',
          'Carcass & Feed Sanitation: Burn or deeply bury all contaminated litter and carcass under quicklime.',
        ],
        statutoryGuidelines:
            'Strict quarantine zoning under NADCP. Immediate mandatory notification to State Animal Husbandry Department upon detection of stringy salivation and oral blistering.',
      ),

      // 4. Vaccination Schedule
      const VetKnowledgeItem(
        id: 'vaccination',
        title: 'Vaccination Schedule',
        subtitle: 'Recommended for cattle & buffalo',
        category: 'Prevention',
        species: 'Bovine, Caprine & Ovine (Livestock)',
        pathogen: 'Multi-pathogen preventative regimen (FMD, HS, BQ, Anthrax, Brucellosis, Theileria)',
        severity: 'Core Preventative Standard (NADCP Government Protocol)',
        videoTitle: 'Veterinary Cold Chain Maintenance & Multi-Route Injection Tutorial',
        videoDescription:
            'Comprehensive clinical demonstration on vaccine cold-chain handling (2°C-8°C), sterile subcutaneous and intramuscular vaccine administration, and adverse anaphylaxis management.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.event_available_outlined,
        symptoms: [
          'Preventative protocol — indicated for pre-monsoon and seasonal prophylactic disease prevention.',
          'Critical monitoring for post-vaccination anaphylaxis (facial edema, dyspnea, tremors) in sensitive crossbred cows.',
        ],
        diagnosis:
            'Herd immunity assessment via pre- and post-vaccination sero-monitoring (antibody titre ELISA testing).',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'FMD Vaccination',
            medication: 'FMD Trivalent Inactivated Oil Adjuvant Vaccine',
            dosage: '2 ml or 3 ml (as per manufacturer) deep intramuscular (IM) in neck muscle',
            route: 'Intramuscular (IM)',
            notes: 'First dose at 3-4 months, booster after 1 month, then bi-annually (every 6 months).',
          ),
          ClinicalTreatmentStep(
            drugClass: 'HS (Haemorrhagic Septicaemia)',
            medication: 'Alum Precipitated or Oil Adjuvant HS Vaccine (Pasteurella multocida)',
            dosage: '2 ml SC for oil adjuvant / 5 ml SC for alum precipitated',
            route: 'Subcutaneous (SC)',
            notes: 'Administer annually in May-June (pre-monsoon) to animals >6 months.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'BQ (Black Quarter)',
            medication: 'Clostridium chauvoei polyvalent vaccine',
            dosage: '5 ml Subcutaneous (SC)',
            route: 'Subcutaneous (SC)',
            notes: 'Administer annually in May-June to young cattle between 6 months to 2 years.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Brucellosis (Calfhood)',
            medication: 'Brucella abortus Strain 19 Live Vaccine',
            dosage: '2 ml Subcutaneous (SC) once in lifetime for 4 to 8 month female calves only',
            route: 'Subcutaneous (SC)',
            notes: 'Strict contraindication: Never administer to male calves, pregnant cows, or adult animals.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Anaphylaxis Emergency Kit',
            medication: 'Adrenaline bitartrate (1:1000) & Dexamethasone',
            dosage: 'Adrenaline @ 3-5 ml IM/SC immediately if animal collapses or displays respiratory distress',
            route: 'IM / SC Emergency',
            notes: 'Keep adrenaline drawn up and ready during mass vaccination campaigns.',
          ),
        ],
        prevention: [
          'Cold Chain Integrity: Maintain vaccines strictly between 2°C and 8°C from central depot to field vaccine carrier box.',
          'Never Freeze: Oil adjuvant and alum precipitated vaccines must NEVER be frozen (freezing breaks emulsion).',
          'Sterile Needles: Use a fresh sterile needle for every animal to prevent iatrogenic transmission of blood-borne parasites.',
          'Health Assessment: Never vaccinate clinically diseased, heavily parasitized, or severely malnourished animals.',
          'Deworming Protocol: Deworm all livestock 10 to 14 days before vaccination to ensure maximum immune seroconversion.',
        ],
        statutoryGuidelines:
            'Official reporting in PashuArogya digital portal with animal 12-digit ear tag INAPH/Bharat Pashudhan synchronization for digital vaccination certification.',
      ),

      // 5. Black Quarter (BQ)
      const VetKnowledgeItem(
        id: 'bq',
        title: 'Black Quarter (BQ / Fadya)',
        subtitle: 'Acute infection, swelling & treatment',
        category: 'Diseases',
        species: 'Cattle & Sheep (Young animals 6 months - 2 years in prime body condition)',
        pathogen: 'Clostridium chauvoei (Gram-positive anaerobic spore-forming bacillus)',
        severity: 'Hyper-acute Lethal Emergency (Mortality >90% if untreated)',
        videoTitle: 'Crepitant Muscular Swelling Palpation & Emergency High-Dose Antibiotic Triage',
        videoDescription:
            'Video on clinical identification of crackling crepitation in the thigh musculature, rapid hypothermia triage, and surgical decompression techniques.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.warning_amber_rounded,
        symptoms: [
          'Sudden onset of severe lameness in one leg (usually hind leg), accompanied by high fever (106°F).',
          'Hot, agonizingly painful swelling in heavy muscular areas (rump, thigh, shoulder, neck).',
          'Characteristic crackling sensation (crepitation) felt under skin upon palpation due to gas accumulation in tissue.',
          'Within 12 hours, the swelling becomes cold, painless, and dry with skin turning dark, leathery, or purplish-black.',
          'Prostration, hypothermia, tremors, and sudden death within 24 to 48 hours.',
        ],
        diagnosis:
            'Palpation of crepitant gas swelling in heavy muscle. Post-mortem incised muscle is dark red/black with a rancid butter odor. Fluorescent antibody test (FAT) confirmation.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Emergency Penicillin Mega-Dose',
            medication: 'Crystalline Penicillin G Sodium & Procaine Penicillin',
            dosage: 'Crystalline Penicillin @ 20,000 to 40,000 IU/kg IV initially, followed by Procaine Penicillin IM for 5 days',
            route: 'Intravenous followed by IM',
            notes: 'High therapeutic blood level is crucial before toxins cause irreversible shock.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Local Tissue Infiltration',
            medication: 'Crystalline Penicillin in sterile water',
            dosage: 'Infiltrate 5-10 million units of penicillin directly around the periphery of the crepitant swelling',
            route: 'Subcutaneous Infiltration',
            notes: 'Halts the rapid anaerobic progression of Clostridium spores in surrounding healthy tissue.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'NSAID & Supportive',
            medication: 'Flunixin Meglumine & Dextrose Normal Saline',
            dosage: 'Flunixin @ 2.2 mg/kg IV; 3-5 litres DNS infusion for toxic shock',
            route: 'Intravenous (IV)',
            notes: 'Combats clostridial toxemia and maintains renal perfusion.',
          ),
        ],
        prevention: [
          'Annual Pre-Monsoon Vaccination: Administer Black Quarter Polyvalent Vaccine (5 ml SC) in May-June before seasonal rain.',
          'Target Population: Prioritize all young stock between 6 months and 2 years of age.',
          'Carcass Disposal Protocol: NEVER OPEN CARCASS of suspected BQ animal in field (prevents spore contamination of soil).',
          'Deep Burial: Bury carcass at least 6 feet deep covered with quicklime or complete incineration.',
        ],
        statutoryGuidelines:
            'Soil-borne clostridial spores persist in pasture for decades. Outbreaks require mandatory quarantine of the pasture and burn-sterilization of contaminated litter.',
      ),

      // 6. Milk Fever & Hypocalcaemia
      const VetKnowledgeItem(
        id: 'milk_fever',
        title: 'Milk Fever & Hypocalcaemia',
        subtitle: 'Metabolic emergency & calcium infusion',
        category: 'Treatment',
        species: 'High-yielding Dairy Cows (HF, Jersey) & Murrah Buffaloes post-calving',
        pathogen: 'Non-infectious metabolic disorder (Acute Serum Calcium deficit <5 mg/dl)',
        severity: 'Acute Metabolic Emergency',
        videoTitle: 'Slow Intravenous Calcium Borogluconate Infusion & Cardiac Monitoring',
        videoDescription:
            'Veterinary demonstration of warming calcium borogluconate 25%, establishing jugular venous catheterization, auscultating cardiac rhythm during infusion to avoid arrhythmia, and posture recovery.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.water_drop_outlined,
        symptoms: [
          'Stage 1 (Excitement): Muscle tremors of flank, restlessness, hypersensitivity, stiff gait.',
          'Stage 2 (Sternal Recumbency): Inability to stand, head turned back into flank forming characteristic "S-shaped curve" of neck.',
          'Subnormal body temperature (97°F - 100°F), cold ears, horns, and extremities.',
          'Dry muzzle, dilated sluggish pupils, absence of defecation and rumen motility.',
          'Stage 3 (Lateral Recumbency): Flaccid paralysis, bloat, comatose state, and circulatory collapse if untreated.',
        ],
        diagnosis:
            'Immediate response to intravenous calcium therapy confirms diagnosis. Serum calcium below 5.5 mg/dl (normal is 9-11 mg/dl).',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Intravenous Calcium Therapy',
            medication: 'Calcium Borogluconate 25% (with Magnesium & Phosphorus: Mifex / Calborol)',
            dosage: '450 ml slow IV warmed to body temperature (approx 15-20 minutes infusion time)',
            route: 'Slow Intravenous (IV)',
            notes: 'Auscultate heart continuously during infusion. Stop immediately if arrhythmia or bradycardia develops.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Subcutaneous Calcium Depot',
            medication: 'Calcium Borogluconate 25%',
            dosage: '100-150 ml injected subcutaneously across 2-3 sites in neck and brisket',
            route: 'Subcutaneous (SC)',
            notes: 'Provides sustained calcium absorption to prevent relapse within 24 hours.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Oral Calcium Gel Booster',
            medication: 'Ionic Calcium Gel (Cal-Up / Ostovet Gel)',
            dosage: 'One tube (300g) orally once cow regains swallowing reflex, repeat after 12 hours',
            route: 'Oral Gel Drench',
            notes: 'Crucial: Never drench an animal lying in lateral recumbency to prevent aspiration pneumonia.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Phosphorus Supplementation',
            medication: 'Toldimphos Sodium (Tonophosphan) or Sodium Acid Phosphate',
            dosage: '10-15 ml IM/IV',
            route: 'IV / IM',
            notes: 'Resolves concurrent hypophosphatemia ("creeper cow" syndrome).',
          ),
        ],
        prevention: [
          'Pre-Calving Anionic Salts: Feed Dietary Cation-Anion Difference (DCAD) anionic mineral salts for last 2-3 weeks of gestation to activate parathyroid hormone.',
          'Avoid High Calcium Pre-Calving: Restrict excess calcium intake during dry period to condition bones for rapid post-calving calcium mobilization.',
          'Oral Calcium Boluses: Administer oral calcium bolus at calving and second dose 12 hours later to all cows in 3rd or higher lactation.',
          'Avoid Incomplete Milking: Avoid complete milking out for the first 48 hours post-calving in high-yield dairy cows.',
        ],
        statutoryGuidelines:
            'Clinical metabolic documentation in PashuArogya records to adjust herd nutritional formulations and prevent herd-level hypomagnesemic tetany.',
      ),

      // 7. Bloat & Ruminal Tympany
      const VetKnowledgeItem(
        id: 'bloat',
        title: 'Bloat & Tympany in Ruminants',
        subtitle: 'Frothy bloat emergency relief & drench',
        category: 'Treatment',
        species: 'Ruminants (Cattle, Buffalo, Sheep, Goats)',
        pathogen: 'Metabolic fermentation disorder (Frothy bloat on young legumes; Free-gas bloat due to esophageal obstruction)',
        severity: 'Hyper-acute Asphyxiation Emergency',
        videoTitle: 'Stomach Tube Decompression & Emergency Trocarization Demonstration',
        videoDescription:
            'Instructional video on differentiating frothy vs free-gas bloat, passing a stomach tube, antifoaming surfactant administration, and left paralumbar fossa trocar placement with sound.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.healing_outlined,
        symptoms: [
          'Severe ballooning distension of the left paralumbar fossa (drum-like sound on percussion).',
          'Severe respiratory distress, mouth breathing, tongue protrusion, and cyanotic mucous membranes.',
          'Restlessness, kicking at abdomen, grunting, frequent urination, and recumbency.',
          'Death occurs within minutes from asphyxiation due to diaphragm compression and circulatory collapse.',
        ],
        diagnosis:
            'Left paralumbar fossa distension with tympanic resonance. Passage of stomach tube distinguishes free-gas bloat (rapid gas release) from frothy bloat (foam plugs tube).',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Antifoaming Surfactant',
            medication: 'Simethicone with Dill Oil (Bloat-ex / Bloatosil) or Vegetable Oil',
            dosage: '100 ml Bloat-ex orally diluted in 500 ml water; or 250-500 ml vegetable oil',
            route: 'Oral Drench / Stomach Tube',
            notes: 'Breaks down stable frothy bubbles, releasing free gas that can be eructated.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Stomach Tube Decompression',
            medication: 'Veterinary Stomach Tube & Wooden Gag',
            dosage: 'Pass tube gently into rumen; move back and forth to locate gas pockets',
            route: 'Esophageal Intubation',
            notes: 'Provides instantaneous life-saving relief in free-gas and choke bloat.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Emergency Trocarization',
            medication: 'Trocar and Cannula (12-14 cm)',
            dosage: 'Puncture directly into center of left paralumbar fossa pointing towards right elbow',
            route: 'Emergency Surgical Puncture',
            notes: 'Reserved for impending asphyxiation; leave cannula in place and infuse antifoaming agent.',
          ),
        ],
        prevention: [
          'Pasture Management: Never turn hungry animals onto wet, lush green clover or lucerne pasture in the early morning.',
          'Dry Roughage First: Feed dry hay or wheat straw before allowing animals access to green fodder.',
          'Anti-bloat Supplements: Add monensin or poloxalene to salt licks when grazing high-risk legume pastures.',
        ],
        statutoryGuidelines:
            'Triage protocol: Field emergency calls for bloat must receive top triage priority on PashuArogya veterinary dispatch.',
      ),

      // 8. Brucellosis in Livestock
      const VetKnowledgeItem(
        id: 'brucellosis',
        title: 'Brucellosis in Livestock',
        subtitle: 'Reproductive health & biosecurity',
        category: 'Prevention',
        species: 'Cattle, Buffalo, Sheep, Goats, Swine & Zoonotic to Humans',
        pathogen: 'Brucella abortus (Cattle), Brucella melitensis (Goats/Sheep)',
        severity: 'Major Zoonotic & Statutory Quarantine Hazard',
        videoTitle: 'Personal Protective Equipment (PPE) & Rose Bengal Plate Test (RBPT)',
        videoDescription:
            'Video showing biosecurity protocols for handling aborted bovine fetus, PPE donning, serum Rose Bengal Plate Test (RBPT) agglutination interpretation, and disposal.',
        videoAssetPath: '',
        videoNetworkUrl: '',
        icon: Icons.biotech_outlined,
        symptoms: [
          'Abortion during the 7th or 8th month of pregnancy (late-term abortion storm in herd).',
          'Retention of fetal membranes (placenta) and persistent purulent metritis leading to infertility.',
          'Severe orchitis, epididymitis, and scrotal enlargement in breeding bulls.',
          'Zoonotic in humans: Causes undulant fever, joint pain, night sweats, and chronic fatigue.',
        ],
        diagnosis:
            'Serum agglutination test (RBPT), Milk Ring Test (MRT) on pooled herd milk, and competitive ELISA.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Supportive Uterine Lavage',
            medication: 'Oxytetracycline intrauterine boluses & systemic antibiotics',
            dosage: 'Oxytetracycline intrauterine 2-4g daily for 3 days post-abortion',
            route: 'Intrauterine & IM',
            notes: 'Clears secondary bacterial metritis. Note: True bacteriological cure of Brucella inside cells is rarely achieved.',
          ),
        ],
        prevention: [
          'Calfhood S19 Vaccination: Vaccinate female calves only between 4 to 8 months of age with Brucella abortus S19 or RB51.',
          'Screen Breeding Bulls: Never use uncertified or RBPT-positive bulls for natural service or semen collection.',
          'Abortion Sanitation: Burn or deeply bury aborted fetus and placenta with quicklime; disinfect area with 2% Lysol.',
          'Veterinarian Safety: Always wear gloves, mask, and goggles when assisting dystocia or handling retained fetal membranes.',
          'Pasteurize All Milk: Never consume raw unboiled milk from infected dairy cows.',
        ],
        statutoryGuidelines:
            'Included under National Animal Disease Control Programme (NADCP) for 100% calfhood vaccination across India with mandatory serological surveillance reporting.',
      ),

      // ────────────────────────────────────────────────────────────────────────
      // GOVERNMENT GUIDELINES FOR NEW & EMERGING ANIMAL DISEASES (BY DISEASE NAME)
      // ────────────────────────────────────────────────────────────────────────

      // 9. Govt Guideline — Lumpy Skin Disease (LSD)
      const VetKnowledgeItem(
        id: 'guideline_lsd',
        title: 'Lumpy Skin Disease (LSD) — Govt. Guideline',
        subtitle: 'Govt. DAHD SOP • Treatment, Ring Vaccination & Quarantine',
        category: 'Guidelines',
        species: 'Cattle, Buffalo & Exotic Dairy Crossbreds',
        pathogen: 'Capripoxvirus (Lumpy Skin Disease Virus — Emerging Epizootic)',
        severity: 'National Notifiable Outbreak Guideline',
        govtAuthority: 'Dept. of Animal Husbandry & Dairying (DAHD), Govt. of India',
        circularNumber: 'DAHD/SOP/LSD-2026/014',
        issuedDate: 'Updated 2026 • National Action Plan',
        isNewDiseaseGuideline: true,
        videoTitle: 'DAHD Official LSD Field Containment & Vaccination SOP',
        videoDescription:
            'Government guideline demonstration covering cutaneous nodule assessment, homologous Lumpi-ProVacInd / Goat Pox ring vaccination, and shed disinfection.',
        videoAssetPath: '',
        icon: Icons.account_balance_rounded,
        symptoms: [
          'Biphasic high fever (104°F – 106°F) with sharp drop in milk yield and feed refusal.',
          'Firm, raised 1–5 cm skin nodules across head, neck, udder, flanks, and perineum.',
          'Enlarged prescapular & precrural lymph nodes, nasal/ocular discharge, and limb edema.',
          'Ulcerated necrotic lesions ("sitfasts") susceptible to secondary sepsis and maggots.',
        ],
        diagnosis:
            'Clinical identification of generalized cutaneous nodules confirmed by Real-Time PCR / ELISA at State Disease Investigation Lab (DIS) or ICAR-NIHSAD.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Govt. Recommended Antibiotic Cover',
            medication: 'Oxytetracycline LA or Ceftiofur Sodium (to prevent secondary sepsis)',
            dosage: 'Oxytetracycline LA 20 mg/kg deep IM (repeat at 72 hrs) or Ceftiofur 2.2 mg/kg IM for 3–5 days',
            route: 'Deep Intramuscular (IM)',
            notes: 'No direct antiviral exists; antibiotic therapy prevents lethal secondary pneumonia and skin sepsis.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Antipyretic & Anti-Inflammatory',
            medication: 'Meloxicam Injection + Chlorpheniramine Maleate',
            dosage: 'Meloxicam 0.5 mg/kg IM + Chlorpheniramine 10 ml IM daily for 3–5 days',
            route: 'Intramuscular (IM)',
            notes: 'Controls high fever, restores feed intake, and reduces limb/brisket edema.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Topical Wound & Fly-Repellent Care',
            medication: 'Povidone Iodine 5% + Herbal Antiseptic Fly-Repellent Spray',
            dosage: 'Clean ruptured nodules twice daily and apply fly-repellent ointment/spray',
            route: 'Topical Application',
            notes: 'Prevents myiasis (maggot infestation) and accelerates epithelial healing.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Immunity & Nutritional Recovery',
            medication: 'Vitamin A, D3, E + B-Complex Liver Extract + Chelated Mineral Mixture',
            dosage: 'Belamyl 10 ml IM alternate days + Mineral Mixture 50 g orally daily',
            route: 'IM & Oral',
            notes: 'Recommended under DAHD supportive care protocol to restore lactation.',
          ),
        ],
        prevention: [
          'Ring Vaccination (5 km Radius): Administer homologous Lumpi-ProVacInd (ICAR) or Goat Pox Vaccine (Uttarkashi strain, 3 ml SC) to all healthy cattle >4 months.',
          'Strict Isolation: House affected cattle in separate fly-proof enclosures for minimum 28 days until all scabs drop.',
          'Vector Control: Spray cattle sheds and animals with Deltamethrin / Cypermethrin to eliminate biting flies, ticks, and mosquitoes.',
          'Premises Disinfection: Sanitize floors, mangers, and vehicles using 2% Sodium Hypochlorite, 1% Virkon-S, or 2% Caustic Soda.',
          'Milk Safety: Boil or pasteurize milk thoroughly before consumption (>65°C inactivates Capripoxvirus).',
        ],
        quarantineAndReporting: [
          'Mandatory 24-hour reporting to District Veterinary Officer (DVO) & Bharat Pashudhan portal.',
          'Prohibit inter-taluka cattle movement, animal markets, and livestock fairs within 10 km containment zone.',
          'Deep burial (6 ft with quicklime) for carcasses — never discard in open pastures or water bodies.',
          'Toll-free Livestock Emergency Dispatch Helpline: 1962.',
        ],
        statutoryGuidelines:
            'Issued under the Prevention and Control of Infectious and Contagious Diseases in Animals Act, 2009 (DAHD Circular DAHD/SOP/LSD-2026/014). Strict ring vaccination and movement restriction compliance required.',
      ),

      // 10. Govt Guideline — African Swine Fever (ASF)
      const VetKnowledgeItem(
        id: 'guideline_asf',
        title: 'African Swine Fever (ASF)',
        subtitle: 'Govt. National Action Plan • Biosecurity, Containment & Reporting',
        category: 'Guidelines',
        species: 'Domestic Pigs & Wild Boars (Non-zoonotic to humans)',
        pathogen: 'African Swine Fever Virus (Asfarviridae — Emerging High-Mortality Virus)',
        severity: 'Critical Statutory Alert (Mortality up to 100%)',
        govtAuthority: 'DAHD, Govt. of India & ICAR-NIHSAD (Bhopal)',
        circularNumber: 'DAHD/NAP-ASF/2026/08',
        issuedDate: 'Updated 2026 • National Action Plan',
        isNewDiseaseGuideline: true,
        videoTitle: 'ASF Farm Biosecurity, Containment Zoning & Sample Dispatch SOP',
        videoDescription:
            'Official protocol explaining clinical signs of ASF vs CSF, PPE biosecurity, entry footbath disinfection, and mandatory reporting procedures.',
        videoAssetPath: '',
        icon: Icons.gavel_rounded,
        symptoms: [
          'Sudden high fever (105°F – 107°F), extreme weakness, huddling, and sudden unexplained deaths.',
          'Cyanosis (bluish-purple discoloration) of ears, snout, abdomen, and tail tips.',
          'Bloody diarrhea, vomiting, labored breathing, and abortions in pregnant sows.',
          'Marked haemorrhages in spleen (enlarged friable dark spleen) and lymph nodes on necropsy.',
        ],
        diagnosis:
            'Differentiate from Classical Swine Fever (CSF) and PRRS. Send whole blood (EDTA) and spleen/lymph tissue in triple-layer biosecure packaging to ICAR-NIHSAD Bhopal for PCR.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Statutory Non-Treatment Directive',
            medication: 'No Approved Antiviral or Commercial Vaccine Globally',
            dosage: 'Do NOT attempt prolonged field antibiotic therapy on confirmed ASF herds',
            route: 'Immediate Quarantine & Containment',
            notes: 'Per DAHD National Action Plan, field treatment delays containment and accelerates regional spread.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Suspect Case Isolation & Support',
            medication: 'Isolate febrile pigs immediately pending PCR; strict dedicated caretaker & equipment',
            dosage: 'Restrict all farm entry/exit immediately upon suspecting haemorrhagic fever',
            route: 'Biosecure Quarantine',
            notes: 'Prevents fomite transfer via boots, vehicles, and contaminated pork products.',
          ),
        ],
        prevention: [
          'Zero Raw Swill Feeding: Strictly prohibit feeding untreated kitchen/hotel waste (boil swill at >70°C for minimum 30 minutes if permitted).',
          'Strict Perimeter Biosecurity: Install 2% Citric Acid, 1% Virkon-S, or 2% Sodium Hydroxide footbaths & vehicle tyre dips at farm gates.',
          'Double Fencing: Prevent all contact between domestic pigs and wild boars or scavenging animals.',
          'Zero Live Pig Trade in Alert Zones: Halt all buying/selling of live pigs and pork products from affected districts.',
          'Restocking Rest Period: Follow minimum 90-day sanitized vacancy and sentinel pig testing before restocking.',
        ],
        quarantineAndReporting: [
          'Demarcate 1 km Infected Zone (humane culling & deep burial with lime) and 10 km Surveillance Zone.',
          'Notify State Chief Veterinary Officer & District Collector immediately upon >2 sudden pig deaths.',
          'Register culled inventory for Government of India farmer compensation under LH&DC norms.',
          'Emergency Livestock Control Room & Mobile Vet Helpline: 1962.',
        ],
        statutoryGuidelines:
            'Mandatory compliance under National Action Plan for Control, Containment and Eradication of African Swine Fever (DAHD/NAP-ASF/2026/08). Non-zoonotic to humans but catastrophic for swine livelihoods.',
      ),

      // 11. Govt Guideline — Avian Influenza (H5N1 Bird Flu)
      const VetKnowledgeItem(
        id: 'guideline_avian_flu',
        title: 'Avian Influenza (H5N1 Bird Flu)',
        subtitle: 'Govt. Revised Action Plan • Poultry Containment & Zoonotic Safety',
        category: 'Guidelines',
        species: 'Poultry (Broilers, Layers, Ducks, Backyard Birds) — Zoonotic Hazard',
        pathogen: 'Highly Pathogenic Avian Influenza Virus (HPAI H5N1 / H5N8)',
        severity: 'Critical Zoonotic & Emergency Alert',
        govtAuthority: 'DAHD, Govt. of India • Revised Action Plan on Avian Influenza',
        circularNumber: 'DAHD/AI-H5N1/2026/19',
        issuedDate: 'Updated 2026 • Zoonotic SOP',
        isNewDiseaseGuideline: true,
        videoTitle: 'Avian Influenza PPE Donning, Poultry Triage & Disinfection Guide',
        videoDescription:
            'Government biosafety training for field vets covering PPE protocol, high-mortality poultry investigation, and 1 km containment sanitation.',
        videoAssetPath: '',
        icon: Icons.health_and_safety_rounded,
        symptoms: [
          'Sudden mass mortality (>5% flock deaths within 24–48 hrs) without prior prodromal signs.',
          'Swelling and cyanosis (blue-purple) of comb, wattles, and pinpoint haemorrhages on shanks.',
          'Severe respiratory gasping, coughing, sinus swelling, twisted neck (torticollis), and greenish diarrhea.',
          'Abrupt drop in egg production with soft-shelled or misshapen eggs.',
        ],
        diagnosis:
            'Collect tracheal and cloacal swabs in Viral Transport Medium (VTM) wearing full PPE; dispatch to RDDLs / ICAR-NIHSAD Bhopal for RT-PCR subtyping.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Official Containment Protocol',
            medication: 'No Curative Field Treatment Permitted for Confirmed HPAI Flocks',
            dosage: 'Immediate quarantine, culling within 1 km epicentre, and scientific deep burial per DAHD Action Plan',
            route: 'Rapid Response Team (RRT) SOP',
            notes: 'Attempting treatment in HPAI flocks increases human zoonotic transmission risk.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Human & Vet Zoonotic Prophylaxis',
            medication: 'Full PPE (N95, goggles, coveralls, double gloves) + Health Dept. Oseltamivir coordination',
            dosage: 'Coordinate immediately with District Health Officer (DHO) for exposed farm handlers & RRT staff',
            route: 'One Health Zoonotic Protocol',
            notes: 'Monitor exposed personnel for 10 days for fever or respiratory symptoms.',
          ),
        ],
        prevention: [
          'Wild-Bird Proofing: Install fine wire mesh across poultry houses and keep feed/water covered from migratory birds.',
          'All-In / All-Out Management: Avoid mixing poultry species (especially ducks and chickens) on the same farm.',
          'Disinfection Protocol: Thoroughly wash and disinfect sheds, cages, and egg trays with 2% Sodium Hydroxide or Virkon-S.',
          'Food Safety Advisory: Properly cooked poultry meat and eggs (>70°C core temperature) are completely safe for human consumption.',
        ],
        quarantineAndReporting: [
          'Report abnormal mortality in poultry or wild birds immediately to State Animal Husbandry Control Room & 1962.',
          'Enforce 1 km Infected Zone (depopulation + sanitization) and 10 km Surveillance Zone (active swab sampling).',
          'Issue Sanitization Certificate after 21 days clean disinfection; enforce 90-day rest before restocking.',
        ],
        statutoryGuidelines:
            'Enforced under DAHD Revised Action Plan for Prevention, Control & Containment of Avian Influenza (DAHD/AI-H5N1/2026/19) in coordination with Ministry of Health & Family Welfare (One Health).',
      ),

      // 12. Govt Guideline — Peste des Petits Ruminants (PPR / Goat Plague)
      const VetKnowledgeItem(
        id: 'guideline_ppr',
        title: 'PPR (Goat & Sheep Plague)',
        subtitle: 'Govt. National PPR Eradication SOP • Treatment & Vaccination',
        category: 'Guidelines',
        species: 'Goats & Sheep (Small Ruminants)',
        pathogen: 'Small Ruminant Morbillivirus (Paramyxoviridae)',
        severity: 'High-Priority National Eradication Target',
        govtAuthority: 'DAHD, Govt. of India • National PPR Eradication Programme',
        circularNumber: 'DAHD/PPR-EP/2026/05',
        issuedDate: 'Updated 2026 • LH&DC Eradication SOP',
        isNewDiseaseGuideline: true,
        videoTitle: 'PPR Oral Ulcer Triage, Fluid Therapy & Sungri-96 Vaccination Guide',
        videoDescription:
            'Field guideline covering PPR stomatitis/pneumonia triage, oral rehydration therapy, and mass small-ruminant vaccination.',
        videoAssetPath: '',
        icon: Icons.vaccines_rounded,
        symptoms: [
          'Sudden high fever (104°F – 106°F) with serous turning to thick mucopurulent oculonasal discharge crusting nostrils.',
          'Necrotic erosive ulcers ("bran-like" lesions) on gums, tongue, dental pad, and inner cheeks with foul breath.',
          'Severe watery, foul-smelling diarrhea causing rapid dehydration and emaciation.',
          'Bronchopneumonia with painful coughing and high mortality (50–80%) in unvaccinated kids/lambs.',
        ],
        diagnosis:
            'Clinical triad of fever, necrotic stomatitis, and severe diarrhea/pneumonia ("pneumo-enteritis complex"). Confirmed via c-ELISA / sandwich ELISA / RT-PCR.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Secondary Pneumonia Antibiotic',
            medication: 'Enrofloxacin 10% or Long-Acting Oxytetracycline LA',
            dosage: 'Enrofloxacin 5 mg/kg IM daily for 5 days OR Oxytetracycline LA 20 mg/kg IM every 48–72 hrs',
            route: 'Intramuscular (IM)',
            notes: 'Significantly lowers flock mortality by controlling secondary Pasteurella bronchopneumonia.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Fluid & Electrolyte Resuscitation',
            medication: 'Ringer\'s Lactate / Dextrose Normal Saline + Oral Rehydration Salts (ORS)',
            dosage: '250–500 ml IV slowly in dehydrated goats + frequent oral electrolytes & Kaolin-Pectin astringent',
            route: 'IV & Oral',
            notes: 'Essential life-saving measure against profuse diarrheal dehydration.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Antipyretic & Oral Ulcer Care',
            medication: 'Meloxicam + Boroglycerine / 1:1000 Potassium Permanganate Mouth Wash',
            dosage: 'Meloxicam 0.5 mg/kg IM + gentle antiseptic mouth/eye cleaning twice daily',
            route: 'IM & Topical',
            notes: 'Relieves oral pain so affected goats resume soft gruel and water intake.',
          ),
        ],
        prevention: [
          'Mass Free Govt. Vaccination: Vaccinate all sheep & goats >4 months with live attenuated Sungri-96 PPR Vaccine (1 ml SC) — confers 3+ years immunity.',
          'Quarantine New Purchases: Isolate newly procured goats/sheep for 21 days before mixing with home flock.',
          'Immediate Outbreak Ring Vaccination: Vaccinate all unaffected flocks in surrounding 5 km radius.',
          'Shed Hygiene: Clean and disinfect goat pens with 2% Sodium Hydroxide or Virkon-S; avoid overcrowded damp shelters.',
        ],
        quarantineAndReporting: [
          'Report flock outbreaks to Block Veterinary Officer for free Govt. LH&DC emergency vaccination team dispatch.',
          'Restrict communal grazing and live goat market movement for 21 days post last recovery.',
          'Synchronize vaccinated flock numbers in Bharat Pashudhan / NDLM portal.',
        ],
        statutoryGuidelines:
            'Part of India\'s National PPR Eradication Programme (DAHD/PPR-EP/2026/05) aligned with WOAH/FAO global PPR eradication target.',
      ),

      // 13. Govt Guideline — Bovine Ephemeral Fever (Three-Day Sickness)
      const VetKnowledgeItem(
        id: 'guideline_bef',
        title: 'Bovine Ephemeral Fever (3-Day Sickness)',
        subtitle: 'Govt. Emerging Arbovirus Advisory • NSAID Care & Vector Control',
        category: 'Guidelines',
        species: 'Dairy Cattle & Water Buffaloes (High-yielding adults most affected)',
        pathogen: 'Bovine Ephemeral Fever Virus (Rhabdoviridae — Culicoides/Mosquito-borne)',
        severity: 'Seasonal Monsoon Emerging Disease Alert',
        govtAuthority: 'State Animal Husbandry Dept. & ICAR-IVRI Field Advisory',
        circularNumber: 'AHD/MH/BEF-2026/022',
        issuedDate: 'Updated 2026 • Monsoon Emerging Advisory',
        isNewDiseaseGuideline: true,
        videoTitle: 'BEF Recumbent Cow Nursing, NSAID Therapy & Calcium Assessment',
        videoDescription:
            'Clinical field advisory covering early NSAID intervention, avoiding aspiration during drenching, and hypocalcemic recumbency management.',
        videoAssetPath: '',
        icon: Icons.coronavirus_rounded,
        symptoms: [
          'Abrupt onset high fever (105°F – 106°F), shivering, watery eye/nose discharge, and sudden milk drop.',
          'Severe shifting lameness, joint stiffness, arched back, and reluctance to move.',
          'Rapid progression to sternal recumbency in heavy/high-yielding cows mimicking milk fever.',
          'Impaired swallowing reflex in recumbent cows (high risk of fatal aspiration pneumonia if drenched).',
        ],
        diagnosis:
            'Seasonal post-monsoon cluster outbreaks with acute 3-day fever, shifting lameness, and rapid recovery after NSAID therapy. Confirmed by RT-PCR / VNT.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'First-Line Early NSAID (Key Treatment)',
            medication: 'Meloxicam or Flunixin Meglumine',
            dosage: 'Meloxicam 0.5 mg/kg IM/IV OR Flunixin 2.2 mg/kg IV once daily for 2–3 days',
            route: 'IV / IM',
            notes: 'Early NSAID therapy yields dramatic clinical recovery within 12–24 hours.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Metabolic Calcium Support',
            medication: 'Calcium Borogluconate 25% (Slow IV if recumbent with hypocalcemia)',
            dosage: '450 ml warmed Calcium Borogluconate slow IV under cardiac auscultation',
            route: 'Slow Intravenous (IV)',
            notes: 'Essential for high-yielding recumbent cows showing subnormal calcium response.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Critical Safety Warning (Aspiration Risk)',
            medication: 'DO NOT Force Oral Drenching + Antibiotic only if aspiration pneumonia suspected',
            dosage: 'Ceftiofur 2.2 mg/kg IM if lung crackles/secondary respiratory infection present',
            route: 'IM (Avoid Oral Drench)',
            notes: 'Temporary pharyngeal paralysis makes oral drenching dangerous; give parenteral therapy until swallowing returns.',
          ),
        ],
        prevention: [
          'Vector Control: Fog sheds at dusk with Cypermethrin / Deltamethrin and eliminate stagnant rainwater breeding pools.',
          'Recumbent Nursing Care: Provide deep dry bedding, shade, clean water at head level, and roll recumbent cattle side-to-side every 4–6 hours.',
          'Avoid Stress: Never force lame/febrile cattle to walk long distances or stand forcibly during acute fever.',
        ],
        quarantineAndReporting: [
          'Log cluster outbreaks on PashuArogya & District Disease Surveillance Unit for monsoon vector-control fogging.',
          'Advise dairy cooperatives on milk withdrawal compliance whenever antibiotics are used.',
        ],
        statutoryGuidelines:
            'Issued under State Animal Husbandry Monsoon Emerging Arbovirus Surveillance Advisory (AHD/MH/BEF-2026/022).',
      ),

      // 14. Govt Guideline — Equine Glanders & Emerging Zoonoses
      const VetKnowledgeItem(
        id: 'guideline_glanders',
        title: 'Equine Glanders (Zoonotic Advisory)',
        subtitle: 'Govt. Statutory Control Act • Diagnosis, Biosafety & Reporting',
        category: 'Guidelines',
        species: 'Horses, Donkeys, Mules & Fatal Zoonosis in Humans',
        pathogen: 'Burkholderia mallei (Statutory Notifiable Zoonotic Bacterium)',
        severity: 'Critical Zoonotic Statutory Alert',
        govtAuthority: 'DAHD, Govt. of India & ICAR-NRCE (Hisar)',
        circularNumber: 'DAHD/GLANDERS/2026/11',
        issuedDate: 'Updated 2026 • Statutory Control Act',
        isNewDiseaseGuideline: true,
        videoTitle: 'Glanders Clinical Screening, PPE Protocol & NRCE Sample Dispatch',
        videoDescription:
            'Official statutory briefing on nasal/cutaneous farcy signs, mandatory PPE, and ICAR-NRCE serological confirmation.',
        videoAssetPath: '',
        icon: Icons.policy_rounded,
        symptoms: [
          'Thick sticky yellowish-green nasal discharge (often unilateral) with deep nasal septal ulcers and star-shaped scars.',
          'Hard, painless enlargement of submaxillary lymph nodes adhering to the jaw.',
          'Cutaneous "farcy" nodules along lymphatic vessels on limbs that rupture discharging honey-like oily pus.',
          'Progressive emaciation, fever, respiratory distress, and fatal human infection via broken skin/aerosols.',
        ],
        diagnosis:
            'NEVER perform necropsy in field. Send serum wearing full PPE to ICAR-NRCE (Hisar) for Complement Fixation Test (CFT) & ELISA.',
        treatment: [
          ClinicalTreatmentStep(
            drugClass: 'Statutory Prohibition of Treatment',
            medication: 'Treatment Strictly Prohibited Under Govt. of India Act 2009',
            dosage: 'Immediate isolation pending ICAR-NRCE CFT confirmation; humane euthanasia of confirmed positives',
            route: 'Statutory Containment',
            notes: 'Treated equids remain lifelong shedders posing fatal zoonotic danger to owners and vets.',
          ),
          ClinicalTreatmentStep(
            drugClass: 'Veterinary & Owner Biosafety',
            medication: 'Mandatory N95 mask, goggles, impervious gloves & immediate wash/medical referral on exposure',
            dosage: 'Disinfect contaminated surfaces and water troughs with 1% Sodium Hypochlorite or 2% Lysol',
            route: 'Zoonotic PPE Protocol',
            notes: 'Alert District Health Officer if any handler develops skin ulcers or unexplained fever.',
          ),
        ],
        prevention: [
          'Mandatory Health Certification: Screen equids with negative CFT every 6 months prior to fairs, brick kilns, or pilgrimage work.',
          'Eliminate Shared Water Troughs: Provide individual clean buckets; Burkholderia mallei spreads rapidly via communal troughs.',
          'Sanitize Harness & Bedding: Burn contaminated grooming kits/bedding and disinfect stables thoroughly.',
        ],
        quarantineAndReporting: [
          'Immediate legal notification to District Veterinary Officer & District Magistrate under 2009 Act.',
          'Quarantine stable premises for 21 days with repeat CFT testing of all in-contact equids.',
          'Facilitate 100% Government owner compensation for confirmed cases per DAHD norms.',
        ],
        statutoryGuidelines:
            'Strictly governed by Prevention and Control of Infectious and Contagious Diseases in Animals Act, 2009 & DAHD Glanders Control Action Plan (DAHD/GLANDERS/2026/11).',
      ),
    ];
  }
}

