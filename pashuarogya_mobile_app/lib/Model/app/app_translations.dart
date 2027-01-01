/// Centralized English -> Marathi (मराठी) & Hindi (हिंदी) translation dictionary
/// covering Veterinary Portal, Farmer Portal, Navigation, Settings, Clinical
/// Cases, AI Health Analysis, E-Prescription, Schedule, Chat, Maps & Alerts.
class AppTranslations {
  AppTranslations._();

  static String translate(
    String en, {
    required bool isMarathi,
    required bool isHindi,
  }) {
    if (!isMarathi && !isHindi) return en;
    final entry = _entries[en];
    if (entry == null) return en;
    return isMarathi ? entry.$1 : entry.$2;
  }

  /// Map of English phrase -> (Marathi, Hindi)
  static const Map<String, (String mr, String hi)> _entries = {
    // ── Bottom Navigation & More Popup ──
    'Home': ('मुख्यपृष्ठ', 'होम'),
    'Cases': ('प्रकरणे', 'मामले'),
    'Consult': ('सल्ला', 'परामर्श'),
    'Schedule': ('वेळापत्रक', 'शेड्यूल'),
    'More': ('अधिक', 'अधिक'),
    'Animals': ('पशुधन', 'पशु'),
    'Care': ('काळजी', 'देखभाल'),
    'Animal Care': ('पशुधन काळजी', 'पशु देखभाल'),
    'Requests': ('विनंत्या', 'अनुरोध'),
    'AI Check': ('AI तपासणी', 'AI जांच'),
    'Medical Store': ('औषध दुकान', 'मेडिकल स्टोर'),
    'Profile': ('प्रोफाइल', 'प्रोफ़ाइल'),
    'Reports': ('अहवाल', 'रिपोर्ट'),
    'Resources': ('संसाधने', 'संसाधन'),
    'Settings': ('सेटिंग्ज', 'सेटिंग्स'),

    // ── Settings & Practice Preferences ──
    'Settings & Practice Preferences': (
      'सेटिंग्ज आणि क्लिनिक प्राधान्ये',
      'सेटिंग्स और क्लिनिक प्राथमिकताएँ',
    ),
    'App Settings': ('अॅप सेटिंग्ज', 'ऐप सेटिंग्स'),
    'App Language': ('अॅप भाषा', 'ऐप भाषा'),
    'Translate the entire app to English, Marathi or Hindi': (
      'संपूर्ण अॅप इंग्रजी, मराठी किंवा हिंदीमध्ये भाषांतरित करा',
      'पूरे ऐप को अंग्रेज़ी, मराठी या हिंदी में अनुवादित करें',
    ),
    'Language & Display': ('भाषा आणि प्रदर्शन', 'भाषा और डिस्प्ले'),
    'Display & Theme': ('प्रदर्शन आणि थीम', 'डिस्प्ले और थीम'),
    'Dark Mode Appearance': ('डार्क मोड प्रदर्शन', 'डार्क मोड उपस्थिति'),
    'High contrast night mode for field night visits': (
      'रात्रीच्या क्षेत्रीय भेटींसाठी उच्च कॉन्ट्रास्ट नाईट मोड',
      'रात के फील्ड विज़िट के लिए हाई कॉन्ट्रास्ट नाइट मोड',
    ),
    'Loud Emergency Ringtone': ('मोठा आणीबाणी रिंगटोन', 'तेज़ आपातकालीन रिंगटोन'),
    'Audible siren for critical 1962 animal triage': (
      'गंभीर १९६२ पशु आणीबाणीसाठी मोठा सायरन',
      'गंभीर 1962 पशु आपातकाल के लिए तेज़ सायरन',
    ),
    'SMS Dispatch Alerts': ('SMS पाठवणी सूचना', 'SMS डिस्पैच अलर्ट'),
    'Instant SMS ping on urgent livestock requests': (
      'तातडीच्या पशुधन विनंत्यांवर त्वरित SMS सूचना',
      'तत्काल पशुधन अनुरोधों पर तुरंत SMS सूचना',
    ),
    'Sign Out from Veterinary Portal': (
      'पशुवैद्यकीय पोर्टलमधून साइन आउट करा',
      'पशुचिकित्सा पोर्टल से साइन आउट करें',
    ),
    'Sign Out': ('साइन आउट', 'साइन आउट'),
    'Are you sure you want to sign out from your veterinary account?': (
      'तुम्हाला तुमच्या पशुवैद्यकीय खात्यातून साइन आउट करायचे आहे का?',
      'क्या आप अपने पशुचिकित्सा खाते से साइन आउट करना चाहते हैं?',
    ),
    'Cancel': ('रद्द करा', 'रद्द करें'),
    'Close': ('बंद करा', 'बंद करें'),
    'Save': ('जतन करा', 'सहेजें'),
    'Edit': ('संपादित करा', 'संपादित करें'),
    'Delete': ('हटवा', 'हटाएं'),
    'Refresh': ('रीफ्रेश करा', 'रिफ्रेश करें'),
    'Back': ('मागे', 'वापस'),

    // ── Vet More / Profile / Reports / Knowledge Base ──
    'Doctor Hub & Practice': ('डॉक्टर केंद्र आणि व्यवसाय', 'डॉक्टर हब और प्रैक्टिस'),
    'Veterinary Profile & Credentials': (
      'पशुवैद्यकीय प्रोफाइल आणि प्रमाणपत्रे',
      'पशुचिकित्सा प्रोफ़ाइल और प्रमाणपत्र',
    ),
    'Clinical Reports & Analytics': (
      'क्लिनिकल अहवाल आणि विश्लेषण',
      'क्लिनिकल रिपोर्ट और विश्लेषण',
    ),
    'Veterinary Knowledge Base': (
      'पशुवैद्यकीय ज्ञान भांडार',
      'पशुचिकित्सा ज्ञान भंडार',
    ),
    'Today': ('आज', 'आज'),
    'This Week': ('हा आठवडा', 'इस सप्ताह'),
    'This Month': ('हा महिना', 'इस महीने'),
    'This Year': ('हे वर्ष', 'इस वर्ष'),
    'Total Patients': ('एकूण रुग्ण', 'कुल मरीज़'),
    'Resolution Rate': ('बरे होण्याचे प्रमाण', 'उपचार सफलता दर'),
    'Avg. Consult Time': ('सरासरी सल्ला वेळ', 'औसत परामर्श समय'),
    'Surgeries / Visits': ('शस्त्रक्रिया / भेटी', 'सर्जरी / विज़िट'),
    'Diseases': ('आजार', 'रोग'),
    'Treatment': ('उपचार', 'उपचार'),
    'Prevention': ('प्रतिबंध', 'रोकथाम'),
    'Guidelines': ('मार्गदर्शक तत्त्वे', 'दिशानिर्देश'),
    'Government Disease Guidelines': (
      'शासकीय आजार मार्गदर्शक तत्त्वे',
      'सरकारी रोग दिशानिर्देश',
    ),
    'Official DAHD & State Govt. disease-wise treatment, prevention & quarantine SOPs': (
      'पशुसंवर्धन विभाग अधिकृत आजारनिहाय उपचार, प्रतिबंध आणि विलगीकरण मार्गदर्शक तत्त्वे',
      'पशुपालन विभाग के आधिकारिक रोग-वार उपचार, रोकथाम और क्वारंटाइन दिशानिर्देश',
    ),
    'Mandatory Quarantine & Reporting': (
      'अनिवार्य विलगीकरण आणि अहवाल नियम',
      'अनिवार्य क्वारंटाइन और रिपोर्टिंग नियम',
    ),

    // ── Vet Dashboard ──
    'Good Morning': ('शुभ सकाळ', 'सुप्रभात'),
    'Good Afternoon': ('शुभ दुपार', 'नमस्कार'),
    'Good Evening': ('शुभ संध्याकाळ', 'शुभ संध्या'),
    'Active Cases': ('सक्रिय प्रकरणे', 'सक्रिय मामले'),
    'Emergency': ('आणीबाणी', 'आपातकाल'),
    'Emergencies': ('आणीबाणी प्रकरणे', 'आपातकालीन'),
    'Video Consults': ('व्हिडिओ सल्ले', 'वीडियो परामर्श'),
    'Resolved Today': ('आज सोडवलेले', 'आज हल हुए'),
    'Urgent Triage & Emergency Queue': (
      'तातडीची तपासणी आणि आणीबाणी रांग',
      'तत्काल ट्राइएज और आपातकालीन कतार',
    ),
    'Today\'s Schedule': ('आजचे वेळापत्रक', 'आज का शेड्यूल'),
    'View All': ('सर्व पहा', 'सभी देखें'),
    'Quick Clinical Actions': ('त्वरित क्लिनिकल कृती', 'त्वरित क्लिनिकल कार्य'),
    'View Case': ('प्रकरण पहा', 'मामला देखें'),
    'Directions': ('दिशानिर्देश', 'दिशा-निर्देश'),
    'Farm Directions': ('शेत दिशानिर्देश', 'फ़ार्म दिशा-निर्देश'),
    'View Farm Location & Directions': (
      'शेताचे स्थान आणि मार्ग पहा',
      'फ़ार्म लोकेशन और रास्ता देखें',
    ),
    'View Farm Map & Directions': (
      'शेत नकाशा आणि मार्ग पहा',
      'फ़ार्म मैप और दिशा-निर्देश देखें',
    ),
    'Map & Directions': ('नकाशा आणि मार्ग', 'मैप और रास्ता'),

    // ── Vet Cases & Case Details ──
    'Clinical Cases': ('क्लिनिकल प्रकरणे', 'क्लिनिकल मामले'),
    'Search animal, farmer, tag or village...': (
      'प्राणी, शेतकरी, टॅग किंवा गाव शोधा...',
      'पशु, किसान, टैग या गाँव खोजें...',
    ),
    'Case Details': ('प्रकरण तपशील', 'मामले का विवरण'),
    'Overview': ('सारांश', 'अवलोकन'),
    'AI Report': ('AI अहवाल', 'AI रिपोर्ट'),
    'History': ('इतिहास', 'इतिहास'),
    'Owner': ('मालक', 'मालिक'),
    'Key Observations': ('मुख्य निरीक्षणे', 'मुख्य अवलोकन'),
    'AI Analysis': ('AI विश्लेषण', 'AI विश्लेषण'),
    'Possible Condition': ('संभाव्य आजार', 'संभावित स्थिति'),
    'Farmer\'s Description': ('शेतकऱ्याचे वर्णन', 'किसान का विवरण'),
    'Start Consultation': ('सल्लामसलत सुरू करा', 'परामर्श शुरू करें'),
    'Video Call': ('व्हिडिओ कॉल', 'वीडियो कॉल'),
    'Chat': ('चॅट', 'चैट'),
    'MODERATE RISK': ('मध्यम धोका', 'मध्यम जोखिम'),
    'CRITICAL EMERGENCY': ('अत्यंत तातडीची आणीबाणी', 'गंभीर आपातकाल'),
    'ROUTINE FOLLOW-UP': ('नियमित पाठपुरावा', 'नियमित फॉलो-अप'),
    'Run Fresh AI Health Scan': ('नवीन AI आरोग्य तपासणी करा', 'नई AI स्वास्थ्य जांच करें'),
    'Re-analyze photo, video & symptoms': (
      'फोटो, व्हिडिओ आणि लक्षणांचे पुन्हा विश्लेषण करा',
      'फ़ोटो, वीडियो और लक्षणों का पुनः विश्लेषण करें',
    ),
    'AI Analyze': ('AI विश्लेषण', 'AI विश्लेषण'),
    'AI Differential Diagnosis': ('AI निदान तुलना', 'AI विभेदक निदान'),
    'Reported Vitals & Activity Metrics': (
      'नोंदवलेले जीवनविषयक मापदंड आणि हालचाल',
      'रिपोर्ट किए गए वाइटल्स और गतिविधि',
    ),
    'Suggested Clinical Protocol & Dosage': (
      'सुचवलेला उपचार प्रोटोकॉल आणि मात्रा',
      'सुझाया गया उपचार प्रोटोकॉल और खुराक',
    ),
    'Clinical & Vaccination History': (
      'क्लिनिकल आणि लसीकरण इतिहास',
      'क्लिनिकल और टीकाकरण इतिहास',
    ),
    'Open Full Animal Medical Records': (
      'संपूर्ण प्राणी वैद्यकीय नोंदी उघडा',
      'पशु का पूरा मेडिकल रिकॉर्ड खोलें',
    ),
    'Doctor Clinical Actions': ('डॉक्टर क्लिनिकल कृती', 'डॉक्टर क्लिनिकल कार्य'),
    'Write E-Prescription (Rx)': ('ई-प्रिस्क्रिप्शन लिहा (Rx)', 'ई-प्रिस्क्रिप्शन लिखें (Rx)'),
    'Prescribe medication, dosage & withdrawal period': (
      'औषधे, मात्रा आणि दूध/मांस प्रतीक्षा कालावधी लिहा',
      'दवा, खुराक और निकासी अवधि लिखें',
    ),
    'AI Health Analysis': ('AI आरोग्य विश्लेषण', 'AI स्वास्थ्य विश्लेषण'),
    'Re-analyze images, video, vitals & symptoms': (
      'फोटो, व्हिडिओ, वाइटल्स आणि लक्षणांचे विश्लेषण करा',
      'फ़ोटो, वीडियो, वाइटल्स और लक्षणों का विश्लेषण करें',
    ),
    'Farm Location & Directions': ('शेत स्थान आणि मार्ग', 'फ़ार्म लोकेशन और रास्ता'),
    'Animal Medical Records': ('प्राणी वैद्यकीय नोंदी', 'पशु मेडिकल रिकॉर्ड'),
    'Schedule Follow-Up Visit': ('पाठपुरावा भेट निश्चित करा', 'फॉलो-अप विज़िट शेड्यूल करें'),
    'Clinical Protocol & Dosage Guide': (
      'उपचार प्रोटोकॉल आणि मात्रा मार्गदर्शक',
      'उपचार प्रोटोकॉल और खुराक गाइड',
    ),
    'Update Case Status / Escalate 1962': (
      'प्रकरण स्थिती बदला / १९६२ आणीबाणी',
      'मामले की स्थिति बदलें / 1962 आपातकाल',
    ),
    'Update Case Status': ('प्रकरण स्थिती अद्यतनित करा', 'मामले की स्थिति अपडेट करें'),
    'Under Treatment': ('उपचार सुरू', 'उपचार जारी'),
    'Follow-Up Scheduled': ('पाठपुरावा ठरवला', 'फॉलो-अप शेड्यूल'),
    'Escalated to 1962 Mobile Vet': (
      '१९६२ फिरत्या पशुवैद्यकीय सेवेकडे पाठवले',
      '1962 मोबाइल वेट को भेजा गया',
    ),
    'Resolved / Discharged': ('बरे झाले / बंद केले', 'ठीक हुआ / डिस्चार्ज'),

    // ── AI Health Analysis ──
    'Image': ('फोटो', 'इमेज'),
    'Video': ('व्हिडिओ', 'वीडियो'),
    'Symptoms': ('लक्षणे', 'लक्षण'),
    'Summary': ('सारांश', 'सारांश'),
    'AI Overlay ON': ('AI आच्छादन सुरू', 'AI ओवरले चालू'),
    'AI Overlay OFF': ('AI आच्छादन बंद', 'AI ओवरले बंद'),
    'Camera': ('कॅमेरा', 'कैमरा'),
    'Gallery': ('गॅलरी', 'गैलरी'),
    'Detected Skin Lesions': ('त्वचेवर जखमा / गाठी आढळल्या', 'त्वचा पर घाव / गांठें मिलीं'),
    'Similar Conditions': ('समान आजार', 'समान स्थितियाँ'),
    'Livestock Gait & Breathing Video Input': (
      'पशुधन चालणे आणि श्वसन व्हिडिओ इनपुट',
      'पशुधन चाल और श्वसन वीडियो इनपुट',
    ),
    'Record Video': ('व्हिडिओ रेकॉर्ड करा', 'वीडियो रिकॉर्ड करें'),
    'Upload Video': ('व्हिडिओ अपलोड करा', 'वीडियो अपलोड करें'),
    'AI Video Motion & Behavior Metrics': (
      'AI व्हिडिओ हालचाल आणि वर्तन मापन',
      'AI वीडियो गति और व्यवहार मापन',
    ),
    'Run Video AI Analysis': ('व्हिडिओ AI विश्लेषण सुरू करा', 'वीडियो AI विश्लेषण चलाएं'),
    'Analyzed': ('विश्लेषण पूर्ण', 'विश्लेषण पूर्ण'),
    'Select Observed Clinical Symptoms': (
      'दिसणारी क्लिनिकल लक्षणे निवडा',
      'देखे गए क्लिनिकल लक्षण चुनें',
    ),
    'Clinical Vitals & Doctor Notes': (
      'क्लिनिकल वाइटल्स आणि डॉक्टर नोंदी',
      'क्लिनिकल वाइटल्स और डॉक्टर नोट्स',
    ),
    'Analyze Symptoms & Generate Summary': (
      'लक्षणांचे विश्लेषण करा आणि सारांश तयार करा',
      'लक्षणों का विश्लेषण करें और सारांश बनाएं',
    ),
    'Recommended Treatment Protocol': ('शिफारस केलेला उपचार प्रोटोकॉल', 'अनुशंसित उपचार प्रोटोकॉल'),
    'Save & Update Case AI Report': (
      'जतन करा आणि प्रकरण AI अहवाल अद्यतनित करा',
      'सहेजें और मामले की AI रिपोर्ट अपडेट करें',
    ),

    // ── E-Prescription & Treatment Plan ──
    'Write E-Prescription': ('ई-प्रिस्क्रिप्शन लिहा', 'ई-प्रिस्क्रिप्शन लिखें'),
    'Doctor E-Prescription': ('डॉक्टर ई-प्रिस्क्रिप्शन', 'डॉक्टर ई-प्रिस्क्रिप्शन'),
    'Prescription': ('प्रिस्क्रिप्शन', 'प्रिस्क्रिप्शन'),
    'Treatment Plan': ('उपचार योजना', 'उपचार योजना'),
    'Add Medicine': ('औषध जोडा', 'दवा जोड़ें'),
    'Add Medication': ('औषध जोडा', 'दवा जोड़ें'),
    'Edit Medication': ('औषध संपादित करा', 'दवा संपादित करें'),
    'Notes': ('सूचना / टिपा', 'नोट्स'),
    'Edit Clinical Notes': ('क्लिनिकल सूचना संपादित करा', 'क्लिनिकल नोट्स संपादित करें'),
    'Update Notes': ('सूचना अद्यतनित करा', 'नोट्स अपडेट करें'),
    'Diagnosis & Clinical Plan': ('निदान आणि क्लिनिकल योजना', 'निदान और क्लिनिकल योजना'),
    'Step-by-Step Recovery Timeline': (
      'टप्प्याटप्प्याने बरे होण्याचे वेळापत्रक',
      'चरण-दर-चरण रिकवरी समयरेखा',
    ),
    'Milk & Meat Withdrawal Advisory': (
      'दूध आणि मांस प्रतीक्षा कालावधी सूचना',
      'दूध और मांस निकासी सलाह',
    ),
    'Save Prescription': ('प्रिस्क्रिप्शन जतन करा', 'प्रिस्क्रिप्शन सहेजें'),
    'Send to Farmer': ('शेतकऱ्याला पाठवा', 'किसान को भेजें'),

    // ── Consult & Chat ──
    'Clinical Consultations': ('क्लिनिकल सल्लामसलत', 'क्लिनिकल परामर्श'),
    'Live Queue': ('थेट रांग', 'लाइव कतार'),
    'Farmer Chat': ('शेतकरी चॅट', 'किसान चैट'),
    'Open Chat': ('चॅट उघडा', 'चैट खोलें'),
    'Connect Call': ('कॉल जोडा', 'कॉल जोड़ें'),
    'Rx Sent': ('Rx पाठवले', 'Rx भेजा गया'),
    'Just now': ('आत्ताच', 'अभी'),
    'Type a message...': ('संदेश लिहा...', 'संदेश लिखें...'),
    'View Rx': ('Rx पहा', 'Rx देखें'),
    'Saved to Device': ('डिव्हाइसवर जतन झाले', 'डिवाइस में सहेजा गया'),
    'Sent to Farmer': ('शेतकऱ्याला पाठवले', 'किसान को भेजा गया'),
    'TODAY': ('आज', 'आज'),

    // ── Schedule ──
    'Clinical Schedule': ('क्लिनिकल वेळापत्रक', 'क्लिनिकल शेड्यूल'),
    'Appointments, calendar availability and emergency shifts': (
      'भेटी, कॅलेंडर उपलब्धता आणि आणीबाणी शिफ्ट',
      'अपॉइंटमेंट, कैलेंडर उपलब्धता और आपातकालीन शिफ्ट',
    ),
    'Online for Livestock Emergencies': (
      'पशुधन आणीबाणीसाठी ऑनलाइन',
      'पशुधन आपातकाल के लिए ऑनलाइन',
    ),
    'Available to farmers for critical 1962 referrals': (
      'तातडीच्या १९६२ संदर्भांसाठी शेतकऱ्यांसाठी उपलब्ध',
      'गंभीर 1962 रेफरल के लिए किसानों के लिए उपलब्ध',
    ),
    'Clear Day': ('दिवस रिकामा करा', 'दिन खाली करें'),
    'Join Video Call': ('व्हिडिओ कॉलमध्ये सामील व्हा', 'वीडियो कॉल से जुड़ें'),
    'Add Appointment': ('भेट जोडा', 'अपॉइंटमेंट जोड़ें'),
    'Edit Appointment': ('भेट संपादित करा', 'अपॉइंटमेंट संपादित करें'),
    'No appointments scheduled for this date': (
      'या तारखेसाठी कोणतीही भेट ठरवलेली नाही',
      'इस तिथि के लिए कोई अपॉइंटमेंट निर्धारित नहीं है',
    ),

    // ── Notifications ──
    'Notifications': ('सूचना', 'सूचनाएं'),
    'Clinical Notification': ('क्लिनिकल सूचना', 'क्लिनिकल सूचना'),
    'Mark all read': ('सर्व वाचलेले चिन्हांकित करा', 'सभी पढ़ा हुआ चिह्नित करें'),
    'All': ('सर्व', 'सभी'),
    'Appointments': ('भेटी', 'अपॉइंटमेंट'),
    'Alerts': ('सतर्कता', 'अलर्ट'),
    'New Case Assigned': ('नवीन प्रकरण नेमले', 'नया मामला सौंपा गया'),
    'Cow • Skin Infection': ('गाय • त्वचा संसर्ग', 'गाय • त्वचा संक्रमण'),
    '2 minutes ago': ('२ मिनिटांपूर्वी', '2 मिनट पहले'),
    'Follow-up Reminder': ('पाठपुरावा स्मरणपत्र', 'फॉलो-अप रिमाइंडर'),
    'Rani • Buffalo': ('राणी • म्हैस', 'रानी • भैंस'),
    '1 hour ago': ('१ तासापूर्वी', '1 घंटे पहले'),
    'Emergency Case': ('आणीबाणी प्रकरण', 'आपातकालीन मामला'),
    'Goat • High Fever': ('शेळी • तीव्र ताप', 'बकरी • तेज़ बुखार'),
    '2 hours ago': ('२ तासांपूर्वी', '2 घंटे पहले'),
    'Consultation Scheduled': ('सल्लामसलत ठरवली', 'परामर्श निर्धारित'),
    'Laxmi • Cow': ('लक्ष्मी • गाय', 'लक्ष्मी • गाय'),
    'Tomorrow 10:00 AM': ('उद्या सकाळी १०:०० वाजता', 'कल सुबह 10:00 बजे'),
    'Community Alert': ('समुदाय सतर्कता', 'सामुदायिक अलर्ट'),
    'Possible outbreak in nearby area': (
      'जवळच्या परिसरात संभाव्य प्रादुर्भाव',
      'आसपास के क्षेत्र में संभावित प्रकोप',
    ),
    '1 day ago': ('१ दिवसापूर्वी', '1 दिन पहले'),
    'Call Farmer': ('शेतकऱ्याला कॉल करा', 'किसान को कॉल करें'),
    'Patient & Livestock Information': (
      'रुग्ण आणि पशुधन माहिती',
      'रोगी और पशुधन जानकारी',
    ),
    'Reported Symptoms & Vitals': (
      'नोंदवलेली लक्षणे आणि वाइटल्स',
      'रिपोर्ट किए गए लक्षण और वाइटल्स',
    ),
    'AI Diagnostic Intelligence & Protocol': (
      'AI निदान बुद्धिमत्ता आणि प्रोटोकॉल',
      'AI निदान इंटेलिजेंस और प्रोटोकॉल',
    ),
    'Active Alert': ('सक्रिय सूचना', 'सक्रिय अलर्ट'),

    // ── Maps & Directions ──
    'Open Google Maps': ('Google Maps उघडा', 'Google Maps खोलें'),
    'Copy GPS': ('GPS कॉपी करा', 'GPS कॉपी करें'),
    'Navigate': ('मार्गदर्शन सुरू करा', 'नेविगेट करें'),
    'Farm Route & Directions': ('शेत मार्ग आणि दिशानिर्देश', 'फ़ार्म रूट और दिशा-निर्देश'),

    // ── Runtime App States (Loading, Empty, Error, Offline) ──
    'Loading your data...': ('तुमचा डेटा लोड होत आहे...', 'आपका डेटा लोड हो रहा है...'),
    'No cases yet': ('अद्याप कोणतेही प्रकरण नाही', 'अभी कोई मामला नहीं है'),
    'New cases will appear here': ('नवीन प्रकरणे येथे दिसतील', 'नए मामले यहाँ दिखाई देंगे'),
    'Something went wrong': ('काहीतरी चूक झाली', 'कुछ गलत हो गया'),
    'Please try again': ('कृपया पुन्हा प्रयत्न करा', 'कृपया पुनः प्रयास करें'),
    'Retry': ('पुन्हा प्रयत्न करा', 'पुनः प्रयास करें'),
    'You are offline': ('तुम्ही ऑफलाइन आहात', 'आप ऑफ़लाइन हैं'),
    'Some features may be limited': (
      'काही सुविधा मर्यादित असू शकतात',
      'कुछ सुविधाएं सीमित हो सकती हैं',
    ),
    'Show All Cases': ('सर्व प्रकरणे पहा', 'सभी मामले देखें'),
  };
}
