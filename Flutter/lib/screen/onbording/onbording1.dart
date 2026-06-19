import 'package:appointment2/screen/auth/login-screen/login-screen.dart';
import 'package:appointment2/screen/onbording/widget/onbrding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:appointment2/constant/app-color/app-color.dart';
import 'package:appointment2/constant/images/app-images.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  static String routeName = "onboarding";
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // ── Moved into build() so l10n is accessible ─────────────────────────────
  List<Map<String, String>> _pages(AppLocalizations l10n) => [
    {
      "image": AppAssets.onb1,
      "title": l10n.onbTitle1,
      "desc":  l10n.onbDesc1,
    },
    {
      "image": AppAssets.onb2,
      "title": l10n.onbTitle2,
      "desc":  l10n.onbDesc2,
    },
    {
      "image": AppAssets.onb3,
      "title": l10n.onbTitle3,
      "desc":  l10n.onbDesc3,
    },
  ];

  Future<void> _completeOnBoarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n  = AppLocalizations.of(context)!;
    final pages = _pages(l10n);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return OnboardingContent(
                    image:       page["image"]!,
                    title:       page["title"]!,
                    description: page["desc"]!,
                    onNext: () async {
                      if (_currentPage < pages.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      } else {
                        await _completeOnBoarding();
                        if (!mounted) return;
                        Navigator.pushReplacementNamed(
                            context, LoginScreen.routeName);
                      }
                    },
                  );
                },
              ),
            ),

            // ── Dot indicator ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 10,
                  width: _currentPage == index ? 24 : 10,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColor.black
                        : AppColor.gray1,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}