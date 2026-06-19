import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class _H {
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

class HelpSupportScreen extends StatelessWidget {
  static const String routeName = "help_support";
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _H.surface,
      body: Column(
        children: [
          Container(
            color: _H.primary,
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
                Text(l10n.helpAndSupport,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 26,
                        fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                const SizedBox(height: 6),
                Text(l10n.helpSubtitle,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 14)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _ContactCard(
                        icon: Icons.mail_outline_rounded,
                        label: l10n.helpEmailUs,
                        value: "medoramedora.gmail.com",
                        color: _H.primaryLight, iconColor: _H.primary,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _ContactCard(
                        icon: Icons.phone_outlined,
                        label: l10n.helpCallUs,
                        value: "+20 11142473862",
                        color: const Color(0xFFE4F9EF),
                        iconColor: Colors.green,
                      )),
                    ],
                  ),

                  const SizedBox(height: 28),

                  _sectionLabel(l10n.faqTitle),
                  const SizedBox(height: 14),

                  _FaqCard(
                    question: l10n.faq1Question,
                    answer:   l10n.faq1Answer,
                  ),
                  _FaqCard(
                    question: l10n.faq2Question,
                    answer:   l10n.faq2Answer,
                  ),
                  _FaqCard(
                    question: l10n.faq3Question,
                    answer:   l10n.faq3Answer,
                  ),
                  _FaqCard(
                    question: l10n.faq4Question,
                    answer:   l10n.faq4Answer,
                  ),

                  const SizedBox(height: 28),

                  _sectionLabel(l10n.stillNeedHelp),
                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _H.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _H.primary.withOpacity(0.2)),
                    ),
                    child: Column(children: [
                      Container(
                        width: 56, height: 56,
                        decoration: const BoxDecoration(
                            color: _H.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.support_agent_rounded,
                            color: Colors.white, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(l10n.liveChatSupport,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700,
                              color: _H.textDark)),
                      const SizedBox(height: 6),
                      Text(l10n.liveChatSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13.5, color: _H.textMid,
                              height: 1.5)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity, height: 46,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _H.primary, elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(l10n.startChat,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14.5,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Row(children: [
      Container(width: 4, height: 18,
          decoration: BoxDecoration(
              color: _H.accent, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w700, color: _H.textDark)),
    ]);
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color, iconColor;
  const _ContactCard({
    required this.icon, required this.label, required this.value,
    required this.color, required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: _H.shadow, blurRadius: 8, offset: Offset(0, 3))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(
            fontSize: 12, color: _H.textLight, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(
            fontSize: 12.5, color: _H.textDark, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _FaqCard extends StatefulWidget {
  final String question, answer;
  const _FaqCard({required this.question, required this.answer});

  @override
  State<_FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<_FaqCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _ctrl;
  late Animation<double> _rotate;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _rotate = Tween(begin: 0.0, end: 0.5).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _expanded = !_expanded);
        _expanded ? _ctrl.forward() : _ctrl.reverse();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: _expanded ? _H.primary.withOpacity(0.3) : _H.divider),
          boxShadow: const [
            BoxShadow(color: _H.shadow, blurRadius: 8, offset: Offset(0, 3))
          ],
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                    color: _expanded ? _H.primaryLight : _H.surface,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.help_outline_rounded,
                    color: _expanded ? _H.primary : _H.textLight, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(widget.question,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600,
                      color: _expanded ? _H.primary : _H.textDark))),
              RotationTransition(
                turns: _rotate,
                child: Icon(Icons.keyboard_arrow_down_rounded,
                    color: _expanded ? _H.primary : _H.textLight),
              ),
            ]),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: _H.divider,
                indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Text(widget.answer,
                  style: const TextStyle(
                      fontSize: 13.5, color: _H.textMid, height: 1.6)),
            ),
          ],
        ]),
      ),
    );
  }
}