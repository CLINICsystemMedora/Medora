import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constant/app-color/app-color.dart';
import '../../../constant/images/app-images.dart';
import '../../../constant/dialog_utils.dart';
import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../di.dart';
import '../forget-password/forgetpassword.dart';
import '../register-screen/register-screen.dart';
import '../../main-screen/main-screen.dart';
import '../widget/text-field.dart';
import 'login-view-model.dart';

// ── Design tokens (consistent with app) ──────────────────────────────────────
class _L {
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
}
// ─────────────────────────────────────────────────────────────────────────────

class LoginScreen extends StatefulWidget {
  static String routeName = "login";
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final LoginViewModel viewModel = getIt<LoginViewModel>();

  // button press animation
  AnimationController? _pressCtrl;
  Animation<double> _pressAnim = const AlwaysStoppedAnimation(1.0);

  // fade-in on load
  AnimationController? _fadeCtrl;
  Animation<double> _fadeAnim = const AlwaysStoppedAnimation(1.0);

  @override
  void initState() {
    super.initState();

    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pressAnim =
        Tween<double>(begin: 1.0, end: 0.96).animate(_pressCtrl!);

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim =
        CurvedAnimation(parent: _fadeCtrl!, curve: Curves.easeOut);
    _fadeCtrl!.forward();
  }

  @override
  void dispose() {
    _pressCtrl?.dispose();
    _fadeCtrl?.dispose();
    viewModel.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginViewModel, BaseState>(
      bloc: viewModel,
      listener: (context, state) {
        if (state.state == BaseScreenState.loading) {
          showLoading(context);
        } else if (state.state == BaseScreenState.failuer) {
          hideLoading(context);
          showErrorDialog(context, state.errormassege ?? "Login failed");
        } else if (state.state == BaseScreenState.success) {
          hideLoading(context);
          Navigator.pushReplacementNamed(context, MainScreen.routeName);
        }
      },
      child: Scaffold(
        backgroundColor: _L.surface,
        body: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            child: Form(
              key: viewModel.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Curved header ──────────────────────────────────────
                  _buildHeader(),

                  // ── Form card ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Email
                        _AnimatedField(
                          delay: 0,
                          child: _LoginField(
                            controller: viewModel.emailController,
                            label: "Email Address",
                            hint: "Enter your email",
                            icon: Icons.mail_outline_rounded,
                            keyboard: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.isEmpty)
                                return "Email is required";
                              if (!v.contains("@"))
                                return "Invalid email format";
                              return null;
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Password
                        _AnimatedField(
                          delay: 100,
                          child: _LoginField(
                            controller: viewModel.passwordController,
                            label: "Password",
                            hint: "Enter your password",
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                            keyboard: TextInputType.visiblePassword,
                            validator: (v) {
                              if (v == null || v.length < 6)
                                return "Password must be at least 6 characters";
                              return null;
                            },
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Forgot password
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              ForgetPasswordScreen.routeName,
                            ),
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: _L.primary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Sign In button
                        _AnimatedField(
                          delay: 180,
                          child: GestureDetector(
                            onTapDown: (_) => _pressCtrl?.forward(),
                            onTapUp: (_) {
                              _pressCtrl?.reverse();
                              viewModel.login();
                            },
                            onTapCancel: () => _pressCtrl?.reverse(),
                            child: ScaleTransition(
                              scale: _pressAnim,
                              child: _buildSignInButton(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Divider with OR
                        _buildDivider(),

                        const SizedBox(height: 24),

                        // Google button
                        _AnimatedField(
                          delay: 260,
                          child: _buildGoogleButton(),
                        ),

                        const SizedBox(height: 32),

                        // Sign up link
                        _buildSignUpRow(context),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      decoration: const BoxDecoration(
        color: _L.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.health_and_safety_outlined,
                color: Colors.white, size: 30),
          ),
          const SizedBox(height: 20),
          const Text(
            "Welcome Back!",
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Sign in to manage your appointments.",
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }

  // ── Sign In button ─────────────────────────────────────────────────────────
  Widget _buildSignInButton() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: _L.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _L.primary.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          "Sign In",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  // ── Divider ────────────────────────────────────────────────────────────────
  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: _L.divider, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            "OR",
            style: TextStyle(
              color: _L.textLight,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const Expanded(child: Divider(color: _L.divider, thickness: 1)),
      ],
    );
  }

  // ── Google button ──────────────────────────────────────────────────────────
  Widget _buildGoogleButton() {
    return GestureDetector(
      onTap: viewModel.loginWithGoogle,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _L.divider, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _L.shadow,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(AppAssets.google, height: 22, width: 22),
            const SizedBox(width: 12),
            const Text(
              "Continue with Google",
              style: TextStyle(
                color: _L.textDark,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sign up row ────────────────────────────────────────────────────────────
  Widget _buildSignUpRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account? ",
          style: TextStyle(color: _L.textMid, fontSize: 13.5),
        ),
        GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, RegisterScreen.routeName),
          child: const Text(
            "Sign Up",
            style: TextStyle(
              color: _L.primary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Staggered field animation ──────────────────────────────────────────────
class _AnimatedField extends StatelessWidget {
  final int delay;
  final Widget child;
  const _AnimatedField({required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOut,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}

// ── Focus-aware login field ────────────────────────────────────────────────
class _LoginField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextInputType keyboard;
  final String? Function(String?) validator;

  const _LoginField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.validator,
    this.isPassword = false,
    this.keyboard = TextInputType.text,
  });

  @override
  State<_LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<_LoginField> {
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
            color: _focused ? const Color(0xFF0A6E6E) : const Color(0xFFE3ECEE),
            width: _focused ? 1.5 : 1,
          ),
          boxShadow: _focused
              ? [
                  BoxShadow(
                    color: const Color(0xFF0A6E6E).withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: const Color(0x14006060),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword && _obscure,
          keyboardType: widget.keyboard,
          validator: widget.validator,
          style: const TextStyle(
            fontSize: 14.5,
            color: Color(0xFF0D1F22),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            labelStyle: TextStyle(
              color: _focused
                  ? const Color(0xFF0A6E6E)
                  : const Color(0xFF8FA9B2),
              fontSize: 13.5,
            ),
            hintStyle: const TextStyle(
                color: Color(0xFF8FA9B2), fontSize: 14),
            prefixIcon: Icon(
              widget.icon,
              color: _focused
                  ? const Color(0xFF0A6E6E)
                  : const Color(0xFF8FA9B2),
              size: 20,
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF8FA9B2),
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscure = !_obscure),
                  )
                : null,
            filled: true,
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
              borderSide: const BorderSide(
                  color: Color(0xFFE53935), width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }
}