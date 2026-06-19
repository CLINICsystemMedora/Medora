import 'package:appointment2/screen/auth/login-screen/login-screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../constant/app-color/app-color.dart';
import '../../../constant/widget/custombutton.dart';
import '../../../constant/dialog_utils.dart';
import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../di.dart';
import '../widget/logo.dart';
import '../widget/text-field.dart';
import 'reset_password_viewmodel.dart';

class ResetPasswordScreen extends StatelessWidget {
  static const routeName = "reset_password";
  final ResetPasswordViewModel viewModel = getIt();

  ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final args = ModalRoute.of(context)!.settings.arguments
    as Map<String, dynamic>;

    viewModel.email = args["email"];
    viewModel.otp   = args["otp"];

    return BlocListener<ResetPasswordViewModel, BaseState>(
      bloc: viewModel,
      listener: (context, state) async {
        if (state.state == BaseScreenState.loading) {
          showLoading(context);
        } else if (state.state == BaseScreenState.failuer) {
          hideLoading(context);
          showErrorDialog(
              context, state.errormassege ?? l10n.resetFailed);
        } else if (state.state == BaseScreenState.success) {
          hideLoading(context);
          Navigator.pushNamed(context, LoginScreen.routeName);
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
          child: Form(
            key: viewModel.formKey,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Logo(
                    titel:    l10n.createNewPassword,
                    subtitel: l10n.createNewPasswordSubtitle,
                  ),
                  const SizedBox(height: 16),

                  // ── New password ───────────────────────────────────────
                  CustomTextFormField(
                    controller: viewModel.passController,
                    hintText:   l10n.enterPasswordHint,
                    labelText:  l10n.password,
                    type:       TextInputType.visiblePassword,
                    iconData:   Icons.lock_outline,
                    isPassword: true,
                    validator: (text) {
                      if (text == null || text.trim().isEmpty)
                        return l10n.pleaseEnterPassword;
                      if (text.length < 8)
                        return l10n.passwordMin8;
                      if (!RegExp(r'[A-Z]').hasMatch(text))
                        return l10n.passwordNeedsUppercase;
                      if (!RegExp(r'[0-9]').hasMatch(text))
                        return l10n.passwordNeedsNumber;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // ── Confirm password ───────────────────────────────────
                  CustomTextFormField(
                    controller: viewModel.confirmController,
                    hintText:   l10n.confirmPasswordHint,
                    labelText:  l10n.confirmPassword,
                    type:       TextInputType.visiblePassword,
                    iconData:   Icons.lock_outline,
                    isPassword: true,
                    validator: (text) {
                      if (text == null || text.trim().isEmpty)
                        return l10n.pleaseConfirmPassword;
                      if (text != viewModel.passController.text)
                        return l10n.passwordsNoMatch;
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),

                  BlocBuilder<ResetPasswordViewModel, BaseState>(
                    bloc: viewModel,
                    builder: (context, state) {
                      final loading =
                          state.state == BaseScreenState.loading;
                      return CustomButton(
                        onTap: loading
                            ? null
                            : () {
                          if (viewModel.formKey.currentState!
                              .validate()) {
                            viewModel.resetPassword();
                          }
                        },
                        color:     AppColor.black,
                        textColor: Colors.white,
                        text: loading
                            ? l10n.resetting
                            : l10n.resetPassword,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}