import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_verification_code/flutter_verification_code.dart';

import '../../../constant/app-color/app-color.dart';
import '../../../constant/widget/custombutton.dart';
import '../../../constant/dialog_utils.dart';
import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../di.dart';
import '../widget/logo.dart';
import 'create-new-password.dart';
import 'verify_code_viewmodel.dart';

class VerifyCodeScreen extends StatefulWidget {
  static const routeName = "verify_code";
  const VerifyCodeScreen({super.key});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final VerifyCodeViewModel viewModel = getIt();

  String _code = '';
  String otp   = "";
  late String emailArg;

  // ── Timer state ──────────────────────────────────────────────
  static const int _resendCooldown = 120; // seconds (2 minutes)
  Timer?  _timer;
  int     _secondsLeft   = _resendCooldown;
  bool    _canResend     = false;           // resend hidden until timer ends

  @override
  void initState() {
    super.initState();
    _startTimer(); // start immediately when screen opens
  }

  void _startTimer() {
    setState(() {
      _secondsLeft = _resendCooldown;
      _canResend   = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _secondsLeft = 0;
          _canResend   = true;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _timerLabel {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  // ─────────────────────────────────────────────────────────────

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    emailArg        = args is String ? args : '';
    viewModel.email = emailArg;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<VerifyCodeViewModel, BaseState>(
      bloc: viewModel,
      listener: (context, state) {
        if (state.state == BaseScreenState.loading) {
          showLoading(context);
        } else if (state.state == BaseScreenState.failuer) {
          hideLoading(context);
          showErrorDialog(
              context, state.errormassege ?? l10n.verificationFailed);
        } else if (state.state == BaseScreenState.success) {
          hideLoading(context);
          Navigator.pushNamed(
            context,
            ResetPasswordScreen.routeName,
            arguments: {
              "email": viewModel.email,
              "otp":   viewModel.code,
            },
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: true,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Logo(
                  titel:    l10n.verifyCode,
                  subtitel: l10n.verifyCodeSubtitle,
                ),
                const SizedBox(height: 24),

                VerificationCode(
                  textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black),
                  keyboardType:   TextInputType.number,
                  underlineColor: Colors.transparent,
                  length:         6,
                  cursorColor:    AppColor.black,
                  margin:         const EdgeInsets.symmetric(horizontal: 2),
                  fullBorder:     true,
                  itemSize:       42,
                  onCompleted: (String value) {
                    setState(() => _code = value);
                    viewModel.code = value;
                    otp = value;
                  },
                  onEditing: (bool value) {
                    if (!value) FocusScope.of(context).unfocus();
                  },
                ),
                const SizedBox(height: 30),

                BlocBuilder<VerifyCodeViewModel, BaseState>(
                  bloc: viewModel,
                  builder: (context, state) {
                    final loading = state.state == BaseScreenState.loading;
                    return CustomButton(
                      onTap: loading
                          ? null
                          : () {
                        if (_code.length == 6) {
                          viewModel.verifyCode();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                Text(l10n.pleaseEnter6Digits)),
                          );
                        }
                      },
                      color:     AppColor.black,
                      textColor: Colors.white,
                      text: loading ? l10n.verifying : l10n.verifyCode,
                    );
                  },
                ),
                const SizedBox(height: 16),

                // ── Resend / countdown area ───────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: _canResend
                  // ── Resend button (timer finished) ──────
                      ? TextButton(
                    key: const ValueKey('resend'),
                    onPressed: () {
                      viewModel.resendCode();
                      _startTimer(); // restart the 2-minute timer
                    },
                    child: Text(
                      l10n.resend,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                  // ── Countdown display (timer running) ───
                      : Padding(
                    key: const ValueKey('timer'),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Resend code in $_timerLabel',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // ─────────────────────────────────────────────
              ],
            ),
          ),
        ),
      ),
    );
  }
}