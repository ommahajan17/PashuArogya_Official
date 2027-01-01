import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Model/app/app_state.dart';

class UserRoleService {
  static final UserRoleService _instance = UserRoleService._internal();
  factory UserRoleService() => _instance;
  UserRoleService._internal();

  static const String _prefPrefix = 'pashu_user_role_';
  static const String _vetApprovedPrefix = 'pashu_vet_approved_';
  static const String _vetDetailsPrefix = 'pashu_vet_details_';
  static const String _vetLoginsPrefix = 'pashu_vet_logins_';
  static const String _goshalaApprovedPrefix = 'pashu_goshala_approved_';
  static const String _goshalaDetailsPrefix = 'pashu_goshala_details_';
  static const String _goshalaLoginsPrefix = 'pashu_goshala_logins_';

  /// Pre-approved accounts removed: authority comes strictly from Spring Boot.
  static final Set<String> _preApprovedVets = {};

  /// Pre-approved accounts removed: authority comes strictly from Spring Boot.
  static final Set<String> _preApprovedGoshalas = {};

  /// Dedicated in-memory registry of registered veterinary & goshala logins
  static final Map<String, Map<String, dynamic>> _vetLoginVault = {};
  static final Map<String, Map<String, dynamic>> _goshalaLoginVault = {};

  /// Save veterinary doctor login credentials in dedicated vault.
  /// Returns `false` if this email is already permanently bound to a different role.
  Future<bool> saveVeterinarianLogin({
    required String email,
    required String password,
    required Map<String, dynamic> doctorDetails,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    final existing = await _getLocalRegisteredRole(clean);
    if (existing != null && existing != UserRole.veterinarian) {
      debugPrint(
        'UserRoleService blocked vet login vault write for $clean: '
        'already bound to ${existing.name}',
      );
      return false;
    }

    final record = {
      'email': clean,
      'doctor_name': doctorDetails['doctor_name'] ?? 'Veterinary Doctor',
      'council_reg_no': doctorDetails['council_reg_no'] ?? '',
      'council_name': doctorDetails['council_name'] ?? '',
      'primary_degree': doctorDetails['primary_degree'] ?? 'B.V.Sc & A.H.',
      'college_name': doctorDetails['college_name'] ?? '',
      'clinic_name': doctorDetails['clinic_name'] ?? '',
      'clinic_address': doctorDetails['clinic_address'] ?? '',
      'registered_at': DateTime.now().toIso8601String(),
    };

    _vetLoginVault[clean] = record;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_vetLoginsPrefix$clean', jsonEncode(record));
      await prefs.setString('pashu_last_registered_vet_email', clean);
      await prefs.remove('pashu_last_registered_vet_password');
    } catch (_) {}
    return true;
  }

  /// Local password verification is disabled; authentication is enforced by Firebase Auth.
  Future<bool> verifyVeterinarianPassword(String email, String password) async {
    return false;
  }

  /// Retrieve last registered veterinarian email for seamless sign-in prefill
  Future<String?> getLastRegisteredVetEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('pashu_last_registered_vet_email');
    } catch (_) {
      return null;
    }
  }

  /// Plaintext password persistence has been removed for security.
  Future<String?> getLastRegisteredVetPassword() async => null;

  /// Check whether a veterinarian account has received administrative approval
  Future<bool> isVeterinarianApproved(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    // 1. Check pre-approved seed veterinarians
    if (_preApprovedVets.contains(clean)) return true;

    // 2. Check local SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey('$_vetApprovedPrefix$clean')) {
        return prefs.getBool('$_vetApprovedPrefix$clean') ?? false;
      }
    } catch (_) {}

    return false;
  }

  /// Update admin approval status for a veterinarian
  Future<void> setVeterinarianApproval(String email, bool isApproved) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_vetApprovedPrefix$clean', isApproved);

      final str = prefs.getString('$_vetDetailsPrefix$clean');
      if (str != null) {
        final details = jsonDecode(str) as Map<String, dynamic>;
        details['status'] = isApproved
            ? 'APPROVED'
            : 'PENDING_ADMIN_VERIFICATION';
        details['is_verified'] = isApproved;
        await prefs.setString('$_vetDetailsPrefix$clean', jsonEncode(details));
      }
    } catch (_) {}
  }

  /// Store veterinarian clinical submission details for admin audit.
  /// Returns `false` if this email is already bound to a different role.
  Future<bool> saveVeterinarianApplication({
    required String email,
    required Map<String, dynamic> details,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    final existing = await _getLocalRegisteredRole(clean);
    if (existing != null && existing != UserRole.veterinarian) {
      debugPrint(
        'UserRoleService blocked vet application write for $clean: '
        'already bound to ${existing.name}',
      );
      return false;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_vetDetailsPrefix$clean', jsonEncode(details));
      // By default newly registered veterinarians require admin review unless pre-approved
      if (!_preApprovedVets.contains(clean)) {
        await prefs.setBool('$_vetApprovedPrefix$clean', false);
      }
    } catch (_) {}
    return true;
  }

  /// Retrieve veterinarian clinical application details
  Future<Map<String, dynamic>?> getVeterinarianApplication(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('$_vetDetailsPrefix$clean');
      if (str != null) {
        return jsonDecode(str) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  // ---------------------------------------------------------------------------
  // Goshala Vault, Application Storage & Admin Verification Gate
  // ---------------------------------------------------------------------------

  /// Save Goshala login credentials in dedicated vault.
  /// Returns `false` if this email is already bound to a different role.
  Future<bool> saveGoshalaLogin({
    required String email,
    required String password,
    required Map<String, dynamic> goshalaDetails,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    final existing = await _getLocalRegisteredRole(clean);
    if (existing != null && existing != UserRole.goshala) {
      debugPrint(
        'UserRoleService blocked goshala login vault write for $clean: '
        'already bound to ${existing.name}',
      );
      return false;
    }

    final record = {
      'email': clean,
      'goshala_name': goshalaDetails['goshala_name'] ?? 'Goshala Shelter',
      'trustee_name': goshalaDetails['trustee_name'] ?? '',
      'registration_no': goshalaDetails['registration_no'] ?? '',
      'registration_authority': goshalaDetails['registration_authority'] ?? '',
      'shelter_capacity': goshalaDetails['shelter_capacity'] ?? '',
      'district': goshalaDetails['district'] ?? '',
      'village': goshalaDetails['village'] ?? '',
      'address': goshalaDetails['address'] ?? '',
      'registered_at': DateTime.now().toIso8601String(),
    };

    _goshalaLoginVault[clean] = record;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_goshalaLoginsPrefix$clean', jsonEncode(record));
      await prefs.setString('pashu_last_registered_goshala_email', clean);
      await prefs.remove('pashu_last_registered_goshala_password');
    } catch (_) {}
    return true;
  }

  /// Local password verification is disabled; authentication is enforced by Firebase Auth.
  Future<bool> verifyGoshalaPassword(String email, String password) async {
    return false;
  }

  /// Retrieve last registered Goshala email for sign-in prefill
  Future<String?> getLastRegisteredGoshalaEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('pashu_last_registered_goshala_email');
    } catch (_) {
      return null;
    }
  }

  /// Plaintext password persistence has been removed for security.
  Future<String?> getLastRegisteredGoshalaPassword() async => null;

  /// Check whether a Goshala account has received administrative document approval
  Future<bool> isGoshalaApproved(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    // 1. Check pre-approved seed Goshalas
    if (_preApprovedGoshalas.contains(clean)) return true;

    // 2. Check local SharedPreferences approval flag
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey('$_goshalaApprovedPrefix$clean')) {
        return prefs.getBool('$_goshalaApprovedPrefix$clean') ?? false;
      }
    } catch (_) {}

    return false;
  }

  /// Update admin approval status for a Goshala
  Future<void> setGoshalaApproval(String email, bool isApproved) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_goshalaApprovedPrefix$clean', isApproved);

      final str = prefs.getString('$_goshalaDetailsPrefix$clean');
      if (str != null) {
        final details = jsonDecode(str) as Map<String, dynamic>;
        details['status'] = isApproved
            ? 'APPROVED'
            : 'PENDING_ADMIN_VERIFICATION';
        details['is_verified'] = isApproved;
        await prefs.setString(
          '$_goshalaDetailsPrefix$clean',
          jsonEncode(details),
        );
      }
    } catch (_) {}
  }

  /// Store Goshala registration & document submission details for admin audit.
  /// Returns `false` if this email is already bound to a different role.
  Future<bool> saveGoshalaApplication({
    required String email,
    required Map<String, dynamic> details,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    final existing = await _getLocalRegisteredRole(clean);
    if (existing != null && existing != UserRole.goshala) {
      debugPrint(
        'UserRoleService blocked goshala application write for $clean: '
        'already bound to ${existing.name}',
      );
      return false;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_goshalaDetailsPrefix$clean',
        jsonEncode(details),
      );
      // Newly registered Goshalas always require admin document approval before login
      if (!_preApprovedGoshalas.contains(clean)) {
        await prefs.setBool('$_goshalaApprovedPrefix$clean', false);
      }
    } catch (_) {}
    return true;
  }

  /// Retrieve stored Goshala application details
  Future<Map<String, dynamic>?> getGoshalaApplication(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('$_goshalaDetailsPrefix$clean');
      if (str != null) {
        return jsonDecode(str) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// Resolves full Goshala registration details (including owner/trustee name)
  /// across local application storage, local login vault, and Supabase fallback.
  Future<Map<String, dynamic>?> getGoshalaRegistrationDetails(
    String email, {
    bool allowRemoteFallback = true,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return null;

    final merged = <String, dynamic>{};

    void mergeNonEmpty(Map<String, dynamic>? source) {
      if (source == null) return;
      for (final entry in source.entries) {
        final existing = merged[entry.key];
        final hasExisting =
            existing != null && existing.toString().trim().isNotEmpty;
        final incoming = entry.value;
        final hasIncoming =
            incoming != null && incoming.toString().trim().isNotEmpty;
        if (!hasExisting && hasIncoming) {
          merged[entry.key] = incoming;
        }
      }
    }

    // 1. Local Goshala application record
    mergeNonEmpty(await getGoshalaApplication(clean));

    // 2. In-memory login vault
    mergeNonEmpty(_goshalaLoginVault[clean]);

    // 3. Local SharedPreferences login vault
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginStr = prefs.getString('$_goshalaLoginsPrefix$clean');
      if (loginStr != null) {
        mergeNonEmpty(jsonDecode(loginStr) as Map<String, dynamic>);
      }
    } catch (_) {}

    final hasTrustee =
        (merged['trustee_name']?.toString().trim().isNotEmpty ?? false);
    if (hasTrustee || !allowRemoteFallback) {
      return merged.isEmpty ? null : merged;
    }

    return merged.isEmpty ? null : merged;
  }

  /// Keeps local Goshala application and login records synchronized when
  /// the Goshala owner updates profile details from Edit Profile.
  Future<void> updateGoshalaProfileDetails({
    required String email,
    String? goshalaName,
    String? trusteeName,
    String? phone,
    String? village,
    String? district,
    String? shelterCapacity,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      void applyUpdates(Map<String, dynamic> target) {
        if (goshalaName != null && goshalaName.trim().isNotEmpty) {
          target['goshala_name'] = goshalaName.trim();
        }
        if (trusteeName != null && trusteeName.trim().isNotEmpty) {
          target['trustee_name'] = trusteeName.trim();
        }
        if (phone != null && phone.trim().isNotEmpty) {
          target['phone'] = phone.trim();
        }
        if (village != null && village.trim().isNotEmpty) {
          target['village'] = village.trim();
        }
        if (district != null && district.trim().isNotEmpty) {
          target['district'] = district.trim();
        }
        if (shelterCapacity != null && shelterCapacity.trim().isNotEmpty) {
          target['shelter_capacity'] = shelterCapacity.trim();
        }
      }

      final detailsStr = prefs.getString('$_goshalaDetailsPrefix$clean');
      final detailsMap = detailsStr != null
          ? Map<String, dynamic>.from(jsonDecode(detailsStr) as Map)
          : <String, dynamic>{'email': clean};
      applyUpdates(detailsMap);
      await prefs.setString(
        '$_goshalaDetailsPrefix$clean',
        jsonEncode(detailsMap),
      );

      final loginStr = prefs.getString('$_goshalaLoginsPrefix$clean');
      if (loginStr != null) {
        final loginMap = Map<String, dynamic>.from(jsonDecode(loginStr) as Map);
        applyUpdates(loginMap);
        await prefs.setString(
          '$_goshalaLoginsPrefix$clean',
          jsonEncode(loginMap),
        );
        _goshalaLoginVault[clean] = loginMap;
      } else if (_goshalaLoginVault.containsKey(clean)) {
        final loginMap = Map<String, dynamic>.from(_goshalaLoginVault[clean]!);
        applyUpdates(loginMap);
        _goshalaLoginVault[clean] = loginMap;
      }
    } catch (_) {}
  }

  @visibleForTesting
  void clearMemoryCachesForTesting() {
    _memoryCache.clear();
    _vetLoginVault.clear();
    _goshalaLoginVault.clear();
  }

  /// In-memory cache of resolved email-to-role mappings
  final Map<String, UserRole> _memoryCache = {};

  /// Pre-seeded demo role mappings removed: role authority comes from Spring Boot /identity/me.
  static final Map<String, UserRole> _seedAccounts = {};

  /// Parse a string into a known [UserRole]
  UserRole? parseRole(String? roleStr) {
    if (roleStr == null || roleStr.trim().isEmpty) return null;
    final clean = roleStr
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll(' ', '');
    for (final role in UserRole.values) {
      final nameClean = role.name
          .toLowerCase()
          .replaceAll('_', '')
          .replaceAll(' ', '');
      if (nameClean == clean) return role;
    }
    if (clean.contains('vet') || clean.contains('doctor')) {
      return UserRole.veterinarian;
    }
    if (clean.contains('medical') ||
        clean.contains('pharmacy') ||
        clean.contains('chemist') ||
        clean.contains('store')) {
      return UserRole.medicalStore;
    }
    if (clean.contains('goshala') ||
        clean.contains('gaushala') ||
        clean.contains('shelter')) {
      return UserRole.goshala;
    }
    if (clean.contains('farmer') || clean.contains('kisan')) {
      return UserRole.farmer;
    }
    return null;
  }

  /// Resolve role from local sources only (memory cache -> seed accounts ->
  /// authoritative SharedPreferences primary key -> vet/goshala vaults).
  Future<UserRole?> _getLocalRegisteredRole(String clean) async {
    if (clean.isEmpty) return null;

    // 1. Check in-memory cache
    if (_memoryCache.containsKey(clean)) {
      return _memoryCache[clean];
    }

    // 2. Check seed accounts
    if (_seedAccounts.containsKey(clean)) {
      final role = _seedAccounts[clean]!;
      _memoryCache[clean] = role;
      return role;
    }

    // 3. Check SharedPreferences local storage — primary role key takes precedence
    // over auxiliary vet/goshala vault keys so an earlier role binding can never be
    // overridden by a stray registration attempt.
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedRole = prefs.getString('$_prefPrefix$clean');
      if (storedRole != null) {
        final parsed = parseRole(storedRole);
        if (parsed != null) {
          _memoryCache[clean] = parsed;
          return parsed;
        }
      }
      if (_vetLoginVault.containsKey(clean) ||
          prefs.containsKey('$_vetLoginsPrefix$clean') ||
          prefs.containsKey('$_vetDetailsPrefix$clean')) {
        _memoryCache[clean] = UserRole.veterinarian;
        return UserRole.veterinarian;
      }
      if (_goshalaLoginVault.containsKey(clean) ||
          prefs.containsKey('$_goshalaLoginsPrefix$clean') ||
          prefs.containsKey('$_goshalaDetailsPrefix$clean')) {
        _memoryCache[clean] = UserRole.goshala;
        return UserRole.goshala;
      }
    } catch (e) {
      debugPrint('UserRoleService prefs read note: $e');
    }

    return null;
  }

  /// Get the registered role for an email address.
  /// Checks memory cache -> pre-seeded accounts -> SharedPreferences -> Supabase profile -> heuristic fallback.
  Future<UserRole?> getRegisteredRole(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return null;

    // 1-3. Check local sources (cache, seeds, authoritative prefs key, vaults)
    final localRole = await _getLocalRegisteredRole(clean);
    if (localRole != null) return localRole;

    // 4. Heuristic fallback based on known domain/patterns
    if (clean.contains('.vet@') ||
        clean.startsWith('dr.') ||
        clean.contains('doctor')) {
      return UserRole.veterinarian;
    }
    if (clean.contains('pharmacy') || clean.contains('medicalstore')) {
      return UserRole.medicalStore;
    }
    if (clean.contains('goshala') || clean.contains('gaushala')) {
      return UserRole.goshala;
    }

    return null;
  }

  /// Save and persist a user's registered role in cache and SharedPreferences.
  /// Strict 1-email = 1-role policy: refuses to overwrite an existing different role
  /// unless [force] is explicitly set (returns `false` when rejected).
  Future<bool> registerRole(
    String email,
    UserRole role, {
    bool force = false,
  }) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;

    if (!force) {
      final existing = await _getLocalRegisteredRole(clean);
      if (existing != null && existing != role) {
        debugPrint(
          'UserRoleService blocked role overwrite for $clean: '
          'already bound to ${existing.name}, rejected ${role.name}',
        );
        return false;
      }
    }

    _memoryCache[clean] = role;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefPrefix$clean', role.name);
    } catch (e) {
      debugPrint('UserRoleService prefs write note: $e');
    }
    return true;
  }

  /// Validate if credentials for [email] are authorized to enter [targetPortalRole]
  Future<RoleAuthorizationResult> validateAuthorization({
    required String email,
    required UserRole targetPortalRole,
  }) async {
    final registeredRole = await getRegisteredRole(email);

    // If no role is registered yet (brand new registration), grant access and bind role
    if (registeredRole == null) {
      return RoleAuthorizationResult(
        isAuthorized: true,
        targetRole: targetPortalRole,
        registeredRole: null,
      );
    }

    // If registered role matches target portal role
    if (registeredRole == targetPortalRole) {
      return RoleAuthorizationResult(
        isAuthorized: true,
        targetRole: targetPortalRole,
        registeredRole: registeredRole,
      );
    }

    // Role Mismatch! Block login attempt
    return RoleAuthorizationResult(
      isAuthorized: false,
      targetRole: targetPortalRole,
      registeredRole: registeredRole,
      errorMessage:
          'This account ($email) is registered as a ${registeredRole.label}. '
          'You cannot sign in to the ${targetPortalRole.label} portal with ${registeredRole.label} credentials.',
    );
  }
}

class RoleAuthorizationResult {
  const RoleAuthorizationResult({
    required this.isAuthorized,
    required this.targetRole,
    this.registeredRole,
    this.errorMessage,
  });

  final bool isAuthorized;
  final UserRole targetRole;
  final UserRole? registeredRole;
  final String? errorMessage;
}
