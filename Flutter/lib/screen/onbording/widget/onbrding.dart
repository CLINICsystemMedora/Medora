import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:appointment2/constant/app-color/app-color.dart';
import 'package:appointment2/constant/text-styel/text-styell.dart';
import 'package:appointment2/constant/widget/custombutton.dart';

class OnboardingContent extends StatelessWidget {
  final String image;
  final String title;
  final String description;
  final VoidCallback onNext;

  const OnboardingContent({
    super.key,
    required this.image,
    required this.title,
    required this.description,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Image.asset(image),
        const SizedBox(height: 20),

        Center(
          child: Text(
            title,
            style: TextStyles.bold13.copyWith(
              color: AppColor.gray,
              fontSize: 22,
            ),
          ),
        ),

        const SizedBox(height: 10),

        Center(
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyles.regular16.copyWith(
              color: AppColor.gray1,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),

        const Spacer(),

        CustomButton(
          onTap: onNext,
          text: l10n.next,         // ← was "Next"
          textColor: Colors.white,
          color: AppColor.black,
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}