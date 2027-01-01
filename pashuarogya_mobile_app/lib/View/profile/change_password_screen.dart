import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/brand.dart';
import '../../Services/firebase_auth_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({
    this.authService,
    this.userEmail,
    super.key,
  });

  final FirebaseAuthService? authService;
  final String? userEmail;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  bool _isLoading = false;
  bool _isSuccess = false;
  String? _errorMessage;

  late final FirebaseAuthService _authService =
      widget.authService ?? FirebaseAuthService();

  @override
  void initState() {
    super.initState();
    _newPasswordCtrl.addListener(() => setState(() {}));
    _confirmPasswordCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  // Password validation & strength calculations
  bool get _hasMinLength => _newPasswordCtrl.text.length >= 8;
  bool get _hasUppercase => _newPasswordCtrl.text.contains(RegExp(r'[A-Z]'));
  bool get _hasLowercase => _newPasswordCtrl.text.contains(RegExp(r'[a-z]'));
  bool get _hasDigits => _newPasswordCtrl.text.contains(RegExp(r'[0-9]'));
  bool get _hasSpecialChar =>
      _newPasswordCtrl.text.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'));

  double get _strengthScore {
    if (_newPasswordCtrl.text.isEmpty) return 0.0;
    int score = 0;
    if (_hasMinLength) score++;
    if (_hasUppercase) score++;
    if (_hasLowercase) score++;
    if (_hasDigits) score++;
    if (_hasSpecialChar) score++;
    return (score / 5.0).clamp(0.0, 1.0);
  }

  Color get _strengthColor {
    final s = _strengthScore;
    if (s <= 0.4) return const Color(0xFFEF4444); // Red
    if (s <= 0.7) return const Color(0xFFF59E0B); // Amber
    return Brand.green; // Green
  }

  String get _strengthLabel {
    final s = _strengthScore;
    if (s == 0.0) return 'Enter a password';
    if (s <= 0.4) return 'Weak — add letters, numbers & symbols';
    if (s <= 0.7) return 'Medium — good strength';
    return 'Strong & secure password';
  }

  bool get _passwordsMatch =>
      _newPasswordCtrl.text.isNotEmpty &&
      _newPasswordCtrl.text == _confirmPasswordCtrl.text;

  Future<void> _submitChangePassword() async {
    if (!_formKey.currentState!.validate()) return;

    if (_strengthScore < 0.6) {
      setState(() {
        _errorMessage =
            'Please choose a stronger password (at least 8 characters with numbers and mixed cases).';
      });
      return;
    }

    if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() {
        _errorMessage = 'New passwords do not match. Please verify.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.changePassword(
        currentPassword: _currentPasswordCtrl.text,
        newPassword: _newPasswordCtrl.text,
      );

      HapticFeedback.heavyImpact();
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Password changed successfully! Your account is secure.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          backgroundColor: Brand.forest,
          duration: Duration(seconds: 3),
        ),
      );

      // Gracefully pop after success animation
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) Navigator.pop(context);
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      HapticFeedback.vibrate();
      setState(() {
        _isLoading = false;
        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          _errorMessage =
              'Current password is incorrect. Please re-enter your existing password.';
        } else if (e.code == 'weak-password') {
          _errorMessage =
              'The new password is too weak. Please use at least 8 characters with letters, numbers, and symbols.';
        } else if (e.code == 'requires-recent-login') {
          _errorMessage =
              'For security reasons, this operation requires recent login. Please sign out and sign in again before changing password.';
        } else {
          _errorMessage = e.message ?? 'Failed to update password. Please try again.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error updating password: $e';
      });
    }
  }

  Future<void> _sendResetEmail() async {
    try {
      await _authService.sendPasswordResetToCurrentUser();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset instructions sent to your registered email address.'),
          backgroundColor: Brand.forest,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send reset email: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Widget _buildCheckItem(String text, bool met, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 14,
            color: met ? Brand.green : (isDark ? Brand.darkMuted : const Color(0xFF94A3B8)),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: met ? FontWeight.w800 : FontWeight.w500,
              color: met
                  ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                  : (isDark ? Brand.darkMuted : const Color(0xFF64748B)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final headingColor = isDark ? Colors.white : Brand.forest;
    final cardColor = isDark ? Brand.darkCard : Colors.white;
    final borderColor = isDark ? Brand.darkBorder : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: headingColor),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Change Password',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: headingColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Security Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF0F392B), Color(0xFF14532D)]
                        : const [Brand.forest, Brand.green],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Brand.green.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_reset_rounded, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Account Security',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Update your password to keep your farm data, livestock records & credentials safe.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Error banner if any
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Success Banner
              if (_isSuccess) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: Color(0xFF15803D), size: 22),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Password updated successfully! Redirecting...',
                          style: TextStyle(
                            color: Color(0xFF166534),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Current Password Field
              Text(
                'Current Password',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _currentPasswordCtrl,
                obscureText: _obscureCurrent,
                enabled: !_isLoading && !_isSuccess,
                decoration: InputDecoration(
                  hintText: 'Enter your current password',
                  prefixIcon: const Icon(Icons.key_rounded, color: Brand.green),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureCurrent ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                    onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Brand.green, width: 2),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your current password.';
                  }
                  return null;
                },
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _sendResetEmail,
                  child: const Text(
                    'Forgot Current Password?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Brand.green,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // New Password Field
              Text(
                'New Password',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _newPasswordCtrl,
                obscureText: _obscureNew,
                enabled: !_isLoading && !_isSuccess,
                decoration: InputDecoration(
                  hintText: 'Enter at least 8 characters',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: Brand.green),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Brand.green, width: 2),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.length < 8) {
                    return 'Password must be at least 8 characters long.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              // Live Strength Bar
              if (_newPasswordCtrl.text.isNotEmpty) ...[
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _strengthScore,
                          minHeight: 5,
                          backgroundColor: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(_strengthColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _strengthLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _strengthColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  children: [
                    _buildCheckItem('8+ chars', _hasMinLength, isDark),
                    _buildCheckItem('Uppercase', _hasUppercase, isDark),
                    _buildCheckItem('Lowercase', _hasLowercase, isDark),
                    _buildCheckItem('Number', _hasDigits, isDark),
                    _buildCheckItem('Symbol', _hasSpecialChar, isDark),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              // Confirm New Password Field
              Text(
                'Confirm New Password',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _confirmPasswordCtrl,
                obscureText: _obscureConfirm,
                enabled: !_isLoading && !_isSuccess,
                decoration: InputDecoration(
                  hintText: 'Re-enter your new password',
                  helperText: _confirmPasswordCtrl.text.isEmpty
                      ? null
                      : (_passwordsMatch ? 'Passwords match' : 'Passwords do not match'),
                  helperStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _passwordsMatch ? Brand.green : const Color(0xFFEF4444),
                  ),
                  prefixIcon: const Icon(Icons.lock_rounded, color: Brand.green),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Brand.green, width: 2),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Please confirm your new password.';
                  }
                  if (val != _newPasswordCtrl.text) {
                    return 'Passwords do not match.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading || _isSuccess ? null : _submitChangePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.forest,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Brand.forest.withValues(alpha: 0.6),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shield_rounded, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Update Password',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
