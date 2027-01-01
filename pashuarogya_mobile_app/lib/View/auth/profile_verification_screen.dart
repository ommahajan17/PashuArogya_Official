import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_media_repository.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/user_role_service.dart';
import '../legal/privacy_screen.dart';
import 'registration_screen.dart';

class ProfileVerificationScreen extends StatefulWidget {
  const ProfileVerificationScreen({
    required this.state,
    required this.registrationPayload,
    required this.onFinished,
    this.authService,
    super.key,
  });

  final AppState state;
  final RegistrationPayload? registrationPayload;
  final VoidCallback onFinished;
  final FirebaseAuthService? authService;

  @override
  State<ProfileVerificationScreen> createState() =>
      _ProfileVerificationScreenState();
}

class _ProfileVerificationScreenState extends State<ProfileVerificationScreen> {
  XFile? _aadhaarFront;
  XFile? _aadhaarBack;
  final _picker = ImagePicker();
  bool _consentAccepted = true;
  bool _isSubmitting = false;

  Future<void> _pickImage(bool isFront) async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: Brand.green,
                ),
                title: const Text(
                  'Take Photo with Camera',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: Brand.green,
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );

      if (source == null) return;
      final file = await _picker.pickImage(source: source, imageQuality: 85);
      if (file != null && mounted) {
        setState(() {
          if (isFront) {
            _aadhaarFront = file;
          } else {
            _aadhaarBack = file;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        final raw = e.toString().toLowerCase();
        final friendly = raw.contains('camera_access_denied')
            ? 'Camera access is turned off. Allow camera permission in phone Settings, or choose from Gallery.'
            : raw.contains('photo_access_denied') ||
                  raw.contains('permission_denied')
            ? 'Gallery permission is turned off. Allow photo access in phone Settings to attach your ID.'
            : 'Could not attach document. Please try another photo or check app permissions.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendly), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  Future<void> _handleSkipVerification() async {
    await _handleComplete();
  }

  Future<void> _handleComplete() async {
    if (!_consentAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the DPDP Act 2023 Consent to proceed'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final p = widget.registrationPayload;
      final identity = BackendIdentityRepository();
      final backendUser = await identity.getCurrentUser();
      final backendRole = UserRoleService().parseRole(
        backendUser['role']?.toString(),
      );

      if (backendUser['accountStatus']?.toString() != 'ACTIVE') {
        await widget.authService?.signOut();
        throw const BackendApiException(
          code: 'ACCOUNT_NOT_ACTIVE',
          message: 'This account is not active.',
          statusCode: 403,
        );
      }
      if (backendRole == null ||
          (widget.state.role != null && backendRole != widget.state.role)) {
        await widget.authService?.signOut();
        throw const BackendApiException(
          code: 'ACCOUNT_ROLE_MISMATCH',
          message: 'This account does not match the selected portal.',
          statusCode: 403,
        );
      }

      if (p != null) {
        await widget.state.loginWithEmail(p.email);
        await widget.state.setRole(backendRole);
        await widget.state.updateProfile(
          name: p.name,
          villageName: p.village,
          districtName: p.district,
        );
        if (p.additionalDetails.isNotEmpty) {
          await widget.state.setLivestockCount(p.additionalDetails);
        }
      } else if (widget.state.email != null) {
        await widget.state.loginWithEmail(widget.state.email!);
        await widget.state.setRole(backendRole);
      }

      if (_aadhaarFront != null && _aadhaarBack != null) {
        final media = BackendMediaRepository();
        final (frontType, backType) = switch (backendRole) {
          UserRole.veterinarian => (
            'VETERINARIAN_COUNCIL_CERTIFICATE',
            'VETERINARIAN_ID_PROOF',
          ),
          UserRole.goshala => (
            'GOSHALA_TRUST_CERTIFICATE',
            'GOSHALA_TRUSTEE_ID',
          ),
          _ => ('FARMER_ID_PROOF_FRONT', 'FARMER_ID_PROOF_BACK'),
        };
        await media.uploadProfileDocument(
          documentType: frontType,
          file: _aadhaarFront!,
        );
        await media.uploadProfileDocument(
          documentType: backType,
          file: _aadhaarBack!,
        );
      }

      await widget.state.recordPrivacyConsent(accepted: true);

      if (mounted) {
        widget.onFinished();
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error completing profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildUploadCard({
    required String title,
    required String subtitle,
    required XFile? file,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: file != null ? Brand.pale : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: file != null ? Brand.green : Brand.border,
            width: file != null ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: file != null
                    ? Brand.green.withValues(alpha: 0.15)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Brand.border),
              ),
              child: file != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(file.path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.check, color: Brand.green),
                      ),
                    )
                  : const Icon(Icons.add_a_photo_outlined, color: Brand.muted),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    file != null ? 'Document attached successfully' : subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: file != null ? Brand.green : Brand.muted,
                      fontWeight: file != null
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              file != null
                  ? Icons.check_circle_rounded
                  : Icons.upload_file_rounded,
              color: file != null ? Brand.green : Brand.muted,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.state.role ?? UserRole.farmer;

    return Scaffold(
      backgroundColor: Brand.cream,
      appBar: AppBar(
        backgroundColor: Brand.cream,
        elevation: 0,
        title: const Text(
          'Identity & Verification',
          style: TextStyle(
            color: Brand.forest,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        switch (role) {
                          UserRole.veterinarian =>
                            'Verify Veterinary Credentials',
                          UserRole.medicalStore => 'Verify Pharmacy License',
                          UserRole.goshala => 'Verify Goshala Registration',
                          UserRole.farmer => 'Verify Your Identity',
                        },
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        switch (role) {
                          UserRole.veterinarian => 'Upload your veterinary council certificate or degree',
                          UserRole.medicalStore => 'Upload your drug license or chemist registration certificate',
                          UserRole.goshala => 'Upload trust registration or animal welfare certificate',
                          UserRole.farmer => 'Upload your Aadhaar or Government ID for verified farmer badge',
                        },
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Brand.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Document upload cards
                      _buildUploadCard(
                        title: switch (role) {
                          UserRole.veterinarian => 'License / Degree (Front)',
                          UserRole.medicalStore =>
                            'Drug License #20B/21B (Front)',
                          _ => 'Aadhaar Card (Front)',
                        },
                        subtitle: 'Photo of the front page',
                        file: _aadhaarFront,
                        onTap: () => _pickImage(true),
                      ),
                      const SizedBox(height: 14),

                      _buildUploadCard(
                        title: switch (role) {
                          UserRole.veterinarian =>
                            'License / Council ID (Back)',
                          UserRole.medicalStore =>
                            'Drug License / Authority (Back)',
                          _ => 'Aadhaar Card (Back)',
                        },
                        subtitle: 'Photo of the back address page',
                        file: _aadhaarBack,
                        onTap: () => _pickImage(false),
                      ),

                      const SizedBox(height: 28),

                      // DPDP Act 2023 Statutory Consent Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Brand.pale,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Brand.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.gavel_rounded,
                                  color: Brand.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'DPDP Act 2023 Consent',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: Brand.forest,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'In compliance with the Digital Personal Data Protection (DPDP) Act 2023 of India, your data is encrypted and used strictly for livestock health diagnostics and veterinary care.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: Brand.forest.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _consentAccepted,
                                    activeColor: Brand.green,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (val) => setState(
                                      () => _consentAccepted = val ?? false,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () =>
                                          _consentAccepted = !_consentAccepted,
                                    ),
                                    child: const Text(
                                      'I consent to PashuArogya processing my livestock records and contact details.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Brand.forest,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PrivacyScreen(),
                                ),
                              ),
                              child: const Text(
                                'Read full PashuArogya Privacy Policy & Consent Terms',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Brand.green,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Complete Button
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _handleComplete,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        child: _isSubmitting
                            ? const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Completing Setup',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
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
                                    Icon(Icons.check_circle_outline_rounded),
                                    SizedBox(width: 8),
                                    Text(
                                      'Complete Registration & Enter App',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),

                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : _handleSkipVerification,
                        icon: const Icon(
                          Icons.fast_forward_rounded,
                          color: Brand.green,
                          size: 18,
                        ),
                        label: const Text(
                          'Skip for now (Enter App Directly)',
                          style: TextStyle(
                            color: Brand.forest,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          side: BorderSide(
                            color: Brand.green.withValues(alpha: 0.5),
                          ),
                          backgroundColor: Brand.pale.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
