import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_media_repository.dart';
import '../../Services/firebase_auth_service.dart';
import '../../core/utils/validators.dart';
import '../legal/privacy_screen.dart';

class RegistrationPayload {
  final String name;
  final String email;
  final String phone;
  final String password;
  final String village;
  final String district;
  final String additionalDetails;
  final String? clerkSignUpId;
  final String? firebaseUid;

  const RegistrationPayload({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.village,
    required this.district,
    required this.additionalDetails,
    this.clerkSignUpId,
    this.firebaseUid,
  });
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    required this.state,
    required this.onNavigateToSignIn,
    required this.onOtpRequested,
    this.authService,
    this.initialCouncilCert,
    this.initialDegreeCert,
    this.initialIdProof,
    this.initialGoshalaTrustCert,
    this.initialGoshalaLandNoc,
    this.initialGoshalaTrusteeId,
    this.initialEmailVerified = false,
    super.key,
  });

  final AppState state;
  final VoidCallback onNavigateToSignIn;
  final void Function(RegistrationPayload payload, String signUpId)
  onOtpRequested;
  final FirebaseAuthService? authService;
  final XFile? initialCouncilCert;
  final XFile? initialDegreeCert;
  final XFile? initialIdProof;
  final XFile? initialGoshalaTrustCert;
  final XFile? initialGoshalaLandNoc;
  final XFile? initialGoshalaTrusteeId;
  final bool initialEmailVerified;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Stage 1: Personal Details
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _selectedVillage = 'Khed';
  String _selectedDistrict = 'Pune';
  String _selectedCouncil = 'Maharashtra State Veterinary Council (MSVC)';

  // Email OTP verification state for veterinarian
  bool _vetEmailVerified = false;
  String? _verifiedVetEmail;
  bool _isSendingOtp = false;

  // Stage 2: Council Registration & Documents
  final _vetRegNoController = TextEditingController();
  final _collegeController = TextEditingController();
  String _selectedDegree = 'B.V.Sc & A.H.';
  String _selectedYear = '2021';
  XFile? _councilCertFile;
  XFile? _degreeCertFile;
  XFile? _idProofFile;
  bool _triedNextStage2 = false;

  // Goshala 3-stage state, controllers & mandatory verification documents
  final _goshalaNameController = TextEditingController();
  final _goshalaRegNoController = TextEditingController();
  final _goshalaPanController = TextEditingController();
  final _goshalaCapacityController = TextEditingController();
  final _goshalaCurrentAnimalsController = TextEditingController();
  final _goshalaAddressController = TextEditingController();
  String _selectedGoshalaAuthority = 'Maharashtra Gau Seva Ayog (MGSA)';
  String _selectedGoshalaType = 'Registered Public Charitable Trust';
  String _selectedGoshalaEstYear = '2018';
  XFile? _goshalaTrustCertFile;
  XFile? _goshalaLandNocFile;
  XFile? _goshalaTrusteeIdFile;
  bool _triedNextGoshalaStage2 = false;
  bool _goshalaEmergencyRescue = true;
  bool _goshalaVetCareFacility = true;
  bool _goshalaAcceptsDonations = true;
  bool _goshalaDeclarationAccepted = true;
  int _goshalaStage = 1;
  bool _goshalaSubmitted = false;

  final List<String> _goshalaAuthorities = const [
    'Maharashtra Gau Seva Ayog (MGSA)',
    'Animal Welfare Board of India (AWBI)',
    'Charity Commissioner / Public Trust Registrar',
    'State Animal Husbandry Department (DAHD)',
    'Society Registration Act (1860) Authority',
    'Other State Gau Seva Ayog',
  ];

  final List<String> _goshalaTypes = const [
    'Registered Public Charitable Trust',
    'AWBI Recognized Goshala',
    'Section 8 / Non-Profit Society',
    'Community / Gram Panchayat Shelter',
    'Temple / Religious Trust Goshala',
  ];

  @override
  void initState() {
    super.initState();
    _councilCertFile = widget.initialCouncilCert;
    _degreeCertFile = widget.initialDegreeCert;
    _idProofFile = widget.initialIdProof;
    _goshalaTrustCertFile = widget.initialGoshalaTrustCert;
    _goshalaLandNocFile = widget.initialGoshalaLandNoc;
    _goshalaTrusteeIdFile = widget.initialGoshalaTrusteeId;
    _vetEmailVerified = widget.initialEmailVerified;
    if (_vetEmailVerified && _emailController.text.trim().isNotEmpty) {
      _verifiedVetEmail = _emailController.text.trim().toLowerCase();
    }
    _emailController.addListener(_onEmailChanged);
  }

  void _onEmailChanged() {
    final clean = _emailController.text.trim().toLowerCase();
    if (widget.initialEmailVerified &&
        _verifiedVetEmail == null &&
        clean.isNotEmpty) {
      _verifiedVetEmail = clean;
      return;
    }
    if (_vetEmailVerified &&
        _verifiedVetEmail != null &&
        clean != _verifiedVetEmail) {
      setState(() {
        _vetEmailVerified = false;
        _verifiedVetEmail = null;
      });
    }
  }

  // Stage 3: Clinical Practice & Verification
  String _practiceCategory = 'Govt. Livestock Development Officer';
  final _clinicNameController = TextEditingController();
  final _clinicAddressController = TextEditingController();
  bool _emergencyVisitsAvailable = true;
  bool _teleconsultationEnabled = true;
  String _experienceYears = '3-5 Years';
  bool _vciDeclarationAccepted = true;

  // Single-stage role fallback
  final _detailsController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // Veterinarian 3-stage stepper state
  int _vetStage = 1;
  bool _vetSubmitted = false;
  bool _vetVerified = false;
  String? _submittedRefNo;

  final List<String> _councils = const [
    'Maharashtra State Veterinary Council (MSVC)',
    'Veterinary Council of India (VCI)',
    'Karnataka Veterinary Council',
    'Gujarat Veterinary Council',
    'Madhya Pradesh State Veterinary Council',
    'Rajasthan State Veterinary Council',
    'Punjab State Veterinary Council',
    'Other State Veterinary Council',
  ];

  final List<String> _degrees = const [
    'B.V.Sc & A.H.',
    'M.V.Sc - Veterinary Surgery & Radiology',
    'M.V.Sc - Animal Reproduction & Gynaecology',
    'M.V.Sc - Veterinary Clinical Medicine',
    'M.V.Sc - Animal Nutrition',
    'Ph.D. Veterinary Science / Medicine',
  ];

  final List<String> _practiceCategories = const [
    'Govt. Livestock Development Officer',
    'Private Veterinary Clinic / Hospital',
    'Mobile Rural Veterinary Unit',
    'Livestock & Dairy Health Consultant',
  ];

  final List<String> _experienceList = const [
    '1-2 Years',
    '3-5 Years',
    '5-10 Years',
    '10+ Years',
  ];

  final List<String> _villages = const [
    'Khed',
    'Baramati',
    'Shirur',
    'Junnar',
    'Daund',
    'Haveli',
    'Indapur',
    'Ambegaon',
    'Maval',
    'Mulshi',
  ];

  final List<String> _districts = const [
    'Pune',
    'Satara',
    'Solapur',
    'Ahmednagar',
    'Kolhapur',
    'Nashik',
    'Sangli',
    'Aurangabad',
    'Nanded',
    'Amravati',
  ];

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _detailsController.dispose();
    _vetRegNoController.dispose();
    _collegeController.dispose();
    _clinicNameController.dispose();
    _clinicAddressController.dispose();
    _goshalaNameController.dispose();
    _goshalaRegNoController.dispose();
    _goshalaPanController.dispose();
    _goshalaCapacityController.dispose();
    _goshalaCurrentAnimalsController.dispose();
    _goshalaAddressController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _pickDocument(int docIndex) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Select Verification Document',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Brand.forest,
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Brand.green),
              title: const Text(
                'Take Photo with Camera',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Capture certificate directly',
                style: TextStyle(fontSize: 12),
              ),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: Brand.green,
              ),
              title: const Text(
                'Choose Document from Gallery',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Select a certificate image or scan',
                style: TextStyle(fontSize: 12),
              ),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final imgSource = source == 'camera'
          ? ImageSource.camera
          : ImageSource.gallery;
      final file = await picker.pickImage(source: imgSource, imageQuality: 85);
      if (file != null && mounted) {
        setState(() {
          if (docIndex == 1) _councilCertFile = file;
          if (docIndex == 2) _degreeCertFile = file;
          if (docIndex == 3) _idProofFile = file;
          if (docIndex == 4) _goshalaTrustCertFile = file;
          if (docIndex == 5) _goshalaLandNocFile = file;
          if (docIndex == 6) _goshalaTrusteeIdFile = file;
        });
      }
    } on Exception catch (error) {
      if (mounted) {
        final raw = error.toString().toLowerCase();
        final String friendly;
        if (raw.contains('camera_access_denied')) {
          friendly =
              'Camera access is turned off. Allow camera permission in phone Settings, or pick a file from Gallery.';
        } else if (raw.contains('photo_access_denied') ||
            raw.contains('permission_denied')) {
          friendly =
              'Gallery permission is turned off. Allow photo access in phone Settings to upload your document.';
        } else {
          friendly =
              'Could not open the selected file. Please try another photo or check app permissions.';
        }
        _showError(friendly);
      }
    }
  }

  Future<bool> _ensureEmailAvailableForRole(
    String email,
    UserRole targetRole,
  ) async {
    if (email.trim().isEmpty) {
      _showError('Enter your email address to continue.');
      return false;
    }
    return true;
  }

  UserRole? _roleFromBackend(Object? value) =>
      switch (value?.toString().toUpperCase()) {
        'FARMER' => UserRole.farmer,
        'VETERINARIAN' => UserRole.veterinarian,
        'GOSHALA' => UserRole.goshala,
        'PHARMACY' => UserRole.medicalStore,
        _ => null,
      };

  Future<void> _showRoleConflictDialog({
    required String email,
    required UserRole registeredRole,
    required UserRole attemptedRole,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Icon(
                Icons.shield_outlined,
                color: Colors.red.shade700,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Access Restricted',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Brand.cream,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Brand.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_circle_outlined,
                    size: 18,
                    color: Brand.forest,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      email,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Brand.forest,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: Brand.ink,
                ),
                children: [
                  const TextSpan(
                    text: 'This email is already registered as a ',
                  ),
                  TextSpan(
                    text: registeredRole.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                  const TextSpan(
                    text: '.\n\nYou cannot use the same email to register or sign in as a ',
                  ),
                  TextSpan(
                    text: attemptedRole.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const TextSpan(
                    text: '. Please use a different email address or switch to your registered portal.',
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _emailController.clear();
            },
            child: const Text(
              'Use Different Email',
              style: TextStyle(color: Brand.muted, fontWeight: FontWeight.w700),
            ),
          ),
          if (registeredRole != UserRole.medicalStore)
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                await widget.state.setRole(registeredRole);
                widget.onNavigateToSignIn();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(
                'Switch to ${registeredRole.label}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openEmailOtpDialog({bool autoAdvanceToStage2 = false}) async {
    final email = _emailController.text.trim();
    final err = Validators.email(email);
    if (err != null) {
      _showError(err);
      return;
    }

    final targetRole = widget.state.role ?? UserRole.veterinarian;
    if (!await _ensureEmailAvailableForRole(email, targetRole)) {
      return;
    }

    setState(() => _isSendingOtp = true);
    final auth = widget.authService ?? FirebaseAuthService();
    try {
      await auth.sendEmailOtp(email);
    } catch (e) {
      if (mounted) {
        setState(() => _isSendingOtp = false);
        _showError(
          'Could not send verification OTP: ${e.toString().replaceFirst('StateError: ', '').replaceFirst('Exception: ', '')}',
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _isSendingOtp = false);
    }

    if (!mounted) return;

    final verified = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _VetEmailOtpModal(email: email, authService: auth),
    );

    if (verified == true && mounted) {
      setState(() {
        _vetEmailVerified = true;
        _verifiedVetEmail = email.toLowerCase();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Email $email verified successfully!'),
          backgroundColor: Brand.forest,
          duration: const Duration(seconds: 3),
        ),
      );

      if (autoAdvanceToStage2 && mounted) {
        setState(() {
          if (widget.state.role == UserRole.goshala) {
            _goshalaStage = 2;
          } else {
            _vetStage = 2;
          }
        });
        _scrollToTop();
      }
    }
  }

  Future<void> _validateStage1AndNext() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (name.isEmpty) {
      _showError('Please enter your full name');
      return;
    }
    final emailErr = Validators.email(email);
    if (emailErr != null) {
      _showError(emailErr);
      return;
    }
    if (phone.length != 10 || !RegExp(r'^[6-9]').hasMatch(phone)) {
      _showError(
        'Please enter a valid 10-digit mobile number starting with 6-9',
      );
      return;
    }
    if (password.length < 8) {
      _showError('Password must be at least 8 characters long');
      return;
    }
    if (password != confirm) {
      _showError('Passwords do not match');
      return;
    }

    if (!await _ensureEmailAvailableForRole(email, UserRole.veterinarian)) {
      return;
    }
    if (!mounted) return;

    // Gate progression behind Email OTP Verification
    if (!_vetEmailVerified || email.toLowerCase() != _verifiedVetEmail) {
      _showError('Please verify your email address with OTP to continue');
      _openEmailOtpDialog(autoAdvanceToStage2: true);
      return;
    }

    setState(() => _vetStage = 2);
    _scrollToTop();
  }

  void _validateStage2AndNext() {
    setState(() => _triedNextStage2 = true);

    final email = _emailController.text.trim();
    if (!_vetEmailVerified || email.toLowerCase() != _verifiedVetEmail) {
      _showError('Please verify your email address with OTP to continue');
      setState(() => _vetStage = 1);
      _scrollToTop();
      _openEmailOtpDialog(autoAdvanceToStage2: true);
      return;
    }

    final regNo = _vetRegNoController.text.trim();
    if (regNo.isEmpty) {
      _showError('Please enter your Veterinary Council Registration Number');
      return;
    }
    if (_councilCertFile == null) {
      _showError('Please upload your Veterinary Council Certificate / License');
      return;
    }
    if (_degreeCertFile == null) {
      _showError(
        'Please upload your B.V.Sc & A.H. Degree Certificate / Transcript',
      );
      return;
    }
    if (_idProofFile == null) {
      _showError(
        'Please upload your Government Identity Proof (Aadhaar / PAN)',
      );
      return;
    }

    setState(() => _vetStage = 3);
    _scrollToTop();
  }

  Future<void> _validateGoshalaStage1AndNext() async {
    final goshalaName = _goshalaNameController.text.trim();
    final trusteeName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (goshalaName.isEmpty) {
      _showError('Please enter your Goshala / Shelter name');
      return;
    }
    if (trusteeName.isEmpty) {
      _showError('Please enter the authorized trustee or caretaker full name');
      return;
    }
    final emailErr = Validators.email(email);
    if (emailErr != null) {
      _showError(emailErr);
      return;
    }
    if (phone.length != 10 || !RegExp(r'^[6-9]').hasMatch(phone)) {
      _showError(
        'Please enter a valid 10-digit mobile number starting with 6-9',
      );
      return;
    }
    if (password.length < 8) {
      _showError('Password must be at least 8 characters long');
      return;
    }
    if (password != confirm) {
      _showError('Passwords do not match');
      return;
    }

    if (!await _ensureEmailAvailableForRole(email, UserRole.goshala)) {
      return;
    }
    if (!mounted) return;

    // Gate progression behind Email OTP Verification (same as Vet)
    if (!_vetEmailVerified || email.toLowerCase() != _verifiedVetEmail) {
      _showError('Please verify your email address with OTP to continue');
      _openEmailOtpDialog(autoAdvanceToStage2: true);
      return;
    }

    setState(() => _goshalaStage = 2);
    _scrollToTop();
  }

  void _validateGoshalaStage2AndNext() {
    setState(() => _triedNextGoshalaStage2 = true);

    final email = _emailController.text.trim();
    if (!_vetEmailVerified || email.toLowerCase() != _verifiedVetEmail) {
      _showError('Please verify your email address with OTP to continue');
      setState(() => _goshalaStage = 1);
      _scrollToTop();
      _openEmailOtpDialog(autoAdvanceToStage2: true);
      return;
    }

    final regNo = _goshalaRegNoController.text.trim();
    if (regNo.isEmpty) {
      _showError('Please enter your Goshala / Trust Registration Number');
      return;
    }
    if (_goshalaTrustCertFile == null) {
      _showError('Please upload your Goshala / Trust Registration Certificate');
      return;
    }
    if (_goshalaLandNocFile == null) {
      _showError('Please upload your AWBI / Municipal NOC & Land Proof');
      return;
    }
    if (_goshalaTrusteeIdFile == null) {
      _showError(
        'Please upload the Authorized Trustee Government ID Proof (Aadhaar / PAN)',
      );
      return;
    }

    setState(() => _goshalaStage = 3);
    _scrollToTop();
  }

  Future<void> _handleRegisterGoshala() async {
    final email = _emailController.text.trim();
    if (!await _ensureEmailAvailableForRole(email, UserRole.goshala)) {
      return;
    }
    if (!mounted) return;

    if (!_vetEmailVerified || email.toLowerCase() != _verifiedVetEmail) {
      _showError('Please verify your email address with OTP to submit');
      setState(() => _goshalaStage = 1);
      _openEmailOtpDialog(autoAdvanceToStage2: false);
      return;
    }

    if (_goshalaTrustCertFile == null ||
        _goshalaLandNocFile == null ||
        _goshalaTrusteeIdFile == null) {
      _showError('All 3 Goshala verification documents are mandatory');
      setState(() => _goshalaStage = 2);
      return;
    }

    final capacityText = _goshalaCapacityController.text.trim();
    final capacityNum = int.tryParse(capacityText);
    if (capacityNum == null || capacityNum <= 0) {
      _showError('Please enter a valid animal shelter capacity');
      return;
    }

    final address = _goshalaAddressController.text.trim();
    if (address.isEmpty) {
      _showError(
        'Please enter the complete physical Goshala address & pin code',
      );
      return;
    }

    if (!_goshalaDeclarationAccepted) {
      _showError(
        'Please accept the Goshala & Animal Welfare compliance declaration',
      );
      return;
    }

    final goshalaName = _goshalaNameController.text.trim();
    final trusteeName = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    setState(() => _isLoading = true);
    var profileSaved = false;
    var documentsUploaded = false;
    try {
      final auth = widget.authService ?? FirebaseAuthService();
      User? firebaseUser;
      try {
        firebaseUser = (await auth.register(
          email,
          password,
          displayName: trusteeName,
        )).user;
      } on FirebaseAuthException catch (error) {
        if (error.code != 'email-already-in-use') rethrow;
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser?.email?.toLowerCase() != email.toLowerCase()) {
          rethrow;
        }
        firebaseUser = currentUser;
      }
      if (firebaseUser == null) {
        throw const FormatException(
          'Firebase did not return an authenticated user.',
        );
      }

      final identity = BackendIdentityRepository();
      final backendUser = await identity.register(
        requestedRole: 'GOSHALA',
        fullName: trusteeName,
        language: widget.state.language,
        mobile: phone,
      );
      if (backendUser['role'] != 'GOSHALA') {
        await FirebaseAuth.instance.signOut();
        final existingRole = _roleFromBackend(backendUser['role']);
        if (existingRole == null) {
          _showError('This account is registered for a different role.');
        } else {
          await _showRoleConflictDialog(
            email: email,
            registeredRole: existingRole,
            attemptedRole: UserRole.goshala,
          );
        }
        return;
      }

      final profile = await identity.saveGoshalaProfile(
        name: goshalaName,
        contactPerson: trusteeName,
        phone: phone,
        village: _selectedVillage,
        district: _selectedDistrict,
        address: address,
        capacity: capacityNum,
      );
      profileSaved = true;
      final media = BackendMediaRepository();
      try {
        await media.uploadProfileDocument(
          documentType: 'GOSHALA_TRUST_CERTIFICATE',
          file: _goshalaTrustCertFile!,
        );
        await media.uploadProfileDocument(
          documentType: 'GOSHALA_LAND_NOC',
          file: _goshalaLandNocFile!,
        );
        await media.uploadProfileDocument(
          documentType: 'GOSHALA_TRUSTEE_ID',
          file: _goshalaTrusteeIdFile!,
        );
        documentsUploaded = true;
      } on BackendApiException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profile saved, but a verification document could not be uploaded: ${error.message}',
              ),
            ),
          );
        }
      }
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        setState(() {
          _goshalaSubmitted = true;
          _submittedRefNo = profile['id']?.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              documentsUploaded
                  ? 'Goshala profile and documents saved. Verification is pending.'
                  : 'Goshala profile saved. One or more documents remain pending upload.',
            ),
            backgroundColor: Brand.forest,
          ),
        );
        _scrollToTop();
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        _showError(
          error.code == 'email-already-in-use'
              ? 'An account already exists for this email. Please sign in.'
              : error.message ?? 'Firebase registration failed.',
        );
      }
    } on BackendApiException catch (error) {
      if (mounted) _showError('Backend registration failed: ${error.message}');
    } on Exception catch (error) {
      if (mounted) {
        _showError(
          profileSaved
              ? 'Profile saved, but the account could not be signed out: $error'
              : 'Goshala registration could not be completed: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _handleRegisterVet() async {
    final email = _emailController.text.trim();
    if (!await _ensureEmailAvailableForRole(email, UserRole.veterinarian)) {
      return;
    }
    if (!mounted) return;

    if (!_vetEmailVerified || email.toLowerCase() != _verifiedVetEmail) {
      _showError('Please verify your email address with OTP to submit');
      setState(() => _vetStage = 1);
      _openEmailOtpDialog(autoAdvanceToStage2: false);
      return;
    }

    if (!_vciDeclarationAccepted) {
      _showError('Please accept the VCI Statutory Code of Ethics declaration');
      return;
    }

    if (_councilCertFile == null ||
        _degreeCertFile == null ||
        _idProofFile == null) {
      _showError('All 3 veterinarian verification documents are mandatory');
      setState(() => _vetStage = 2);
      return;
    }

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final regNo = _vetRegNoController.text.trim();
    final degree = _selectedDegree;
    if (name.isEmpty || phone.isEmpty || password.isEmpty || regNo.isEmpty) {
      _showError(
        'Complete your name, phone, password and council registration number.',
      );
      setState(
        () => _vetStage = name.isEmpty || phone.isEmpty || password.isEmpty
            ? 1
            : 2,
      );
      return;
    }
    final serviceArea = _clinicAddressController.text.trim().isNotEmpty
        ? _clinicAddressController.text.trim()
        : '$_selectedVillage, $_selectedDistrict';
    final experienceYears = int.tryParse(
      RegExp(r'\d+').firstMatch(_experienceYears)?.group(0) ?? '',
    );

    setState(() => _isLoading = true);
    var profileSaved = false;
    var documentsUploaded = false;
    try {
      final auth = widget.authService ?? FirebaseAuthService();
      User? firebaseUser;
      try {
        firebaseUser = (await auth.register(
          email,
          password,
          displayName: RegExp(r'^dr\.?\s*', caseSensitive: false).hasMatch(name)
              ? name
              : 'Dr. $name',
        )).user;
      } on FirebaseAuthException catch (error) {
        if (error.code != 'email-already-in-use') rethrow;
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser?.email?.toLowerCase() != email.toLowerCase()) {
          rethrow;
        }
        firebaseUser = currentUser;
      }
      if (firebaseUser == null) {
        throw const FormatException(
          'Firebase did not return an authenticated user.',
        );
      }

      final identity = BackendIdentityRepository();
      final backendUser = await identity.register(
        requestedRole: 'VETERINARIAN',
        fullName: name.startsWith('Dr.') ? name : 'Dr. $name',
        language: widget.state.language,
        mobile: phone,
      );
      if (backendUser['role'] != 'VETERINARIAN') {
        await FirebaseAuth.instance.signOut();
        final existingRole = _roleFromBackend(backendUser['role']);
        if (existingRole == null) {
          _showError('This account is registered for a different role.');
        } else {
          await _showRoleConflictDialog(
            email: email,
            registeredRole: existingRole,
            attemptedRole: UserRole.veterinarian,
          );
        }
        return;
      }

      final profile = await identity.saveVeterinarianProfile(
        qualification: degree,
        registrationNumber: regNo,
        specialization: _practiceCategory,
        experienceYears: experienceYears,
        serviceArea: serviceArea,
        consultationMode: _teleconsultationEnabled ? 'REMOTE' : 'IN_PERSON',
      );
      profileSaved = true;
      final media = BackendMediaRepository();
      try {
        await media.uploadProfileDocument(
          documentType: 'VETERINARIAN_COUNCIL_CERTIFICATE',
          file: _councilCertFile!,
        );
        await media.uploadProfileDocument(
          documentType: 'VETERINARIAN_DEGREE_CERTIFICATE',
          file: _degreeCertFile!,
        );
        await media.uploadProfileDocument(
          documentType: 'VETERINARIAN_ID_PROOF',
          file: _idProofFile!,
        );
        documentsUploaded = true;
      } on BackendApiException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profile saved, but a verification document could not be uploaded: ${error.message}',
              ),
            ),
          );
        }
      }
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        setState(() {
          _vetSubmitted = true;
          _vetVerified = false;
          _submittedRefNo = profile['id']?.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              documentsUploaded
                  ? 'Veterinarian profile and documents saved. Verification is pending.'
                  : 'Veterinarian profile saved. One or more documents remain pending upload.',
            ),
            backgroundColor: Brand.forest,
          ),
        );
        _scrollToTop();
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        _showError(
          error.code == 'email-already-in-use'
              ? 'An account already exists for this email. Please sign in.'
              : error.message ?? 'Firebase registration failed.',
        );
      }
    } on BackendApiException catch (error) {
      if (mounted) _showError('Backend registration failed: ${error.message}');
    } on Exception catch (error) {
      if (mounted) {
        _showError(
          profileSaved
              ? 'Profile saved, but the account could not be signed out: $error'
              : 'Veterinarian registration could not be completed: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRegisterStandard() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final details = _detailsController.text.trim();
    final selectedRole = widget.state.role ?? UserRole.farmer;

    if (selectedRole != UserRole.farmer) {
      _showError(
        'This registration form only supports farmer accounts. Use the role-specific onboarding form.',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final auth = widget.authService ?? FirebaseAuthService();

      final cred = await auth.register(email, password, displayName: name);
      final uid = cred.user?.uid;
      if (uid == null) {
        throw StateError('Firebase did not return a registered user.');
      }

      try {
        await cred.user?.sendEmailVerification();
      } catch (e) {
        debugPrint('Firebase email verification trigger note: $e');
      }

      final identity = BackendIdentityRepository();
      final backendUser = await identity.register(
        requestedRole: 'FARMER',
        fullName: name,
        language: widget.state.language,
        mobile: phone,
      );
      if (backendUser['role'] != 'FARMER') {
        await auth.signOut();
        throw StateError(
          'This Firebase account is already registered for another PashuArogya role.',
        );
      }
      await identity.saveFarmerProfile(
        village: _selectedVillage,
        district: _selectedDistrict,
      );

      await auth.sendEmailOtp(email);

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'A 6-digit verification code has been dispatched to $email. Please check your Inbox and Spam folder.',
            ),
            backgroundColor: Brand.forest,
            duration: const Duration(seconds: 4),
          ),
        );
        widget.onOtpRequested(
          RegistrationPayload(
            name: name,
            email: email,
            phone: phone,
            password: password,
            village: _selectedVillage,
            district: _selectedDistrict,
            additionalDetails: details,
            firebaseUid: uid,
          ),
          uid,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final err = switch (e.code) {
          'email-already-in-use' =>
            'An account already exists for this email. Please sign in.',
          'weak-password' =>
            'Password is too weak. Please choose at least 6 characters.',
          'invalid-email' => 'Please enter a valid email address.',
          'network-request-failed' =>
            'Network unavailable. Check your internet connection.',
          _ => e.message ?? 'Registration failed. Please try again.',
        };

        if (e.code == 'email-already-in-use') {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Account Already Exists',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              content: Text(
                'An account for $email already exists in Firebase. Would you like to sign in instead?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    widget.onNavigateToSignIn();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Brand.green),
                  child: const Text(
                    'Go to Sign In',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          _showError(err);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.state.role ?? UserRole.farmer;
    final isVet = role == UserRole.veterinarian;
    final isGoshala = role == UserRole.goshala;

    return Scaffold(
      backgroundColor: Brand.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Brand.forest),
          tooltip: 'Back',
          onPressed: () {
            if (isVet && _vetStage > 1 && !_vetSubmitted) {
              setState(() => _vetStage--);
              _scrollToTop();
            } else if (isGoshala && _goshalaStage > 1 && !_goshalaSubmitted) {
              setState(() => _goshalaStage--);
              _scrollToTop();
            } else {
              widget.state.clearRole();
            }
          },
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 16,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Prominent Brand Logo
                        Center(
                          child: Hero(
                            tag: 'app_brand_logo',
                            child: Container(
                              width: 96,
                              height: 96,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Brand.pale,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Brand.green.withValues(alpha: 0.2),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Brand.forest.withValues(alpha: 0.08),
                                    blurRadius: 16,
                                    offset: const Offset(0, 5),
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
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Title
                        Text(
                          'Register as ${role.label}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Brand.forest,
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Render Veterinarian or Goshala 3-stage document-verified flow vs standard form
                        if (isVet) ...[
                          if (_vetSubmitted)
                            _buildVetSubmittedScreen()
                          else ...[
                            _buildVetStepperHeader(),
                            if (_vetStage == 1) _buildVetStage1(),
                            if (_vetStage == 2) _buildVetStage2(),
                            if (_vetStage == 3) _buildVetStage3(),
                          ],
                        ] else if (isGoshala) ...[
                          if (_goshalaSubmitted)
                            _buildGoshalaSubmittedScreen()
                          else ...[
                            _buildGoshalaStepperHeader(),
                            if (_goshalaStage == 1) _buildGoshalaStage1(),
                            if (_goshalaStage == 2) _buildGoshalaStage2(),
                            if (_goshalaStage == 3) _buildGoshalaStage3(),
                          ],
                        ] else ...[
                          _buildStandardForm(role),
                        ],

                        const SizedBox(height: 18),

                        // Back to Sign In Link
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already registered? ',
                              style: TextStyle(
                                color: Brand.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            GestureDetector(
                              onTap: widget.onNavigateToSignIn,
                              child: const Text(
                                'Sign In Here',
                                style: TextStyle(
                                  color: Brand.green,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Legal DPDP Notice
                        Center(
                          child: GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PrivacyScreen(),
                              ),
                            ),
                            child: Text(
                              'Compliant with India DPDP Act 2023 • VCI Ethics Regulations',
                              style: TextStyle(
                                fontSize: 11,
                                color: Brand.muted.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // Veterinarian Stage Stepper Header
  // -------------------------------------------------------------
  Widget _buildVetStepperHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.border),
      ),
      child: Row(
        children: [
          _buildStepItem(
            stepNum: 1,
            label: '1. Personal',
            isActive: _vetStage == 1,
            isDone: _vetStage > 1,
          ),
          _buildStepDivider(isDone: _vetStage > 1),
          _buildStepItem(
            stepNum: 2,
            label: '2. Council & Docs',
            isActive: _vetStage == 2,
            isDone: _vetStage > 2,
          ),
          _buildStepDivider(isDone: _vetStage > 2),
          _buildStepItem(
            stepNum: 3,
            label: '3. Practice & Audit',
            isActive: _vetStage == 3,
            isDone: _vetSubmitted,
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required int stepNum,
    required String label,
    required bool isActive,
    required bool isDone,
  }) {
    final bgColor = isDone
        ? Brand.forest
        : (isActive ? Brand.green : Colors.grey.shade200);
    final fgColor = (isActive || isDone) ? Colors.white : Brand.muted;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Center(
              child: isDone
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    )
                  : Text(
                      '$stepNum',
                      style: TextStyle(
                        color: fgColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: isActive ? Brand.forest : Brand.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepDivider({required bool isDone}) {
    return Container(
      width: 20,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16),
      color: isDone ? Brand.green : Colors.grey.shade300,
    );
  }

  // -------------------------------------------------------------
  // Stage 1: Personal Details & Council Selection
  // -------------------------------------------------------------
  Widget _buildVetStage1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Full Name
        _buildFieldLabel('Full Name (with Dr. prefix) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'e.g. Dr. Anil Kulkarni',
            prefixIcon: Icon(Icons.badge_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Email Address
        _buildFieldLabel('Email Address (official council communication) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'e.g. dr.anil@vetcare.in',
            prefixIcon: const Icon(Icons.email_outlined, color: Brand.green),
            suffixIcon: _isSendingOtp
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Brand.green,
                      ),
                    ),
                  )
                : (_vetEmailVerified &&
                          _emailController.text.trim().toLowerCase() ==
                              _verifiedVetEmail
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          margin: const EdgeInsets.only(right: 8),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                color: Brand.green,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: TextStyle(
                                  color: Brand.green,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      : TextButton.icon(
                          onPressed: () =>
                              _openEmailOtpDialog(autoAdvanceToStage2: false),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            foregroundColor: Brand.green,
                          ),
                          icon: const Icon(Icons.shield_outlined, size: 15),
                          label: const Text(
                            'Verify Email',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        )),
          ),
        ),
        const SizedBox(height: 14),

        // Mobile Phone
        _buildFieldLabel('Mobile Phone (+91) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: const InputDecoration(
            counterText: '',
            hintText: '9876543210',
            prefixIcon: Icon(Icons.phone_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Password
        _buildFieldLabel('Password (minimum 8 characters) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: 'Enter secure password',
            prefixIcon: const Icon(Icons.lock_outline, color: Brand.green),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: Brand.muted,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Confirm Password
        _buildFieldLabel('Confirm Password *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          decoration: InputDecoration(
            hintText: 'Re-enter your password',
            prefixIcon: const Icon(
              Icons.lock_reset_outlined,
              color: Brand.green,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                color: Brand.muted,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // State Veterinary Council
        _buildFieldLabel('State Veterinary Council *'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedCouncil,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: Icon(Icons.account_balance_rounded, color: Brand.green),
          ),
          items: _councils.map((c) {
            return DropdownMenuItem(
              value: c,
              child: Text(
                c,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedCouncil = v);
          },
        ),
        const SizedBox(height: 14),

        // District & Village / Tehsil
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('District *'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedDistrict,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: _districts.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text(
                          d,
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedDistrict = v);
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
                  _buildFieldLabel('Village / Tehsil *'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedVillage,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: _villages.map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(
                          v,
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVillage = v);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Next Button for Stage 1
        ElevatedButton(
          onPressed: _validateStage1AndNext,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Next: Council Reg & Documents',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // Stage 2: Council Registration & Required Documents
  // -------------------------------------------------------------
  Widget _buildVetStage2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Council Registration Number
        _buildFieldLabel('Veterinary Council Registration No. *'),
        const SizedBox(height: 4),
        const Text(
          'Official registration number issued by MSVC / VCI under Indian Veterinary Council Act',
          style: TextStyle(fontSize: 11, color: Brand.muted),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _vetRegNoController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'e.g. MSVC-2019-0842 / VCI-012948',
            prefixIcon: Icon(Icons.assignment_ind_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Primary Qualification Degree
        _buildFieldLabel('Primary Veterinary Qualification *'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedDegree,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: Icon(Icons.school_outlined, color: Brand.green),
          ),
          items: _degrees.map((deg) {
            return DropdownMenuItem(
              value: deg,
              child: Text(
                deg,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedDegree = v);
          },
        ),
        const SizedBox(height: 14),

        // Passing / Registration Year & College
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Reg. Year *'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedYear,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: List.generate(15, (i) => (2025 - i).toString()).map((
                      yr,
                    ) {
                      return DropdownMenuItem(
                        value: yr,
                        child: Text(yr, style: const TextStyle(fontSize: 13)),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedYear = v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('College / University'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _collegeController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. MAFSU / IVRI',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Required Documents Section Header
        const Row(
          children: [
            Icon(Icons.description_rounded, color: Brand.green, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Required Veterinary Verification Documents *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Brand.forest,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Upload official certificates for administrative council verification (All 3 documents are mandatory)',
          style: TextStyle(fontSize: 11, color: Brand.muted),
        ),
        const SizedBox(height: 12),

        // Doc 1: Council Registration Certificate
        _buildDocumentUploadCard(
          docIndex: 1,
          title: 'Veterinary Council Certificate / License',
          subtitle: 'State Council or VCI official registration document',
          file: _councilCertFile,
          isMissing: _triedNextStage2 && _councilCertFile == null,
        ),
        const SizedBox(height: 10),

        // Doc 2: Degree Certificate
        _buildDocumentUploadCard(
          docIndex: 2,
          title: 'B.V.Sc & A.H. Degree Certificate / Transcript',
          subtitle: 'Recognized veterinary degree certificate',
          file: _degreeCertFile,
          isMissing: _triedNextStage2 && _degreeCertFile == null,
        ),
        const SizedBox(height: 10),

        // Doc 3: Government ID Proof
        _buildDocumentUploadCard(
          docIndex: 3,
          title: 'Government Identity Proof (Aadhaar / PAN)',
          subtitle: 'Official photo ID for DPDP 2023 identity audit',
          file: _idProofFile,
          isMissing: _triedNextStage2 && _idProofFile == null,
        ),

        const SizedBox(height: 24),

        // Navigation Buttons
        Row(
          children: [
            Expanded(
              flex: 4,
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _vetStage = 1);
                  _scrollToTop();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: Brand.forest,
                  side: const BorderSide(color: Brand.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: ElevatedButton(
                onPressed: _validateStage2AndNext,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Next: Practice & Audit',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Alternate submit action; the handler enforces all submission checks.
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _handleRegisterVet,
          icon: const Icon(Icons.send_rounded, color: Brand.green, size: 18),
          label: const Text(
            'Save profile (documents not uploaded)',
            style: TextStyle(
              color: Brand.forest,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: BorderSide(color: Brand.green.withValues(alpha: 0.5)),
            backgroundColor: Brand.pale.withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // Stage 3: Clinical Practice, Emergency Verification & Admin Submission
  // -------------------------------------------------------------
  Widget _buildVetStage3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Practice Category
        _buildFieldLabel('Practice Category / Appointment *'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _practiceCategory,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: Icon(Icons.work_outline_rounded, color: Brand.green),
          ),
          items: _practiceCategories.map((cat) {
            return DropdownMenuItem(
              value: cat,
              child: Text(
                cat,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _practiceCategory = v);
          },
        ),
        const SizedBox(height: 14),

        // Clinic / Hospital Name
        _buildFieldLabel('Clinic / Hospital / Dispensary Name *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _clinicNameController,
          decoration: const InputDecoration(
            hintText: 'e.g. Pashu Seva Clinic',
            prefixIcon: Icon(Icons.local_hospital_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Clinic Physical Address & Pincode
        _buildFieldLabel('Complete Physical Practice Address & Pin Code *'),
        const SizedBox(height: 4),
        const Text(
          'Geographical location used to direct emergency animal cases and farmers',
          style: TextStyle(fontSize: 11, color: Brand.muted),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _clinicAddressController,
          decoration: const InputDecoration(
            hintText: 'e.g. Khed, Pune - 410501',
            prefixIcon: Icon(Icons.location_on_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Experience in Practice
        _buildFieldLabel('Clinical Practice Experience *'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _experienceYears,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: Icon(Icons.timelapse_rounded, color: Brand.green),
          ),
          items: _experienceList.map((exp) {
            return DropdownMenuItem(
              value: exp,
              child: Text(exp, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _experienceYears = v);
          },
        ),
        const SizedBox(height: 16),

        // Emergency Availability Toggles
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.border),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                _buildFacilityToggleRow(
                  title: '24x7 Livestock Emergency Farm Visits',
                  subtitle: 'Notify farmers you accept critical on-farm dystocia & trauma emergencies',
                  value: _emergencyVisitsAvailable,
                  onChanged: (v) =>
                      setState(() => _emergencyVisitsAvailable = v),
                ),
                const Divider(height: 18),
                _buildFacilityToggleRow(
                  title: 'Teleconsultation & Video Prescriptions',
                  subtitle: 'Authorized under Telemedicine Guidelines to prescribe via chat/video',
                  value: _teleconsultationEnabled,
                  onChanged: (v) =>
                      setState(() => _teleconsultationEnabled = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Statutory VCI Undertaking Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Brand.pale,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.green.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.gavel_rounded, color: Brand.green, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Statutory VCI & Council Declaration',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'I hereby affirm that all qualifications, state veterinary council registration numbers, and practice credentials provided are accurate and legally compliant with the Indian Veterinary Council Act, 1984. I acknowledge that account approval is contingent upon verification by the PashuArogya Medical Administration Board.',
                style: TextStyle(fontSize: 11.5, height: 1.4, color: Brand.ink),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(
                  () => _vciDeclarationAccepted = !_vciDeclarationAccepted,
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _vciDeclarationAccepted,
                      activeColor: Brand.green,
                      onChanged: (v) =>
                          setState(() => _vciDeclarationAccepted = v ?? true),
                    ),
                    const Expanded(
                      child: Text(
                        'I accept the declaration & VCI code of conduct',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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

        const SizedBox(height: 24),

        // Navigation & Submit
        Row(
          children: [
            Expanded(
              flex: 4,
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _vetStage = 2);
                  _scrollToTop();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: Brand.forest,
                  side: const BorderSide(color: Brand.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRegisterVet,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Uploading Documents',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.verified_user_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Submit Application',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Alternate submit action; the handler enforces all submission checks.
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _handleRegisterVet,
          icon: const Icon(Icons.send_rounded, color: Brand.green, size: 18),
          label: const Text(
            'Save profile (documents not uploaded)',
            style: TextStyle(
              color: Brand.forest,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: BorderSide(color: Brand.green.withValues(alpha: 0.5)),
            backgroundColor: Brand.pale.withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // Dedicated Application Submitted / Verification View
  // -------------------------------------------------------------
  Widget _buildVetSubmittedScreen() {
    return _vetVerified
        ? _buildDoctorVerifiedScreen()
        : _buildVerificationUnderReviewScreen();
  }

  /// Screen matching Stage 3 Post-Submission (Image 3)
  Widget _buildVerificationUnderReviewScreen() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Brand.border),
        boxShadow: [
          BoxShadow(
            color: Brand.forest.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mint outer circle + inner emerald checkmark (Image 3)
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: Color(0xFFD5F3DF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F8244),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          const Text(
            'Profile saved — verification pending',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),

          const Text(
            'Your profile was saved to the server.\nDocuments remain on this device and were not uploaded.\nYou cannot sign in until secure upload and review are available.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),

          OutlinedButton(
            onPressed: _showSubmittedDocumentsModal,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'View Selected Documents',
              style: TextStyle(
                color: Color(0xFF0F8244),
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Your account remains unverified.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),

          // Return to Sign In
          ElevatedButton(
            onPressed: widget.onNavigateToSignIn,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: const Color(0xFF0F8244),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Return to Sign In',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  /// Screen after Verification (Image 4 with "Continue to Sign In")
  Widget _buildDoctorVerifiedScreen() {
    final rawName = _nameController.text.trim();
    final displayName = rawName.isNotEmpty
        ? (rawName.startsWith('Dr.') ? rawName : 'Dr. $rawName')
        : 'Dr. Priya Sharma';
    final regNo = _vetRegNoController.text.trim().isNotEmpty
        ? _vetRegNoController.text.trim()
        : 'MVC-12876';
    final council = _selectedCouncil.split('(').first.trim().isNotEmpty
        ? _selectedCouncil.split('(').first.trim()
        : 'Maharashtra Veterinary Council';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Brand.border),
        boxShadow: [
          BoxShadow(
            color: Brand.forest.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Doctor Avatar with Verified Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEFF6FF),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Brand.forest.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Container(
                    color: const Color(0xFFE2E8F0),
                    child: Center(
                      child: Icon(
                        Icons.person_rounded,
                        size: 72,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 4,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Green "✔ Verified" pill badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
                SizedBox(width: 6),
                Text(
                  'Verified',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Doctor Name (e.g. Dr. Priya Sharma)
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),

          // Star Rating Row: ★★★★★ (120 reviews)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ...List.generate(
                5,
                (_) => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 1),
                  child: Icon(
                    Icons.star_rounded,
                    color: Color(0xFFF59E0B),
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '(120 reviews)',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Qualifications block
          Text(
            _selectedDegree,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            council,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Reg. No. $regNo',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 32),

          // Requested Button: "Continue to Sign In"
          ElevatedButton(
            onPressed: widget.onNavigateToSignIn,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: const Color(0xFF0F8244),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Continue to Sign In',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Sheet displaying all submitted documents & clinic information
  void _showSubmittedDocumentsModal() {
    final rawName = _nameController.text.trim();
    final displayName = rawName.isNotEmpty
        ? (rawName.startsWith('Dr.') ? rawName : 'Dr. $rawName')
        : 'Name unavailable';
    final regNo = _vetRegNoController.text.trim();
    final college = _collegeController.text.trim().isNotEmpty
        ? _collegeController.text.trim()
        : 'Not provided';
    final clinic = _clinicNameController.text.trim().isNotEmpty
        ? _clinicNameController.text.trim()
        : 'Not provided';
    final address = _clinicAddressController.text.trim().isNotEmpty
        ? _clinicAddressController.text.trim()
        : '$_selectedVillage, $_selectedDistrict';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Brand.pale,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.folder_shared_rounded,
                          color: Brand.forest,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Selected documents (not uploaded)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Brand.forest,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Brand.pale.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Brand.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ref: ${_submittedRefNo ?? "Reference unavailable"} • $_selectedDegree • $college',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.ink,
                          ),
                        ),
                        Text(
                          '$_selectedCouncil • Reg: $regNo',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Clinic: $clinic, $address',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Selected documents (not uploaded)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDocItemTile(
                    title: 'Veterinary Council Certificate / License',
                    fileName: _councilCertFile?.name ?? 'Not selected',
                  ),
                  const SizedBox(height: 8),
                  _buildDocItemTile(
                    title: 'B.V.Sc & A.H. Degree Certificate / Transcript',
                    fileName: _degreeCertFile?.name ?? 'Not selected',
                  ),
                  const SizedBox(height: 8),
                  _buildDocItemTile(
                    title: 'Government Identity Proof (Aadhaar / PAN)',
                    fileName: _idProofFile?.name ?? 'Not selected',
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: Brand.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------
  // Goshala 3-Stage Document-Verified Registration UI
  // -------------------------------------------------------------
  Widget _buildGoshalaStepperHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.border),
      ),
      child: Row(
        children: [
          _buildStepItem(
            stepNum: 1,
            label: '1. Goshala Info',
            isActive: _goshalaStage == 1,
            isDone: _goshalaStage > 1,
          ),
          _buildStepDivider(isDone: _goshalaStage > 1),
          _buildStepItem(
            stepNum: 2,
            label: '2. Trust & Docs',
            isActive: _goshalaStage == 2,
            isDone: _goshalaStage > 2,
          ),
          _buildStepDivider(isDone: _goshalaStage > 2),
          _buildStepItem(
            stepNum: 3,
            label: '3. Shelter & Audit',
            isActive: _goshalaStage == 3,
            isDone: _goshalaSubmitted,
          ),
        ],
      ),
    );
  }

  Widget _buildGoshalaStage1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Goshala / Shelter Name
        _buildFieldLabel('Goshala / Shelter Name *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _goshalaNameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'e.g. Shree Kamdhenu Goshala Trust',
            prefixIcon: Icon(Icons.home_work_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Authorized Trustee / Caretaker Full Name
        _buildFieldLabel('Authorized Trustee / Caretaker Full Name *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'e.g. Rajeshwar Deshmukh',
            prefixIcon: Icon(Icons.badge_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Official Email Address with Mandatory OTP Verification
        _buildFieldLabel('Official Email Address (trust communication) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'e.g. contact@kamdhenugoshala.org',
            prefixIcon: const Icon(Icons.email_outlined, color: Brand.green),
            suffixIcon: _isSendingOtp
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Brand.green,
                      ),
                    ),
                  )
                : (_vetEmailVerified &&
                          _emailController.text.trim().toLowerCase() ==
                              _verifiedVetEmail
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          margin: const EdgeInsets.only(right: 8),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                color: Brand.green,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: TextStyle(
                                  color: Brand.green,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      : TextButton.icon(
                          onPressed: () =>
                              _openEmailOtpDialog(autoAdvanceToStage2: false),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            foregroundColor: Brand.green,
                          ),
                          icon: const Icon(Icons.shield_outlined, size: 15),
                          label: const Text(
                            'Verify Email',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        )),
          ),
        ),
        const SizedBox(height: 14),

        // Mobile Phone
        _buildFieldLabel('Mobile Phone (+91) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: const InputDecoration(
            counterText: '',
            hintText: '9876543210',
            prefixIcon: Icon(Icons.phone_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Password
        _buildFieldLabel('Password (minimum 8 characters) *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: 'Enter secure password',
            prefixIcon: const Icon(Icons.lock_outline, color: Brand.green),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Brand.muted,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Confirm Password
        _buildFieldLabel('Confirm Password *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          decoration: InputDecoration(
            hintText: 'Re-enter your password',
            prefixIcon: const Icon(
              Icons.lock_reset_outlined,
              color: Brand.green,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Brand.muted,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Registration Authority / Gau Seva Board
        _buildFieldLabel('Goshala Registration Authority / Board *'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedGoshalaAuthority,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: Icon(
              Icons.account_balance_outlined,
              color: Brand.green,
            ),
          ),
          items: _goshalaAuthorities.map((authority) {
            return DropdownMenuItem(
              value: authority,
              child: Text(
                authority,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedGoshalaAuthority = v);
          },
        ),
        const SizedBox(height: 22),

        ElevatedButton(
          onPressed: _validateGoshalaStage1AndNext,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Next: Trust Reg & Documents',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoshalaStage2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Goshala / Trust Registration Number
        _buildFieldLabel('Goshala / Trust Registration No. *'),
        const SizedBox(height: 4),
        const Text(
          'Official registration number issued by Charity Commissioner, Gau Seva Ayog, or AWBI',
          style: TextStyle(fontSize: 11, color: Brand.muted),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _goshalaRegNoController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'e.g. MGSA-2021-0482',
            prefixIcon: Icon(Icons.assignment_ind_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Organization / Trust Type
        _buildFieldLabel('Organization / Trust Category *'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedGoshalaType,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: Icon(Icons.corporate_fare_outlined, color: Brand.green),
          ),
          items: _goshalaTypes.map((t) {
            return DropdownMenuItem(
              value: t,
              child: Text(
                t,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedGoshalaType = v);
          },
        ),
        const SizedBox(height: 14),

        // Established Year & PAN / 80G Reg
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Est. Year *'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedGoshalaEstYear,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: List.generate(35, (i) => (2026 - i).toString()).map((
                      yr,
                    ) {
                      return DropdownMenuItem(
                        value: yr,
                        child: Text(yr, style: const TextStyle(fontSize: 13)),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _selectedGoshalaEstYear = v);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Trust PAN / 80G No.'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _goshalaPanController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'e.g. AAATK1234F',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Mandatory Documents Section Header
        const Row(
          children: [
            Icon(Icons.description_rounded, color: Brand.green, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Required Goshala Verification Documents *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Brand.forest,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Upload official Goshala documents for mandatory admin verification before login access (All 3 documents are required)',
          style: TextStyle(fontSize: 11, color: Brand.muted),
        ),
        const SizedBox(height: 12),

        // Doc 1: Goshala / Trust Registration Certificate
        _buildDocumentUploadCard(
          docIndex: 4,
          title: 'Goshala / Trust Registration Certificate',
          subtitle: 'Charity Commissioner, Public Trust, or Gau Seva Ayog certificate',
          file: _goshalaTrustCertFile,
          isMissing: _triedNextGoshalaStage2 && _goshalaTrustCertFile == null,
        ),
        const SizedBox(height: 10),

        // Doc 2: AWBI / Municipal NOC & Land Proof
        _buildDocumentUploadCard(
          docIndex: 5,
          title: 'AWBI / Municipal NOC & Land Proof',
          subtitle: 'Shelter land ownership / lease proof or AWBI recognition certificate',
          file: _goshalaLandNocFile,
          isMissing: _triedNextGoshalaStage2 && _goshalaLandNocFile == null,
        ),
        const SizedBox(height: 10),

        // Doc 3: Authorized Trustee Government ID Proof
        _buildDocumentUploadCard(
          docIndex: 6,
          title: 'Authorized Trustee Government ID Proof (Aadhaar / PAN)',
          subtitle: 'Official photo ID of managing trustee for DPDP 2023 audit',
          file: _goshalaTrusteeIdFile,
          isMissing: _triedNextGoshalaStage2 && _goshalaTrusteeIdFile == null,
        ),

        const SizedBox(height: 24),

        // Navigation Buttons (No Skip bypass — documents are strictly required)
        Row(
          children: [
            Expanded(
              flex: 4,
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _goshalaStage = 1);
                  _scrollToTop();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: Brand.forest,
                  side: const BorderSide(color: Brand.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: ElevatedButton(
                onPressed: _validateGoshalaStage2AndNext,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Next: Shelter & Audit',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoshalaStage3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Shelter Capacity & Current Animals
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Total Shelter Capacity *'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _goshalaCapacityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      hintText: 'e.g. 150',
                      prefixIcon: Icon(
                        Icons.warehouse_outlined,
                        color: Brand.green,
                      ),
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
                  _buildFieldLabel('Current Animals'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _goshalaCurrentAnimalsController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      hintText: 'e.g. 92',
                      prefixIcon: Icon(Icons.pets_outlined, color: Brand.green),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // District & Village / Tehsil
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('District *'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDistrict,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: _districts.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text(d, style: const TextStyle(fontSize: 13)),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedDistrict = v);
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
                  _buildFieldLabel('Village / Tehsil *'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedVillage,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: _villages.map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(v, style: const TextStyle(fontSize: 13)),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVillage = v);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Complete Physical Goshala Address
        _buildFieldLabel('Complete Physical Goshala Address & Pin Code *'),
        const SizedBox(height: 4),
        const Text(
          'Used for physical verification by the Admin Board and directing rescue cases',
          style: TextStyle(fontSize: 11, color: Brand.muted),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _goshalaAddressController,
          decoration: const InputDecoration(
            hintText: 'e.g. Survey No. 42, Alandi Road, Khed, Pune - 410501',
            prefixIcon: Icon(Icons.location_on_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 16),

        // Shelter Care & Rescue Facilities Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.border),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                _buildFacilityToggleRow(
                  title: '24x7 Injured & Stray Cattle Rescue Intake',
                  subtitle: 'Allow farmers and local volunteers to request shelter intake',
                  value: _goshalaEmergencyRescue,
                  onChanged: (v) => setState(() => _goshalaEmergencyRescue = v),
                ),
                const Divider(height: 18),
                _buildFacilityToggleRow(
                  title: 'Veterinary Care & Quarantine Shed Available',
                  subtitle: 'Dedicated isolation ward, clean fodder stock, and routine vaccination',
                  value: _goshalaVetCareFacility,
                  onChanged: (v) => setState(() => _goshalaVetCareFacility = v),
                ),
                const Divider(height: 18),
                _buildFacilityToggleRow(
                  title: 'Accept Public Fodder & Care Support',
                  subtitle: 'List verified shelter for transparent community fodder support',
                  value: _goshalaAcceptsDonations,
                  onChanged: (v) =>
                      setState(() => _goshalaAcceptsDonations = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Statutory Goshala & Animal Welfare Declaration Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Brand.pale,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.green.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.gavel_rounded, color: Brand.green, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Statutory Goshala & Animal Welfare Declaration',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'I hereby affirm that all trust registration certificates, AWBI/land documents, and shelter capacity details submitted are authentic and compliant with the Prevention of Cruelty to Animals Act, 1960 and State Gau Seva Ayog regulations. I acknowledge that login access will only be granted after administrative document verification by the PashuArogya Administration Board.',
                style: TextStyle(fontSize: 11.5, height: 1.4, color: Brand.ink),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(
                  () => _goshalaDeclarationAccepted =
                      !_goshalaDeclarationAccepted,
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _goshalaDeclarationAccepted,
                      activeColor: Brand.green,
                      onChanged: (v) => setState(
                        () => _goshalaDeclarationAccepted = v ?? true,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'I accept the Goshala welfare & admin audit declaration',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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

        const SizedBox(height: 24),

        // Back and profile save; verification documents are not submitted.
        Row(
          children: [
            Expanded(
              flex: 4,
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _goshalaStage = 2);
                  _scrollToTop();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: Brand.forest,
                  side: const BorderSide(color: Brand.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRegisterGoshala,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Uploading Documents',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.verified_user_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Submit Application',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Post-submission screen for Goshala (Pending Admin Document Verification)
  Widget _buildGoshalaSubmittedScreen() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Brand.border),
        boxShadow: [
          BoxShadow(
            color: Brand.forest.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: Color(0xFFD5F3DF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F8244),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Profile saved — verification pending',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Your profile was saved to the server.\nDocuments remain on this device and were not uploaded.\nYou cannot sign in until secure upload and review are available.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton(
            onPressed: _showGoshalaSubmittedDocumentsModal,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'View Selected Documents',
              style: TextStyle(
                color: Color(0xFF0F8244),
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Your account remains unverified.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: widget.onNavigateToSignIn,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: const Color(0xFF0F8244),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Return to Sign In',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _showGoshalaSubmittedDocumentsModal() {
    final goshalaName = _goshalaNameController.text.trim().isNotEmpty
        ? _goshalaNameController.text.trim()
        : 'Name unavailable';
    final trusteeName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : 'Not provided';
    final regNo = _goshalaRegNoController.text.trim();
    final capacity = _goshalaCapacityController.text.trim().isNotEmpty
        ? _goshalaCapacityController.text.trim()
        : 'Not provided';
    final address = _goshalaAddressController.text.trim().isNotEmpty
        ? _goshalaAddressController.text.trim()
        : '$_selectedVillage, $_selectedDistrict';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Brand.pale,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.folder_shared_rounded,
                          color: Brand.forest,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Submitted Goshala Documents',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Brand.forest,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Brand.pale.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Brand.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goshalaName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ref: ${_submittedRefNo ?? "Reference unavailable"} • Trustee: $trusteeName',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.ink,
                          ),
                        ),
                        Text(
                          '$_selectedGoshalaAuthority • Reg: $regNo',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Capacity: $capacity Animals • $address',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Selected documents (not uploaded)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDocItemTile(
                    title: 'Goshala / Trust Registration Certificate',
                    fileName: _goshalaTrustCertFile?.name ?? 'Not selected',
                  ),
                  const SizedBox(height: 8),
                  _buildDocItemTile(
                    title: 'AWBI / Municipal NOC & Land Proof',
                    fileName: _goshalaLandNocFile?.name ?? 'Not selected',
                  ),
                  const SizedBox(height: 8),
                  _buildDocItemTile(
                    title: 'Authorized Trustee Government ID Proof (Aadhaar / PAN)',
                    fileName: _goshalaTrusteeIdFile?.name ?? 'Not selected',
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: Brand.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Clean high-contrast toggle row with crisp white thumb over green/slate track
  Widget _buildFacilityToggleRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: Brand.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(
              value: value,
              onChanged: onChanged,
              thumbColor: WidgetStateProperty.all(Colors.white),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Brand.green;
                }
                return const Color(0xFFCBD5E1);
              }),
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocItemTile({required String title, required String fileName}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Brand.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.picture_as_pdf_rounded,
            color: Colors.redAccent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Brand.forest,
                  ),
                ),
                Text(
                  fileName,
                  style: const TextStyle(fontSize: 11, color: Brand.muted),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Brand.pale,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Brand.green.withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: Brand.green, size: 14),
                SizedBox(width: 4),
                Text(
                  'Uploaded',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Brand.forest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Document Upload Card
  Widget _buildDocumentUploadCard({
    required int docIndex,
    required String title,
    required String subtitle,
    required XFile? file,
    bool isMissing = false,
  }) {
    final hasFile = file != null;
    final borderColor = hasFile
        ? Brand.green
        : (isMissing ? Colors.red.shade400 : Brand.border);
    final bgColor = hasFile
        ? Brand.pale
        : (isMissing
              ? Colors.red.shade50.withValues(alpha: 0.5)
              : Colors.white);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: hasFile || isMissing ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: hasFile
                  ? Brand.green
                  : (isMissing ? Colors.red.shade100 : Brand.cream),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              hasFile
                  ? Icons.check_circle_rounded
                  : (isMissing
                        ? Icons.warning_amber_rounded
                        : Icons.upload_file_rounded),
              color: hasFile
                  ? Colors.white
                  : (isMissing ? Colors.red.shade700 : Brand.green),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isMissing ? Colors.red.shade900 : Brand.forest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '*',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  hasFile
                      ? file.name
                      : (isMissing ? 'Mandatory upload required' : subtitle),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: hasFile
                        ? Brand.green
                        : (isMissing ? Colors.red.shade700 : Brand.muted),
                    fontWeight: hasFile || isMissing
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => _pickDocument(docIndex),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              foregroundColor: hasFile
                  ? Brand.forest
                  : (isMissing ? Colors.red.shade700 : Brand.green),
              side: BorderSide(
                color: hasFile
                    ? Brand.forest
                    : (isMissing ? Colors.red.shade600 : Brand.green),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              hasFile ? 'Change' : 'Upload',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Standard 1-stage form for Farmer, Goshala, Medical Store
  // -------------------------------------------------------------
  Widget _buildStandardForm(UserRole role) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Full Name
        _buildFieldLabel('Full Name'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          validator: (v) => v == null || v.trim().isEmpty
              ? 'Please enter your full name'
              : null,
          decoration: InputDecoration(
            hintText: role == UserRole.medicalStore
                ? 'e.g. Ramesh Patil (Chemist)'
                : 'e.g. Ramesh Patil',
            prefixIcon: const Icon(Icons.person_outline, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Email
        _buildFieldLabel('Email Address (where OTP code will be sent)'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
          decoration: InputDecoration(
            hintText: role == UserRole.medicalStore
                ? 'medical@pashuarogya.in'
                : 'farmer@gmail.com',
            prefixIcon: const Icon(Icons.email_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Phone
        _buildFieldLabel('Mobile Phone (+91)'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Please enter your mobile phone number';
            }
            final clean = v.trim().replaceAll(RegExp(r'[^0-9]'), '');
            if (clean.length != 10) {
              return 'Phone number must be exactly 10 digits';
            }
            if (!RegExp(r'^[6-9]').hasMatch(clean)) {
              return 'Phone number must start with 6, 7, 8, or 9';
            }
            return null;
          },
          decoration: const InputDecoration(
            counterText: '',
            hintText: '9876543210',
            prefixIcon: Icon(Icons.phone_outlined, color: Brand.green),
          ),
        ),
        const SizedBox(height: 14),

        // Password
        _buildFieldLabel('Password (minimum 8 characters)'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          validator: (v) {
            if (v == null || v.isEmpty) return 'Please create a password';
            if (v.length < 8) {
              return 'Password must be at least 8 characters long';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: 'Enter at least 8 characters',
            prefixIcon: const Icon(Icons.lock_outline, color: Brand.green),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: Brand.muted,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Confirm Password
        _buildFieldLabel('Confirm Password'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          validator: (v) {
            if (v != _passwordController.text) return 'Passwords do not match';
            return null;
          },
          decoration: InputDecoration(
            hintText: 'Re-enter your password',
            prefixIcon: const Icon(
              Icons.lock_reset_outlined,
              color: Brand.green,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                color: Brand.muted,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Location
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('District'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedDistrict,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: _districts.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text(
                          d,
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedDistrict = v);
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
                  _buildFieldLabel('Village / Tehsil'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedVillage,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: _villages.map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(
                          v,
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVillage = v);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Role specific extra field
        _buildFieldLabel(switch (role) {
          UserRole.farmer => 'Farm / Livestock Count',
          UserRole.veterinarian => 'Veterinary Council Reg. No.',
          UserRole.medicalStore => 'Pharmacy / Drug License No.',
          UserRole.goshala => 'Shelter Capacity',
        }),
        const SizedBox(height: 6),
        TextFormField(
          controller: _detailsController,
          decoration: InputDecoration(
            hintText: switch (role) {
              UserRole.farmer => 'e.g. 5 Cows, 2 Buffaloes',
              UserRole.veterinarian => 'e.g. MVC-2018-9482',
              UserRole.medicalStore => 'e.g. Lic #20B/21B-452109',
              UserRole.goshala => 'e.g. 120 Animals capacity',
            },
            prefixIcon: Icon(switch (role) {
              UserRole.farmer => Icons.pets_outlined,
              UserRole.veterinarian => Icons.badge_outlined,
              UserRole.medicalStore => Icons.local_pharmacy_outlined,
              UserRole.goshala => Icons.warehouse_outlined,
            }, color: Brand.green),
          ),
        ),

        const SizedBox(height: 24),

        // Submit Button
        ElevatedButton(
          onPressed: _isLoading ? null : _handleRegisterStandard,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_forward_rounded),
                      SizedBox(width: 8),
                      Text(
                        'Create Account & Get Email OTP',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Brand.forest.withValues(alpha: 0.9),
      ),
    );
  }
}

/// Modal Bottom Sheet for Official Veterinarian Email OTP Verification
class _VetEmailOtpModal extends StatefulWidget {
  const _VetEmailOtpModal({required this.email, required this.authService});

  final String email;
  final FirebaseAuthService authService;

  @override
  State<_VetEmailOtpModal> createState() => _VetEmailOtpModalState();
}

class _VetEmailOtpModalState extends State<_VetEmailOtpModal> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _countdown = 30;
  Timer? _timer;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes[0].requestFocus();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _countdown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown > 0) {
        if (mounted) setState(() => _countdown--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _resend() async {
    if (_countdown > 0 || _isResending) return;
    setState(() => _isResending = true);
    try {
      await widget.authService.sendEmailOtp(widget.email);
      if (mounted) {
        setState(() {
          _isResending = false;
        });
        _startTimer();
        for (final c in _controllers) {
          c.clear();
        }
        _focusNodes[0].requestFocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'A fresh 6-digit code has been sent to ${widget.email}. Please check your Inbox and Spam folder.',
            ),
            backgroundColor: Brand.forest,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isResending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _verify() async {
    final code = _controllers.map((c) => c.text.trim()).join();
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the full 6-digit verification code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);
    try {
      final ok = await widget.authService.verifyEmailOtp(widget.email, code);
      if (ok) {
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          setState(() => _isVerifying = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Invalid verification code. Please check and try again.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isVerifying = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification failed: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Shield Icon
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFD5F3DF),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.mark_email_read_rounded,
                    color: Color(0xFF0F8244),
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Title
              const Text(
                'Verify Email Address',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Brand.forest,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Brand.muted,
                    height: 1.4,
                  ),
                  children: [
                    const TextSpan(
                      text: 'We sent a 6-digit official verification code to\n',
                    ),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Brand.forest,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Brand.pale,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Brand.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.mark_email_read_rounded,
                      color: Brand.green,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'A 6-digit verification code has been dispatched to your email. Please check your Inbox and Spam / Junk folder.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Brand.forest,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 6 PIN Input Boxes
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    return Container(
                      width: 44,
                      height: 52,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      child: TextFormField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                          filled: true,
                          fillColor: Brand.pale.withValues(alpha: 0.5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Brand.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Brand.green,
                              width: 2,
                            ),
                          ),
                        ),
                        onChanged: (val) {
                          if (val.isNotEmpty && index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (val.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                          if (_controllers.every(
                            (c) => c.text.trim().isNotEmpty,
                          )) {
                            _verify();
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 22),

              // Verify & Continue Button
              ElevatedButton(
                onPressed: _isVerifying ? null : _verify,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isVerifying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Verify OTP & Continue',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),

              // Resend code row
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    "Didn't receive code? ",
                    style: TextStyle(color: Brand.muted, fontSize: 13),
                  ),
                  _countdown > 0
                      ? Text(
                          'Resend in ${_countdown}s',
                          style: const TextStyle(
                            color: Brand.muted,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        )
                      : GestureDetector(
                          onTap: _resend,
                          child: const Text(
                            'Resend Code',
                            style: TextStyle(
                              color: Brand.green,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
