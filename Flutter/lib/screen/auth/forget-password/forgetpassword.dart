import 'package:appointment2/screen/auth/forget-password/verify_code.dart';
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
import 'forget_password_viewmodel.dart';

class ForgetPasswordScreen extends StatelessWidget {
  static const routeName = "forget_password";
  final ForgetPasswordViewModel viewModel = getIt();

  ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<ForgetPasswordViewModel, BaseState>(
      bloc: viewModel,
      listener: (context, state) async {
        if (state.state == BaseScreenState.loading) {
          showLoading(context);
        } else if (state.state == BaseScreenState.failuer) {
          hideLoading(context);
          showErrorDialog(
              context, state.errormassege ?? l10n.sendCodeFailed);
        } else if (state.state == BaseScreenState.success) {
          hideLoading(context);
          Navigator.pushNamed(
            context,
            VerifyCodeScreen.routeName,
            arguments: viewModel.emailController.text.trim(),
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
          child: Form(
            key: viewModel.formKey,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Logo(
                    titel:    l10n.forgetPassword,
                    subtitel: l10n.forgetPasswordSubtitle,
                  ),
                ),

                // ── Email field ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CustomTextFormField(
                    controller: viewModel.emailController,
                    hintText:  l10n.enterEmailHint,
                    labelText: l10n.emailAddress,
                    type:      TextInputType.emailAddress,
                    iconData:  Icons.email,
                    validator: (text) {
                      if (text == null || text.trim().isEmpty)
                        return l10n.pleaseEnterEmail;
                      final valid = RegExp(
                          r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                          .hasMatch(text);
                      if (!valid) return l10n.emailInvalid;
                      return null;
                    },
                  ),
                ),

                // ── Send code button ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: BlocBuilder<ForgetPasswordViewModel, BaseState>(
                    bloc: viewModel,
                    builder: (context, state) {
                      final isLoading =
                          state.state == BaseScreenState.loading;
                      return CustomButton(
                        onTap: isLoading
                            ? null
                            : () {
                          if (viewModel.formKey.currentState!
                              .validate()) {
                            viewModel.sendCode();
                          }
                        },
                        color:     AppColor.black,
                        textColor: Colors.white,
                        text: isLoading ? l10n.loading : l10n.sendCode,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}