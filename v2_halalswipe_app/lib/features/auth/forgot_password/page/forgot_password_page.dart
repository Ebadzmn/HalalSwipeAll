import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_typography.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/halal_wave_background.dart';

enum _Step { email, otp, newPassword }

/// Password recovery: email -> 6-digit OTP (sent by email) -> new password.
class ForgotPasswordPage extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordPage({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final TextEditingController _email;
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  _Step _step = _Step.email;
  bool _loading = false;
  bool _obscure = true;
  String? _error;
  String _maskedEmail = '';
  String? _resetToken;
  int _cooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _otp.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await action();
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _sendOtp() async {
    final email = _email.text.trim();
    if (!_emailRegex.hasMatch(email)) {
      setState(() => _error = 'Please enter a valid email address');
      return;
    }
    await _run(() async {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.forgotPassword,
        body: {'email': email},
      );
      if (res.isSuccess) {
        _maskedEmail = (res.data?['maskedEmail'] as String?) ?? email;
        _otp.clear();
        _step = _Step.otp;
        _startCooldown();
      } else {
        _error = res.message ?? 'Could not send the code. Please try again.';
      }
    });
  }

  Future<void> _verifyOtp() async {
    if (_otp.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    await _run(() async {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.verifyResetOtp,
        body: {'email': _email.text.trim(), 'otp': _otp.text},
      );
      if (res.isSuccess && res.data?['resetToken'] != null) {
        _resetToken = res.data!['resetToken'] as String;
        _step = _Step.newPassword;
      } else {
        _error = res.message ?? 'Invalid or expired code';
      }
    });
  }

  Future<void> _resetPassword() async {
    if (_password.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    await _run(() async {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.resetPassword,
        body: {'resetToken': _resetToken, 'newPassword': _password.text},
      );
      if (res.isSuccess) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password updated. Please sign in with your new password.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      } else {
        _error = res.message ?? 'Could not reset password. Please request a new code.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HalalWaveBackground(
        mode: WaveThemeMode.light,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primaryBurgundy),
                  onPressed: () {
                    if (_step == _Step.email) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() {
                        _error = null;
                        _step = _step == _Step.newPassword ? _Step.otp : _Step.email;
                      });
                    }
                  },
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(_title, style: AppTypography.screenTitle(color: AppColors.darkText)),
                      const SizedBox(height: 8),
                      Text(_subtitle, style: AppTypography.body(color: AppColors.mutedText)),
                      const SizedBox(height: 28),
                      ..._fields(),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                      ],
                      const SizedBox(height: 24),
                      CustomButton(
                        text: _buttonText,
                        isLoading: _loading,
                        onPressed: switch (_step) {
                          _Step.email => _sendOtp,
                          _Step.otp => _verifyOtp,
                          _Step.newPassword => _resetPassword,
                        },
                      ),
                      if (_step == _Step.otp) ...[
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: (_cooldown > 0 || _loading) ? null : _sendOtp,
                          child: Text(_cooldown > 0 ? 'Resend code in ${_cooldown}s' : 'Resend code'),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _error = null;
                            _step = _Step.email;
                          }),
                          child: const Text('Wrong email? Change it'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _title => switch (_step) {
        _Step.email => 'Forgot Password?',
        _Step.otp => 'Enter the code',
        _Step.newPassword => 'Set a new password',
      };

  String get _subtitle => switch (_step) {
        _Step.email => 'Enter the email you registered with. We will send you a 6-digit code to reset your password.',
        _Step.otp => 'We sent a 6-digit code to $_maskedEmail. It expires in 10 minutes. Check your spam folder too.',
        _Step.newPassword => 'Choose a new password for your account.',
      };

  String get _buttonText => switch (_step) {
        _Step.email => 'Send Code',
        _Step.otp => 'Verify Code',
        _Step.newPassword => 'Reset Password',
      };

  List<Widget> _fields() {
    switch (_step) {
      case _Step.email:
        return [
          CustomTextField(
            controller: _email,
            labelText: 'Email Address',
            hintText: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(Icons.email_rounded, color: AppColors.primaryBurgundy, size: 20),
          ),
        ];
      case _Step.otp:
        return [
          TextField(
            controller: _otp,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              counterText: '',
              hintText: '------',
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ];
      case _Step.newPassword:
        return [
          CustomTextField(
            controller: _password,
            labelText: 'New Password',
            hintText: '••••••••',
            obscureText: _obscure,
            prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.primaryBurgundy, size: 20),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: AppColors.mutedText, size: 20),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            controller: _confirm,
            labelText: 'Confirm Password',
            hintText: '••••••••',
            obscureText: _obscure,
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryBurgundy, size: 20),
          ),
        ];
    }
  }
}
