import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../locale_provider.dart';

class _L {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
}

class LanguageSettingsScreen extends StatefulWidget {
  static const String routeName = "language_settings";
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  // Tracks the selection inside this screen before saving
  late String _selectedCode;

  final List<Map<String, String>> _languages = [
    {"code": "en", "flag": "🇺🇸", "label": "English", "native": "English"},
    {"code": "ar", "flag": "🇪🇬", "label": "Arabic",  "native": "العربية"},
  ];

  @override
  void initState() {
    super.initState();
    // Initialise selection from the currently active locale
    _selectedCode =
        context.read<LocaleProvider>().locale.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _L.surface,
      body: Column(
        children: [
          // ── Teal header ──────────────────────────────────────────────────
          Container(
            color: _L.primary,
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.language,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 26,
                        fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                const SizedBox(height: 6),
                Text(l10n.chooseLanguage,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.75), fontSize: 14)),
              ],
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // section label
                  Row(
                    children: [
                      Container(
                        width: 4, height: 18,
                        decoration: BoxDecoration(
                            color: _L.accent,
                            borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(width: 8),
                      Text(l10n.selectLanguage,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700,
                              color: _L.textDark)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // language cards
                  ..._languages.map((lang) => _buildLanguageCard(lang)),

                  const Spacer(),

                  // Save button
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _L.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(l10n.savePreference,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16,
                              fontWeight: FontWeight.w700, letterSpacing: 0.3)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final l10n     = AppLocalizations.of(context)!;
    final provider = context.read<LocaleProvider>();

    await provider.setLocale(Locale(_selectedCode));

    final selectedLabel = _languages
        .firstWhere((l) => l['code'] == _selectedCode)['label']!;

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.languageChanged(selectedLabel)),
        backgroundColor: _L.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildLanguageCard(Map<String, String> lang) {
    final isSelected = _selectedCode == lang["code"];
    return GestureDetector(
      onTap: () => setState(() => _selectedCode = lang["code"]!),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? _L.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? _L.primary : _L.divider,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(
              color: _L.primary.withOpacity(0.12),
              blurRadius: 12, offset: const Offset(0, 4))]
              : [const BoxShadow(
              color: _L.shadow, blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Text(lang["flag"]!, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lang["label"]!,
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: isSelected ? _L.primary : _L.textDark)),
                  const SizedBox(height: 2),
                  Text(lang["native"]!,
                      style: const TextStyle(
                          fontSize: 13, color: _L.textLight)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: isSelected ? _L.primary : _L.surface,
                shape: BoxShape.circle,
                border: Border.all(
                    color: isSelected ? _L.primary : _L.divider),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                  color: Colors.white, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}