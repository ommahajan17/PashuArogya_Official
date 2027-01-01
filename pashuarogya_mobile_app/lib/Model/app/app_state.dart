import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Services/backend_identity_repository.dart';
import 'app_translations.dart';

enum UserRole { farmer, veterinarian, goshala, medicalStore }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.farmer => 'Farmer',
    UserRole.veterinarian => 'Veterinarian',
    UserRole.goshala => 'Goshala',
    UserRole.medicalStore => 'Medical Store',
  };
  String get description => switch (this) {
    UserRole.farmer => 'Manage your animals and get AI health support',
    UserRole.veterinarian => 'Provide expert care and manage consultations',
    UserRole.goshala => 'Manage shelter, animals and care',
    UserRole.medicalStore =>
      'Manage pharmacy inventory and fulfill medicine orders',
  };
}

class AppState extends ChangeNotifier {
  static AppState? _currentInstance;

  AppState() {
    _currentInstance = this;
  }

  static AppState get instance => _currentInstance ?? AppState();
  static bool get isVeterinarian =>
      _currentInstance?.role == UserRole.veterinarian;
  static bool get isGoshala => _currentInstance?.role == UserRole.goshala;
  static bool get isMedicalStore =>
      _currentInstance?.role == UserRole.medicalStore;
  static UserRole? get currentRole => _currentInstance?.role;

  static const _onboardKey = 'onboarding_completed';
  static const _languageKey = 'selected_language';
  static const _roleKey = 'selected_role';
  static const _authKey = 'user_authenticated';
  static const _emailKey = 'user_email';
  static const _phoneKey = 'user_phone';
  static const _nameKey = 'user_name';
  static const _ownerNameKey = 'user_owner_name';
  static const _villageKey = 'user_village';
  static const _districtKey = 'user_district';
  static const _photoKey = 'user_photo_url';
  static const _verifiedKey = 'user_verified';
  static const _dpdpKey = 'dpdp_consent_accepted';
  static const _dpdpTimeKey = 'dpdp_consent_timestamp';
  static const _livestockCountKey = 'user_livestock_count';
  static const _darkModeKey = 'pashu_is_dark_mode';

  bool onboardingCompleted = false;
  bool languageSelected = false;
  String language = 'English';

  bool get isMarathi {
    final l = language.toLowerCase();
    return l.contains('मराठी') || l.contains('marathi');
  }

  bool get isHindi {
    final l = language.toLowerCase();
    return l.contains('हिन्') || l.contains('हिंदी') || l.contains('hindi');
  }

  bool get isEnglish => !isMarathi && !isHindi;

  String tr({required String en, String? mr, String? hi}) {
    if (isMarathi && mr != null && mr.isNotEmpty) return mr;
    if (isHindi && hi != null && hi.isNotEmpty) return hi;
    return en;
  }

  UserRole? role;
  bool authenticated = false;
  bool isDarkMode = false;

  /// Dark theme is only active after logging into an account; all pre-login
  /// pages (onboarding, language, role selection, sign in, register, OTP,
  /// verification) always render in Light Theme.
  bool get effectiveDarkMode => authenticated && isDarkMode;

  /// Formats an email local-part like `jayesh.patil@gmail.com` into `Jayesh Patil`.
  static String nameFromEmail(String? rawEmail) {
    final clean = rawEmail?.trim() ?? '';
    if (clean.isEmpty || !clean.contains('@')) return '';
    final local = clean.split('@').first.trim();
    if (local.isEmpty) return '';
    final parts = local
        .split(RegExp(r'[._\-+]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    return parts
        .map(
          (p) => p.length == 1
              ? p.toUpperCase()
              : '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  /// Normalizes a veterinarian display name with a clean `Dr. ` prefix
  /// (e.g. `Jayesh N` or `Dr.Jayesh N` -> `Dr. Jayesh N`).
  static String formatDoctorName(
    String raw, {
    String fallback = 'Veterinarian',
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;
    final lower = trimmed.toLowerCase();
    if (lower == 'veterinarian' || lower == 'veterinary doctor') {
      return trimmed;
    }
    final stripped = trimmed
        .replaceFirst(RegExp(r'^(dr\.?\s*)+', caseSensitive: false), '')
        .trim();
    if (stripped.isEmpty) return fallback;
    return 'Dr. $stripped';
  }

  /// Resolved name for the currently logged-in user without any fake static person name.
  String get resolvedUserName {
    final direct = displayName?.trim() ?? '';
    if (direct.isNotEmpty) return direct;
    final fromEmail = nameFromEmail(email);
    if (fromEmail.isNotEmpty) return fromEmail;
    final cleanPhone = phone?.trim() ?? '';
    if (cleanPhone.isNotEmpty) return cleanPhone;
    return role?.label ?? 'Farmer';
  }

  /// Resolved doctor display name for the currently logged-in veterinarian
  /// without falling back to any static placeholder doctor name.
  String get resolvedDoctorName {
    final direct = displayName?.trim() ?? '';
    if (direct.isNotEmpty) return formatDoctorName(direct);
    final fromEmail = nameFromEmail(email);
    if (fromEmail.isNotEmpty) return formatDoctorName(fromEmail);
    final cleanPhone = phone?.trim() ?? '';
    if (cleanPhone.isNotEmpty) return cleanPhone;
    return 'Veterinarian';
  }

  String? email;
  String? phone;
  String? displayName;
  String? ownerName;
  String? photoUrl;
  String? village;
  String? district;
  String? livestockCount;
  bool isVerified = false;
  String? aadhaarFront;
  String? aadhaarBack;
  bool dpdpConsentAccepted = false;
  String? dpdpConsentTimestamp;
  int recoveryEpoch = 0;

  /// Triggers a clean UI recovery rebuild after a global runtime error retry.
  void notifyRecovery() {
    recoveryEpoch++;
    notifyListeners();
  }

  static const _emailRolePrefix = 'pashu_user_role_';

  Future<void> _persistImmutableEmailRole(
    SharedPreferences prefs,
    String emailAddress,
    UserRole userRole,
  ) async {
    final clean = emailAddress.trim().toLowerCase();
    if (clean.isEmpty) return;
    final key = '$_emailRolePrefix$clean';
    if (!prefs.containsKey(key)) {
      await prefs.setString(key, userRole.name);
    }
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    onboardingCompleted = p.getBool(_onboardKey) ?? false;
    languageSelected = p.containsKey(_languageKey);
    language = p.getString(_languageKey) ?? 'English';
    isDarkMode = p.getBool(_darkModeKey) ?? false;
    livestockCount = p.getString(_livestockCountKey);
    if (livestockCount != null) {
      AnimalsController().syncFarmCapacity(livestockCount);
    }

    final savedRole = p.getString(_roleKey);
    if (savedRole != null) {
      for (final candidate in UserRole.values) {
        if (candidate.name == savedRole) role = candidate;
      }
    } else {
      role = null;
    }

    authenticated = p.getBool(_authKey) ?? false;
    email = p.getString(_emailKey);
    phone = p.getString(_phoneKey);
    displayName = p.getString(_nameKey);
    ownerName = p.getString(_ownerNameKey);
    photoUrl = p.getString(_photoKey);
    village = p.getString(_villageKey);
    district = p.getString(_districtKey);
    isVerified = p.getBool(_verifiedKey) ?? false;
    dpdpConsentAccepted = p.getBool(_dpdpKey) ?? false;
    dpdpConsentTimestamp = p.getString(_dpdpTimeKey);
    if (authenticated &&
        email != null &&
        email!.trim().isNotEmpty &&
        role != null) {
      await _persistImmutableEmailRole(p, email!, role!);
    }
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingCompleted = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_onboardKey, true);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    language = value;
    languageSelected = true;
    final p = await SharedPreferences.getInstance();
    await p.setString(_languageKey, value);
    notifyListeners();
  }

  Future<void> setRole(UserRole value) async {
    role = value;
    final p = await SharedPreferences.getInstance();
    await p.setString(_roleKey, value.name);
    notifyListeners();
  }

  Future<void> clearRole() async {
    role = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_roleKey);
    notifyListeners();
  }

  Future<void> loginWithPhone(String phoneNumber) async {
    phone = phoneNumber;
    authenticated = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_authKey, true);
    await p.setString(_phoneKey, phoneNumber);
    notifyListeners();
  }

  Future<void> loginWithEmail(String emailAddress) async {
    email = emailAddress;
    authenticated = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_authKey, true);
    await p.setString(_emailKey, emailAddress);
    notifyListeners();
  }

  Future<void> loginWithGoogle({
    required String userEmail,
    required String? name,
    String? photo,
  }) async {
    email = userEmail;
    if (name != null && name.isNotEmpty) displayName = name;
    if (photo != null) photoUrl = photo;
    authenticated = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_authKey, true);
    await p.setString(_emailKey, userEmail);
    if (name != null) await p.setString(_nameKey, name);
    if (photo != null) await p.setString(_photoKey, photo);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String villageName,
    required String districtName,
    String? ownerName,
    String? phoneNum,
    String? farmCapacity,
    String? photo,
  }) async {
    displayName = name;
    if (ownerName != null) {
      this.ownerName = ownerName.trim().isNotEmpty ? ownerName.trim() : null;
    }
    village = villageName;
    district = districtName;
    if (phoneNum != null && phoneNum.trim().isNotEmpty) phone = phoneNum.trim();
    if (photo != null) photoUrl = photo;
    if (farmCapacity != null) {
      livestockCount = farmCapacity;
      AnimalsController().syncFarmCapacity(farmCapacity);
    }
    final p = await SharedPreferences.getInstance();
    await p.setString(_nameKey, name);
    if (ownerName != null) {
      if (this.ownerName != null) {
        await p.setString(_ownerNameKey, this.ownerName!);
      } else {
        await p.remove(_ownerNameKey);
      }
    }
    await p.setString(_villageKey, villageName);
    await p.setString(_districtKey, districtName);
    if (phoneNum != null && phoneNum.trim().isNotEmpty) {
      await p.setString(_phoneKey, phoneNum.trim());
    }
    if (photo != null) {
      if (photo.isNotEmpty) {
        await p.setString(_photoKey, photo);
      } else {
        photoUrl = null;
        await p.remove(_photoKey);
      }
    }
    if (farmCapacity != null) {
      await p.setString(_livestockCountKey, farmCapacity);
    }
    notifyListeners();
  }

  Future<void> setOwnerName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || ownerName == trimmed) return;
    ownerName = trimmed;
    final p = await SharedPreferences.getInstance();
    await p.setString(_ownerNameKey, trimmed);
    notifyListeners();
  }

  Future<void> updateProfilePhoto(String? photo) async {
    photoUrl = (photo != null && photo.isNotEmpty) ? photo : null;
    final p = await SharedPreferences.getInstance();
    if (photoUrl != null) {
      await p.setString(_photoKey, photoUrl!);
    } else {
      await p.remove(_photoKey);
    }
    notifyListeners();
  }

  Future<void> setLivestockCount(String count) async {
    livestockCount = count;
    final p = await SharedPreferences.getInstance();
    await p.setString(_livestockCountKey, count);
    AnimalsController().syncFarmCapacity(count);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    isDarkMode = value;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_darkModeKey, value);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    await setDarkMode(!isDarkMode);
  }

  Future<void> submitIdVerification({
    required String frontPath,
    required String backPath,
    bool verified = false,
  }) async {
    aadhaarFront = frontPath;
    aadhaarBack = backPath;
    isVerified = verified;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_verifiedKey, verified);
    notifyListeners();
  }

  Future<void> recordPrivacyConsent({bool accepted = true}) async {
    dpdpConsentAccepted = accepted;
    dpdpConsentTimestamp = DateTime.now().toUtc().toIso8601String();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_dpdpKey, accepted);
    await p.setString(_dpdpTimeKey, dpdpConsentTimestamp!);
    notifyListeners();
  }

  Future<void> withdrawDpdpConsent() async {
    dpdpConsentAccepted = false;
    dpdpConsentTimestamp = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_dpdpKey);
    await p.remove(_dpdpTimeKey);
    notifyListeners();
  }

  Future<void> signOut() async {
    final activeEmail = email;
    final activeRole = role;
    final wasAuthenticated = authenticated;
    authenticated = false;
    email = null;
    phone = null;
    displayName = null;
    ownerName = null;
    photoUrl = null;
    village = null;
    district = null;
    livestockCount = null;
    isVerified = false;
    aadhaarFront = null;
    aadhaarBack = null;
    dpdpConsentAccepted = false;
    dpdpConsentTimestamp = null;
    final p = await SharedPreferences.getInstance();
    if (wasAuthenticated &&
        activeEmail != null &&
        activeEmail.trim().isNotEmpty &&
        activeRole != null) {
      await _persistImmutableEmailRole(p, activeEmail, activeRole);
    }
    await p.setBool(_authKey, false);
    await p.remove(_emailKey);
    await p.remove(_phoneKey);
    await p.remove(_nameKey);
    await p.remove(_ownerNameKey);
    await p.remove(_photoKey);
    await p.remove(_villageKey);
    await p.remove(_districtKey);
    await p.remove(_livestockCountKey);
    await p.remove(_verifiedKey);
    await p.remove(_dpdpKey);
    await p.remove(_dpdpTimeKey);
    AnimalsController().clearSession();
    notifyListeners();
  }

  /// Statutory Account Deletion (Section 12 DPDP Act 2023 & Indian Veterinary Record-Keeping)
  /// Deactivates user access on the server FIRST before removing local session state.
  Future<void> deleteAccount() async {
    await BackendIdentityRepository().deactivateCurrentUser();

    authenticated = false;
    email = null;
    phone = null;
    displayName = null;
    ownerName = null;
    photoUrl = null;
    village = null;
    district = null;
    livestockCount = null;
    isVerified = false;
    aadhaarFront = null;
    aadhaarBack = null;
    dpdpConsentAccepted = false;
    dpdpConsentTimestamp = null;

    final p = await SharedPreferences.getInstance();
    await p.setBool(_authKey, false);
    await p.remove(_emailKey);
    await p.remove(_phoneKey);
    await p.remove(_nameKey);
    await p.remove(_ownerNameKey);
    await p.remove(_photoKey);
    await p.remove(_villageKey);
    await p.remove(_districtKey);
    await p.remove(_livestockCountKey);
    await p.remove(_verifiedKey);
    await p.remove(_dpdpKey);
    await p.remove(_dpdpTimeKey);

    AnimalsController().clearSession();
    notifyListeners();
  }

  Future<void> resetAll() async {
    final p = await SharedPreferences.getInstance();
    await p.clear();
    onboardingCompleted = false;
    languageSelected = false;
    authenticated = false;
    role = null;
    email = null;
    phone = null;
    displayName = null;
    ownerName = null;
    photoUrl = null;
    village = null;
    district = null;
    livestockCount = null;
    isVerified = false;
    isDarkMode = false;
    aadhaarFront = null;
    aadhaarBack = null;
    dpdpConsentAccepted = false;
    dpdpConsentTimestamp = null;
    AnimalsController().clearSession();
    notifyListeners();
  }
}

class AppLanguage {
  static bool get isEnglish => AppState.instance.isEnglish;
  static bool get isMarathi => AppState.instance.isMarathi;
  static bool get isHindi => AppState.instance.isHindi;

  static String tr({required String en, String? mr, String? hi}) {
    return AppState.instance.tr(en: en, mr: mr, hi: hi);
  }

  /// Translates an English UI label using the centralized Marathi/Hindi dictionary.
  static String t(String en) {
    return AppTranslations.translate(
      en,
      isMarathi: isMarathi,
      isHindi: isHindi,
    );
  }

  /// Cleans bilingual strings formatted like "English (मराठी)" to return
  /// only "English" when the app is in English mode.
  static String clean(String text) {
    if (isEnglish) {
      return text
          .replaceAll(RegExp(r'\s*\([^\)]*[\u0900-\u097F][^\)]*\)'), '')
          .replaceAll(RegExp(r'\s*/\s*[\u0900-\u097F\s]+'), '')
          .trim();
    }
    return text;
  }
}
