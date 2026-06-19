import 'package:appointment2/screen/auth/register-screen/register-screen2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../di.dart';
import 'register-view-model.dart';

class _R {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const error        = Color(0xFFE53935);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
  static const success      = Color(0xFF2E7D32);
}

// ── Password condition model ──────────────────────────────────────────────────
class _PasswordCondition {
  final String label;
  final bool Function(String) check;
  _PasswordCondition({required this.label, required this.check});
}

class RegisterScreen extends StatefulWidget {
  static String routeName = "register";
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  AnimationController? _animCtrl;
  Animation<double> _fadeAnim = const AlwaysStoppedAnimation(1.0);

  // Password strength tracking
  String _currentPassword = '';
  bool   _showConditions  = false;

  static const _delays = [0, 80, 160, 240, 320, 400, 480];

  // ── Password conditions ───────────────────────────────────────────────────
  late final List<_PasswordCondition> _conditions = [
    _PasswordCondition(
      label: 'At least 6 characters',
      check: (p) => p.length >= 6,
    ),
    _PasswordCondition(
      label: 'Contains a number (0–9)',
      check: (p) => p.contains(RegExp(r'[0-9]')),
    ),
    _PasswordCondition(
      label: 'Contains an uppercase letter (A–Z)',
      check: (p) => p.contains(RegExp(r'[A-Z]')),
    ),
    _PasswordCondition(
      label: 'Contains a lowercase letter (a–z)',
      check: (p) => p.contains(RegExp(r'[a-z]')),
    ),
    _PasswordCondition(
      label: 'Contains a special character (!@#\$...)',
      check: (p) => p.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]')),
    ),
  ];

  int get _metCount => _conditions.where((c) => c.check(_currentPassword)).length;
  bool get _allMet  => _metCount == _conditions.length;

  Color get _strengthColor {
    if (_metCount <= 1) return const Color(0xFFE53935);
    if (_metCount <= 2) return const Color(0xFFFF6D00);
    if (_metCount <= 3) return const Color(0xFFFDD835);
    if (_metCount <= 4) return const Color(0xFF43A047);
    return const Color(0xFF1B5E20);
  }

  String get _strengthLabel {
    if (_metCount <= 1) return 'Very Weak';
    if (_metCount <= 2) return 'Weak';
    if (_metCount <= 3) return 'Fair';
    if (_metCount <= 4) return 'Strong';
    return 'Very Strong';
  }

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _animCtrl!, curve: Curves.easeOut);
    _animCtrl!.forward();
  }

  @override
  void dispose() {
    _animCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => getIt<RegisterFillViewModel>(),
      child: Scaffold(
        backgroundColor: _R.surface,
        body: BlocConsumer<RegisterFillViewModel, RegisterState>(
          listener: (context, state) {
            if (state is RegisterFailure) {
              _showSnack(context, state.message, isError: true);
            } else if (state is RegisterSuccess) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<RegisterFillViewModel>(),
                    child: const FillProfileScreen(),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            final vm = context.read<RegisterFillViewModel>();
            return FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                child: SafeArea(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(l10n),
                        _buildStepIndicator(activeStep: 1, l10n: l10n),
                        const SizedBox(height: 28),

                        // Full name
                        _buildAnimatedField(
                          delay: _delays[0],
                          child: _buildInputField(
                            vm.fullNameController, l10n.fullName,
                            Icons.person_outline_rounded,
                                (v) => v!.isEmpty ? l10n.nameRequired : null,
                          ),
                        ),

                        // Email
                        _buildAnimatedField(
                          delay: _delays[1],
                          child: _buildInputField(
                            vm.emailController, l10n.emailAddress,
                            Icons.mail_outline_rounded,
                                (v) {
                              if (v!.isEmpty) return l10n.emailRequired;
                              if (!v.contains('@')) return l10n.emailInvalid;
                              return null;
                            },
                            keyboard: TextInputType.emailAddress,
                          ),
                        ),

                        // Phone
                        _buildAnimatedField(
                          delay: _delays[2],
                          child: _buildInputField(
                            vm.phoneController, l10n.phoneNumber,
                            Icons.phone_outlined,
                                (v) {
                              if (v!.isEmpty) return l10n.phoneRequired;
                              if (v.length < 10) return l10n.phoneInvalid;
                              return null;
                            },
                            keyboard: TextInputType.phone,
                          ),
                        ),

                        // Password + conditions
                        _buildAnimatedField(
                          delay: _delays[3],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputField(
                                vm.passController, l10n.password,
                                Icons.lock_outline_rounded,
                                    (v) {
                                  if (v!.isEmpty) return l10n.passwordRequired;
                                  if (v.length < 6)  return l10n.passwordTooShort;
                                  if (!v.contains(RegExp(r'[0-9]')))
                                    return 'Password must contain at least one number';
                                  return null;
                                },
                                isPass: true,
                                onChanged: (val) {
                                  setState(() {
                                    _currentPassword = val;
                                    _showConditions  = val.isNotEmpty;
                                  });
                                },
                              ),

                              // ── Password condition checkboxes ─────────────
                              if (_showConditions)
                                _buildPasswordConditions(),
                            ],
                          ),
                        ),

                        // Confirm password
                        _buildAnimatedField(
                          delay: _delays[4],
                          child: _buildInputField(
                            vm.confirmPassController, l10n.confirmPassword,
                            Icons.lock_outline_rounded,
                                (v) => v != vm.passController.text
                                ? l10n.passwordsNoMatch
                                : null,
                            isPass: true,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Terms
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: const TextStyle(
                                  fontSize: 12.5, color: _R.textLight),
                              children: [
                                TextSpan(text: l10n.termsPrefix),
                                TextSpan(
                                  text: l10n.termsOfService,
                                  style: const TextStyle(
                                    color: _R.primary,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                TextSpan(text: l10n.termsAnd),
                                TextSpan(
                                  text: l10n.privacyPolicy,
                                  style: const TextStyle(
                                    color: _R.primary,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Next button
                        _buildAnimatedField(
                          delay: _delays[5],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: _buildNextButton(context, state, vm, l10n),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Sign in link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.alreadyHaveAccount,
                                style: const TextStyle(
                                    color: _R.textMid, fontSize: 13.5)),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Text(l10n.signIn,
                                  style: const TextStyle(
                                    color: _R.primary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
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

  // ── Password condition checkboxes ───────────────────────────────────────────
  Widget _buildPasswordConditions() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _R.divider),
        boxShadow: const [
          BoxShadow(color: _R.shadow, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Strength bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _metCount / _conditions.length,
                    minHeight: 6,
                    backgroundColor: _R.divider,
                    valueColor:
                    AlwaysStoppedAnimation<Color>(_strengthColor),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _strengthLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _strengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Condition rows
          ..._conditions.map((c) {
            final met = c.check(_currentPassword);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: met ? _R.accent : Colors.transparent,
                      border: Border.all(
                        color: met ? _R.accent : _R.textLight,
                        width: 1.5,
                      ),
                    ),
                    child: met
                        ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 13)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    c.label,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: met ? _R.textDark : _R.textLight,
                      fontWeight:
                      met ? FontWeight.w600 : FontWeight.normal,
                      decoration: met
                          ? TextDecoration.none
                          : TextDecoration.none,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
      decoration: const BoxDecoration(
        color: _R.primary,
        borderRadius: BorderRadius.only(
          bottomLeft:  Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.health_and_safety_outlined,
                color: Colors.white, size: 26),
          ),
          const SizedBox(height: 16),
          Text(l10n.createAccount,
              style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w800,
                color: Colors.white, letterSpacing: -0.5, height: 1.1,
              )),
          const SizedBox(height: 6),
          Text(l10n.registerSubtitle,
              style: TextStyle(
                  fontSize: 14, color: Colors.white.withOpacity(0.75))),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(
      {required int activeStep, required AppLocalizations l10n}) {
    final steps = [l10n.stepBasicInfo, l10n.stepProfile, l10n.stepDone];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            final filled = (i ~/ 2) < activeStep - 1;
            return Expanded(
              child: Container(height: 2,
                  color: filled ? _R.accent : _R.divider),
            );
          }
          final step   = i ~/ 2 + 1;
          final active = step == activeStep;
          final done   = step < activeStep;
          return Column(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? _R.accent : active ? _R.primary : _R.divider,
              ),
              child: Center(
                child: done
                    ? const Icon(Icons.check_rounded,
                    color: Colors.white, size: 16)
                    : Text('$step',
                    style: TextStyle(
                      color: active ? Colors.white : _R.textLight,
                      fontWeight: FontWeight.w700, fontSize: 13,
                    )),
              ),
            ),
            const SizedBox(height: 4),
            Text(steps[step - 1],
                style: TextStyle(
                  fontSize: 10.5,
                  color:      active ? _R.primary : _R.textLight,
                  fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                )),
          ]);
        }),
      ),
    );
  }

  Widget _buildAnimatedField({required int delay, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOut,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: c),
      ),
      child: child,
    );
  }

  Widget _buildInputField(
      TextEditingController controller,
      String label,
      IconData icon,
      String? Function(String?) validator, {
        bool isPass = false,
        TextInputType keyboard = TextInputType.text,
        void Function(String)? onChanged,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: _StyledField(
        controller: controller,
        label:      label,
        icon:       icon,
        validator:  validator,
        isPassword: isPass,
        keyboard:   keyboard,
        onChanged:  onChanged,
      ),
    );
  }

  Widget _buildNextButton(BuildContext context, RegisterState state,
      RegisterFillViewModel vm, AppLocalizations l10n) {
    final loading = state is FillProfileLoading;
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: loading
            ? null
            : () {
          if (_formKey.currentState!.validate()) {
            vm.saveBasicInfo();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor:         _R.primary,
          disabledBackgroundColor: _R.primary.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        child: loading
            ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, color: Colors.white))
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.continueButton,
                style: const TextStyle(
                  color: Colors.white, fontSize: 16,
                  fontWeight: FontWeight.w700, letterSpacing: 0.3,
                )),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded,
                color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  void _showSnack(BuildContext ctx, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(
          isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
          color: Colors.white, size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(msg,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500)),
        ),
      ]),
      backgroundColor: isError ? _R.error : _R.primary,
      behavior:        SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    ));
  }
}

// ── Styled text field ─────────────────────────────────────────────────────────
class _StyledField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final bool isPassword;
  final TextInputType keyboard;
  final bool enabled;
  final void Function(String)? onChanged;

  const _StyledField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.isPassword = false,
    this.keyboard   = TextInputType.text,
    this.enabled    = true,
    this.onChanged,
  });

  @override
  State<_StyledField> createState() => _StyledFieldState();
}

class _StyledFieldState extends State<_StyledField> {
  bool _obscure = true;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _focused ? _R.primary : _R.divider,
            width: _focused ? 1.5 : 1,
          ),
          boxShadow: _focused
              ? [BoxShadow(
              color: _R.primary.withOpacity(0.12),
              blurRadius: 12, offset: const Offset(0, 4))]
              : [const BoxShadow(
              color: _R.shadow,
              blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: TextFormField(
          controller:    widget.controller,
          obscureText:   widget.isPassword && _obscure,
          keyboardType:  widget.keyboard,
          enabled:       widget.enabled,
          validator:     widget.validator,
          onChanged:     widget.onChanged,
          style: const TextStyle(
              fontSize: 14.5,
              color: _R.textDark,
              fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            labelText:  widget.label,
            labelStyle: TextStyle(
              color: _focused ? _R.primary : _R.textLight,
              fontSize: 13.5,
            ),
            prefixIcon: Icon(widget.icon,
                color: _focused ? _R.primary : _R.textLight, size: 20),
            suffixIcon: widget.isPassword
                ? IconButton(
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _R.textLight, size: 20,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            )
                : null,
            filled:    true,
            fillColor: Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _R.error, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }
}