import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({required this.state, super.key});
  final AppState state;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  final BackendIdentityRepository _identityRepository =
      BackendIdentityRepository();

  String? _profileImagePath;
  bool _isSaving = false;
  late final TextEditingController _nameController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _villageController;
  late final TextEditingController _districtController;
  late final TextEditingController _farmCapacityController;
  late final TextEditingController _emailController;
  late final TextEditingController _qualificationController;
  late final TextEditingController _regNumberController;
  late final TextEditingController _specializationController;
  late final TextEditingController _experienceYearsController;
  late final TextEditingController _serviceAreaController;
  String _consultationMode = 'BOTH';
  bool _ownerEditedByUser = false;

  bool get _isGoshala => widget.state.role == UserRole.goshala;
  bool get _isFarmer => widget.state.role == UserRole.farmer;
  bool get _isVet => widget.state.role == UserRole.veterinarian;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _profileImagePath = s.photoUrl;
    _nameController = TextEditingController(
      text: (s.displayName != null && s.displayName!.trim().isNotEmpty)
          ? s.displayName!.trim()
          : AppState.nameFromEmail(s.email),
    );
    _ownerNameController = TextEditingController(
      text: s.ownerName?.trim() ?? '',
    );
    _phoneController = TextEditingController(
      text: (s.phone != null && s.phone!.isNotEmpty)
          ? s.phone
          : '',
    );
    _villageController = TextEditingController(
      text: s.village ?? '',
    );
    _districtController = TextEditingController(
      text: s.district ?? '',
    );
    _farmCapacityController = TextEditingController(
      text: (s.livestockCount != null && s.livestockCount!.isNotEmpty)
          ? s.livestockCount
          : '',
    );
    _emailController = TextEditingController(
      text: (s.email != null && s.email!.trim().isNotEmpty)
          ? s.email!.trim()
          : '',
    );
    _qualificationController = TextEditingController();
    _regNumberController = TextEditingController();
    _specializationController = TextEditingController();
    _experienceYearsController = TextEditingController();
    _serviceAreaController = TextEditingController();
    if (_isFarmer || _isGoshala || _isVet) _hydrateBackendProfile();
  }

  Future<void> _hydrateBackendProfile() async {
    try {
      final profile = await _identityRepository.getCurrentProfile();
      if (profile == null || !mounted) return;
      setState(() {
        final village = profile['village']?.toString().trim();
        final district = profile['district']?.toString().trim();
        if (village != null && village.isNotEmpty) {
          _villageController.text = village;
        }
        if (district != null && district.isNotEmpty) {
          _districtController.text = district;
        }
        if (_isVet) {
          _qualificationController.text =
              profile['qualification']?.toString().trim() ?? '';
          _regNumberController.text =
              profile['registration_number']?.toString().trim() ?? '';
          _specializationController.text =
              profile['specialization']?.toString().trim() ?? '';
          final exp = profile['experience_years'];
          _experienceYearsController.text = exp == null ? '' : exp.toString();
          _serviceAreaController.text =
              profile['service_area']?.toString().trim() ?? '';
          final mode = profile['consultation_mode']?.toString().trim().toUpperCase();
          if (mode == 'ONLINE' || mode == 'CLINIC' || mode == 'HOME_VISIT' || mode == 'BOTH') {
            _consultationMode = mode!;
          }
        }
        if (_isGoshala) {
          final name = profile['name']?.toString().trim();
          final contactPerson = profile['contact_person']?.toString().trim();
          final phone = profile['phone']?.toString().trim();
          final capacity = profile['capacity']?.toString().trim();
          if (name != null && name.isNotEmpty) _nameController.text = name;
          if (!_ownerEditedByUser &&
              contactPerson != null &&
              contactPerson.isNotEmpty) {
            _ownerNameController.text = contactPerson;
          }
          if (phone != null && phone.isNotEmpty) _phoneController.text = phone;
          if (capacity != null && capacity.isNotEmpty) {
            _farmCapacityController.text = capacity;
          }
        }
      });
    } on BackendApiException catch (error) {
      if (error.statusCode == 404 || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load your profile: ${error.message}')),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load your server profile.')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    _farmCapacityController.dispose();
    _emailController.dispose();
    _qualificationController.dispose();
    _regNumberController.dispose();
    _specializationController.dispose();
    _experienceYearsController.dispose();
    _serviceAreaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        try {
          final status = await Permission.camera.request();
          if (status.isPermanentlyDenied) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLanguage.tr(
                    en: 'Camera permission denied. Please allow camera in settings.',
                    mr: 'कॅमेरा परवानगी नाकारली. कृपया सेटिंग्जमध्ये परवानगी द्या.',
                    hi: 'कैमरा अनुमति अस्वीकृत। कृपया सेटिंग्स में अनुमति दें।',
                  )),
                  action: SnackBarAction(
                    label: 'Settings',
                    onPressed: () => openAppSettings(),
                  ),
                ),
              );
            }
            return;
          }
        } catch (_) {
          // Fall back gracefully if permission_handler not available on platform
        }
      }

      final XFile? file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (file != null) {
        setState(() {
          _profileImagePath = file.path;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Photo preview selected. Server photo upload is not available yet.',
              ),
              backgroundColor: Brand.forest,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLanguage.tr(
              en: 'Unable to select photo: $e',
              mr: 'फोटो निवडता आला नाही: $e',
              hi: 'फ़ोटो चुनने में असमर्थ: $e',
            )),
            backgroundColor: Brand.danger,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _showPhotoOptionsSheet() async {
    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(sheetContext).padding.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title
              Text(
                AppLanguage.tr(
                  en: 'Profile Photo',
                  mr: 'प्रोफाइल फोटो',
                  hi: 'प्रोफ़ाइल फ़ोटो',
                ),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppLanguage.tr(
                  en: 'Select an option to update your photo',
                  mr: 'फोटो अपडेट करण्यासाठी पर्याय निवडा',
                  hi: 'फ़ोटो अपडेट करने के लिए विकल्प चुनें',
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 20),

              // Option 1: Take Photo (Camera)
              _buildPhotoOptionTile(
                keyName: 'take_photo_tile',
                icon: Icons.camera_alt_rounded,
                iconColor: Brand.forest,
                iconBg: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
                title: AppLanguage.tr(en: 'Take Photo', mr: 'फोटो काढा', hi: 'फ़ोटो लें'),
                subtitle: AppLanguage.tr(
                  en: 'Open camera to capture new photo',
                  mr: 'कॅमेरा उघडून नवीन फोटो काढा',
                  hi: 'कैमरा खोलकर नया फ़ोटो लें',
                ),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              const SizedBox(height: 12),

              // Option 2: Upload Photo (File Explorer / Gallery)
              _buildPhotoOptionTile(
                keyName: 'upload_photo_tile',
                icon: Icons.folder_open_rounded,
                iconColor: const Color(0xFF0284C7),
                iconBg: isDark ? const Color(0xFF0C4A6E) : const Color(0xFFE0F2FE),
                title: AppLanguage.tr(en: 'Upload Photo', mr: 'फोटो अपलोड करा', hi: 'फ़ोटो अपलोड करें'),
                subtitle: AppLanguage.tr(
                  en: 'Choose from file explorer or gallery',
                  mr: 'फाइल एक्सप्लोरर किंवा गॅलरीमधून निवडा',
                  hi: 'फ़ाइल एक्सप्लोरर या गैलरी से चुनें',
                ),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),

              if (_profileImagePath != null && _profileImagePath!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildPhotoOptionTile(
                  keyName: 'remove_photo_tile',
                  icon: Icons.delete_outline_rounded,
                  iconColor: Brand.danger,
                  iconBg: isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2),
                  title: AppLanguage.tr(en: 'Remove Photo', mr: 'फोटो हटवा', hi: 'फ़ोटो हटाएं'),
                  subtitle: AppLanguage.tr(
                    en: 'Revert to default initials avatar',
                    mr: 'डिफॉल्ट अक्षराच्या अवतारावर परत जा',
                    hi: 'डिफ़ॉल्ट आद्याक्षर अवतार पर वापस जाएं',
                  ),
                  isDark: isDark,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _profileImagePath = null;
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Photo preview removed.'),
                          backgroundColor: Brand.forest,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotoOptionTile({
    required String keyName,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key(keyName),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkBg : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Brand.darkBorder : Brand.border,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? Brand.darkBorder : const Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;
    if (!_isFarmer && !_isGoshala && !_isVet) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This profile form is not configured for your account role.',
          ),
        ),
      );
      return;
    }

    final trimmedName = _nameController.text.trim();
    final trimmedOwner = _ownerNameController.text.trim();
    final trimmedPhone = _phoneController.text.trim();
    final trimmedVillage = _villageController.text.trim();
    final trimmedDistrict = _districtController.text.trim();
    final trimmedCapacity = _farmCapacityController.text.trim();
    final capacity = _isGoshala && trimmedCapacity.isNotEmpty
        ? int.tryParse(trimmedCapacity)
        : null;
    if (_isGoshala && trimmedCapacity.isNotEmpty && capacity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter capacity as a whole number.')),
      );
      return;
    }
    final expText = _experienceYearsController.text.trim();
    final expYears = _isVet && expText.isNotEmpty ? int.tryParse(expText) : null;
    if (_isVet && expText.isNotEmpty && (expYears == null || expYears < 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter experience years as a whole number.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    var serverSaved = false;
    String? errorMessage;
    try {
      final currentProfile =
          await _identityRepository.getCurrentProfile() ??
          const <String, Object?>{};
      if (_isFarmer) {
        await _identityRepository.saveFarmerProfile(
          fullName: trimmedName,
          village: trimmedVillage,
          district: trimmedDistrict,
          state: _profileText(currentProfile, 'state'),
          address: _profileText(currentProfile, 'address'),
          farmName: _profileText(currentProfile, 'farm_name'),
          farmSize: _profileNumber(currentProfile, 'farm_size'),
          latitude: _profileDouble(currentProfile, 'latitude'),
          longitude: _profileDouble(currentProfile, 'longitude'),
        );
      } else if (_isVet) {
        await _identityRepository.saveVeterinarianProfile(
          qualification: _qualificationController.text.trim(),
          registrationNumber: _regNumberController.text.trim(),
          specialization: _specializationController.text.trim().isEmpty
              ? null
              : _specializationController.text.trim(),
          experienceYears: expYears,
          serviceArea: _serviceAreaController.text.trim().isEmpty
              ? null
              : _serviceAreaController.text.trim(),
          consultationMode: _consultationMode,
          latitude: _profileDouble(currentProfile, 'latitude'),
          longitude: _profileDouble(currentProfile, 'longitude'),
        );
      } else {
        await _identityRepository.saveGoshalaProfile(
          name: trimmedName,
          contactPerson: trimmedOwner,
          phone: trimmedPhone,
          village: trimmedVillage,
          district: trimmedDistrict,
          address: _profileText(currentProfile, 'address'),
          capacity: capacity,
          latitude: _profileDouble(currentProfile, 'latitude'),
          longitude: _profileDouble(currentProfile, 'longitude'),
        );
      }
      serverSaved = true;
      if (!_isVet) {
        await widget.state.updateProfile(
          name: trimmedName,
          ownerName: _isGoshala ? trimmedOwner : null,
          phoneNum: _isGoshala ? trimmedPhone : null,
          villageName: trimmedVillage,
          districtName: trimmedDistrict,
          farmCapacity: _isGoshala ? trimmedCapacity : null,
        );
      }
    } on BackendApiException catch (error) {
      errorMessage = 'Profile was not saved: ${error.message}';
    } on Exception {
      errorMessage = serverSaved
          ? 'The server saved your profile, but the local profile cache did not update. Reload your profile.'
          : 'Profile was not saved. Please try again.';
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    if (errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved to your PashuArogya account.'),
        backgroundColor: Brand.forest,
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  static String? _profileText(Map<String, Object?> profile, String key) {
    final value = profile[key]?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  static num? _profileNumber(Map<String, Object?> profile, String key) {
    final value = profile[key];
    if (value is num) return value;
    return value == null ? null : num.tryParse(value.toString());
  }

  static double? _profileDouble(Map<String, Object?> profile, String key) {
    final value = profile[key];
    if (value is num) return value.toDouble();
    return value == null ? null : double.tryParse(value.toString());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark || widget.state.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Brand.forest),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            children: [
              // Avatar with camera badge
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      key: const Key('profile_avatar_tap'),
                      onTap: _showPhotoOptionsSheet,
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: isDark ? const Color(0xFF1E3A2F) : Brand.pale,
                        backgroundImage: (_profileImagePath != null && _profileImagePath!.isNotEmpty)
                            ? (_profileImagePath!.startsWith('http')
                                ? NetworkImage(_profileImagePath!) as ImageProvider
                                : FileImage(File(_profileImagePath!)))
                            : null,
                        onBackgroundImageError: (_profileImagePath != null && _profileImagePath!.isNotEmpty)
                            ? (_, _) {
                                if (mounted) {
                                  setState(() => _profileImagePath = null);
                                }
                              }
                            : null,
                        child: (_profileImagePath == null || _profileImagePath!.isEmpty)
                            ? Text(
                                _nameController.text.isNotEmpty
                                    ? _nameController.text.substring(0, 1).toUpperCase()
                                    : 'P',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                ),
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const Key('camera_badge_button'),
                          onTap: _showPhotoOptionsSheet,
                          customBorder: const CircleBorder(),
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: Brand.green,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? Brand.darkCard : Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Full Name / Goshala Name (Editable)
              _buildFieldLabel(
                _isGoshala
                    ? AppLanguage.tr(
                        en: 'Goshala Name *',
                        mr: 'गोशाळेचे नाव *',
                        hi: 'गौशाला का नाम *',
                      )
                    : AppLanguage.tr(en: 'Full Name *', mr: 'पूर्ण नाव *'),
                isDark: isDark,
              ),
              TextFormField(
                controller: _nameController,
                readOnly: _isVet,
                textCapitalization: TextCapitalization.words,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                decoration: _inputDecoration(
                  hintText: _isGoshala
                      ? 'e.g. Shree Ram Goshala'
                      : 'Your full name',
                  prefixIcon: _isGoshala
                      ? Icons.home_work_outlined
                      : Icons.person_outline_rounded,
                  isDark: isDark,
                ),
                validator: (val) {
                  if (_isVet) return null;
                  if (val == null || val.trim().isEmpty) {
                    return _isGoshala
                        ? 'Please enter Goshala name'
                        : 'Please enter your full name';
                  }
                  return null;
                },
              ),
              if (_isGoshala) ...[
                const SizedBox(height: 16),
                _buildFieldLabel(
                  AppLanguage.tr(
                    en: 'Owner / Trustee Name *',
                    mr: 'मालक / विश्वस्त नाव *',
                    hi: 'मालिक / ट्रस्टी का नाम *',
                  ),
                  isDark: isDark,
                ),
                TextFormField(
                  key: const Key('edit_profile_owner_name_field'),
                  controller: _ownerNameController,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => _ownerEditedByUser = true,
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _inputDecoration(
                    hintText: 'Registered owner / trustee full name',
                    prefixIcon: Icons.person_outline_rounded,
                    isDark: isDark,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter owner / trustee name';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),

              // Phone Number (Editable)
              _buildFieldLabel(AppLanguage.tr(en: 'Mobile Number *', mr: 'मोबाईल क्रमांक *'), isDark: isDark),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                readOnly: _isFarmer || _isVet,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                decoration: _inputDecoration(
                  hintText: 'Registered mobile number',
                  prefixIcon: Icons.phone_outlined,
                  isDark: isDark,
                ),
                validator: (val) {
                  if (_isGoshala && (val == null || val.trim().isEmpty)) {
                    return 'Please enter your mobile number';
                  }
                  return null;
                },
              ),
              if (_isFarmer || _isVet) ...[
                const SizedBox(height: 6),
                Text(
                  'Changing your sign-in phone requires verified phone authentication.',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              if (_isVet) ...[
                _buildFieldLabel('Qualification *', isDark: isDark),
                TextFormField(
                  controller: _qualificationController,
                  style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                  decoration: _inputDecoration(
                    hintText: 'e.g. B.V.Sc & A.H.',
                    prefixIcon: Icons.school_outlined,
                    isDark: isDark,
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Please enter qualification'
                      : null,
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Veterinary Council Registration No. *', isDark: isDark),
                TextFormField(
                  controller: _regNumberController,
                  style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                  decoration: _inputDecoration(
                    hintText: 'Registration number',
                    prefixIcon: Icons.badge_outlined,
                    isDark: isDark,
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Please enter registration number'
                      : null,
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Specialization', isDark: isDark),
                TextFormField(
                  controller: _specializationController,
                  style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                  decoration: _inputDecoration(
                    hintText: 'e.g. Bovine Medicine & Surgery',
                    prefixIcon: Icons.medical_services_outlined,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Experience (yrs)', isDark: isDark),
                          TextFormField(
                            controller: _experienceYearsController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                            decoration: _inputDecoration(
                              hintText: 'Years',
                              prefixIcon: Icons.work_outline_rounded,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Service Area', isDark: isDark),
                          TextFormField(
                            controller: _serviceAreaController,
                            style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                            decoration: _inputDecoration(
                              hintText: 'District / Taluka',
                              prefixIcon: Icons.map_outlined,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Consultation Mode', isDark: isDark),
                DropdownButtonFormField<String>(
                  initialValue: _consultationMode,
                  decoration: _inputDecoration(
                    hintText: 'Mode',
                    prefixIcon: Icons.support_agent_rounded,
                    isDark: isDark,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'BOTH', child: Text('Online & Clinic / Home Visit')),
                    DropdownMenuItem(value: 'ONLINE', child: Text('Online Only')),
                    DropdownMenuItem(value: 'CLINIC', child: Text('Clinic Only')),
                    DropdownMenuItem(value: 'HOME_VISIT', child: Text('Home Visit')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _consultationMode = v);
                  },
                ),
                const SizedBox(height: 16),
              ] else ...[
              // Village & District Row (Editable)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel(AppLanguage.tr(en: 'Village *', mr: 'गाव *'), isDark: isDark),
                        TextFormField(
                          controller: _villageController,
                          style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                          decoration: _inputDecoration(
                            hintText: 'e.g. Khed',
                            prefixIcon: Icons.location_on_outlined,
                            isDark: isDark,
                          ),
                          validator: (val) {
                            if (_isVet) return null;
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter village';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel(AppLanguage.tr(en: 'District *', mr: 'जिल्हा *'), isDark: isDark),
                        TextFormField(
                          controller: _districtController,
                          style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                          decoration: _inputDecoration(
                            hintText: 'e.g. Pune',
                            prefixIcon: Icons.map_outlined,
                            isDark: isDark,
                          ),
                          validator: (val) {
                            if (_isVet) return null;
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter district';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ],

              if (_isGoshala) ...[
                _buildFieldLabel(
                  AppLanguage.tr(
                    en: 'Shelter Capacity',
                    mr: 'निवारा क्षमता',
                    hi: 'आश्रय क्षमता',
                  ),
                  isDark: isDark,
                ),
                TextFormField(
                  controller: _farmCapacityController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _inputDecoration(
                    hintText: 'Shelter capacity',
                    prefixIcon: Icons.pets_outlined,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // Email Address (READ-ONLY / LOCKED)
              Row(
                children: [
                  _buildFieldLabel(AppLanguage.tr(en: 'Email Address', mr: 'ईमेल पत्ता'), isDark: isDark),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: isDark ? Brand.darkBorder : const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_rounded, size: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                        const SizedBox(width: 3),
                        Text(
                          'Non-editable',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _emailController,
                readOnly: true,
                enabled: false,
                style: TextStyle(
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
                decoration: _inputDecoration(
                  hintText: 'email@kisan.in',
                  prefixIcon: Icons.lock_outline_rounded,
                  fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Registered email address is permanently tied to your official PashuArogya health records for DPDP 2023 compliance and cannot be modified.',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 30),

              // Save Changes Button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Profile Changes',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, {bool isDark = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Color? fillColor,
    bool isDark = false,
  }) {
    final borderColor = isDark ? Brand.darkBorder : const Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: isDark ? const Color(0xFF64748B) : Brand.muted),
      prefixIcon: Icon(prefixIcon, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 20),
      filled: true,
      fillColor: fillColor ?? (isDark ? Brand.darkSurface : Colors.white),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Brand.green, width: 1.5),
      ),
    );
  }
}
