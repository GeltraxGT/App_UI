// Auth screens — P-00 Splash, P-01 Login, P-02 Change password.
//
// Built from docs/spec-parent.md §3 (Figma governs copy/layout; the
// Simpedu_AppW auth screens govern behaviour where Figma is silent).
// House style comes from lib/shared.dart (AppColors, sidePadding).
import 'dart:async';

import 'package:flutter/material.dart';

import '../shared.dart';

/// Brand gradient, kept verbatim for the splash and the login logo tile
/// (spec §1.1 — no app equivalent exists).
const _brandGradient = LinearGradient(
  colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);

/// The "S" logo mark: a text glyph in a rounded tile (spec §1.4 — no
/// image asset). White tile with indigo "S" on the splash, gradient tile
/// with a white "S" on login.
class _LogoTile extends StatelessWidget {
  const _LogoTile({
    required this.size,
    required this.radius,
    required this.fontSize,
    required this.gradient,
  });

  final double size;
  final double radius;
  final double fontSize;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: gradient ? _brandGradient : null,
        color: gradient ? null : Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        'S',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: gradient ? Colors.white : const Color(0xFF5B67E8),
        ),
      ),
    );
  }
}

/// Black house CTA (spec §1.2 `blackBtnA`: 350 × 56, radius 999,
/// 16 Semi Bold white label).
class _BlackButton extends StatelessWidget {
  const _BlackButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF111111),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Form-field label (spec §1.2 `fieldA`: 12 Semi Bold muted above the box).
Widget _fieldLabel(String label) {
  return Text(
    label,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.muted,
    ),
  );
}

/// Form-field box (spec §1.2 `fieldA`: white, radius 16, 1px line border).
InputDecoration _fieldDecoration({required String hintText}) {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    borderSide: BorderSide(color: AppColors.line),
  );
  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(fontSize: 16, color: AppColors.muted),
    filled: true,
    fillColor: AppColors.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: AppColors.sageDark),
    ),
    errorBorder: border.copyWith(
      borderSide: const BorderSide(color: AppColors.rose),
    ),
    focusedErrorBorder: border.copyWith(
      borderSide: const BorderSide(color: AppColors.rose),
    ),
  );
}

/// P-00 · Splash.
///
/// Full-bleed brand gradient with deco circles, the "S" logo tile,
/// "Simpedu", the Figma tagline and the Greenwood High footer. Advances
/// by calling [onFinished] after ~2 seconds; the timer is cancelled on
/// dispose. (How/when the splash advances is "not specified in design" —
/// the ~2 s auto-advance is this screen's behaviour; the parent agent
/// wires what happens next.)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _decoCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: _brandGradient),
        child: Stack(
          children: [
            // Deco circles, Figma geometry (390 × 844 frame).
            Positioned(top: -80, left: 240, child: _decoCircle(260, 0.12)),
            Positioned(top: 520, left: -90, child: _decoCircle(240, 0.10)),
            Positioned(top: 600, left: 300, child: _decoCircle(140, 0.08)),
            SafeArea(
              child: Column(
                children: [
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LogoTile(
                            size: 72,
                            radius: 24,
                            fontSize: 36,
                            gradient: false,
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Simpedu',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: sidePadding,
                            ),
                            child: Text(
                              'Attendance, homework and fees — in one place.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Text(
                      'Greenwood High  ·  Parent & Teacher app',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// P-01 · Parent — Login.
///
/// Gradient logo tile, "Welcome back", Parent/Teacher role picker
/// (Parent default), phone + password fields, black "Sign in" button,
/// "Forgot password?" link and the demo-hint card. Mock auth: any
/// non-empty phone + password signs in with the picked role; an empty
/// field shows an inline error. "Forgot password?" has no destination
/// in Figma, so it calls [onForgotPassword] and the parent decides.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onSignedIn,
    required this.onForgotPassword,
  });

  /// Called with the picked role ('Parent' or 'Teacher') on sign-in.
  final ValueChanged<String> onSignedIn;

  final VoidCallback onForgotPassword;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'Parent';
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSignedIn(_role);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: sidePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                const Row(
                  children: [
                    _LogoTile(
                      size: 56,
                      radius: 18,
                      fontSize: 28,
                      gradient: true,
                    ),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Simpedu',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          'Greenwood High',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 44),
                const Text(
                  'Welcome back',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Sign in to see your child's school day.",
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 24),
                _RolePicker(
                  role: _role,
                  onChanged: (role) => setState(() => _role = role),
                ),
                const SizedBox(height: 24),
                _fieldLabel('Phone number'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(
                    hintText: '10-digit mobile number',
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty
                          ? 'Enter your phone number'
                          : null,
                ),
                const SizedBox(height: 16),
                _fieldLabel('Password'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: _fieldDecoration(hintText: 'Your account password')
                      .copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                          ),
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                  validator: (value) =>
                      (value ?? '').isEmpty ? 'Enter your password' : null,
                ),
                const SizedBox(height: 24),
                _BlackButton(label: 'Sign in', onPressed: _submit),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: widget.onForgotPassword,
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.sageDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.blueSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Demo mode — any phone number and password works.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.blue,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Role picker (P-01): white pill with a 1px border; the selected half
/// is black with white text, the other half transparent with ink text.
class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.role, required this.onChanged});

  final String role;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: ['Parent', 'Teacher'].map((option) {
          final isSelected = option == role;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF111111)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// P-02 · Parent — Change password.
///
/// "Set a new password", new + confirm fields, black "Update password"
/// button and the 8+ characters hint. Validation follows Figma's rule
/// (8+ characters) with AppW's behaviour: too short or empty shows an
/// inline error, a mismatch shows "The new passwords do not match.",
/// and a valid submit shows a "Password updated" SnackBar and calls
/// [onUpdated]. No back affordance in Figma; as a pushed screen in the
/// app this Scaffold carries the standard AppBar back button (no title
/// — the 24pt heading in the body is the title).
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.onUpdated});

  final VoidCallback onUpdated;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _mismatchError;

  @override
  void dispose() {
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _clearMismatch() {
    if (_mismatchError != null) {
      setState(() => _mismatchError = null);
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_newController.text != _confirmController.text) {
      setState(() => _mismatchError = 'The new passwords do not match.');
      return;
    }
    setState(() => _mismatchError = null);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Password updated')));
    widget.onUpdated();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.ink),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Set a new password',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your account was created with a default password. Choose a new one to continue.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.muted,
                  height: 20 / 14,
                ),
              ),
              const SizedBox(height: 32),
              _fieldLabel('New password'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _newController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _clearMismatch(),
                decoration: _fieldDecoration(
                  hintText: 'At least 8 characters',
                ),
                validator: (value) {
                  if ((value ?? '').isEmpty) return 'Choose a new password.';
                  if (value!.length < 8) return 'Use at least 8 characters.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _fieldLabel('Confirm new password'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearMismatch(),
                onFieldSubmitted: (_) => _submit(),
                decoration: _fieldDecoration(
                  hintText: 'Repeat the new password',
                ),
                validator: (value) => (value ?? '').isEmpty
                    ? 'Repeat the new password.'
                    : null,
              ),
              if (_mismatchError != null) ...[
                const SizedBox(height: 16),
                Text(
                  _mismatchError!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.rose,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              _BlackButton(label: 'Update password', onPressed: _submit),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Use 8 or more characters with a mix of letters and numbers.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
