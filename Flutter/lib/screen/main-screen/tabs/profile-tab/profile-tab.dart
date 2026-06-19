import 'package:appointment2/screen/main-screen/favorites/favorites-screen.dart';
import 'package:appointment2/screen/auth/login-screen/login-screen.dart';
import 'package:appointment2/screen/main-screen/tabs/profile-tab/profile_cubit.dart';
import 'package:appointment2/screen/main-screen/tabs/profile-tab/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../../../di.dart';
import '../../edit_profile/edit_profile_screen.dart';
import '../../help_support_screen/help_support_screen.dart';
import '../../language_settings_screen/language_settings_screen.dart';
import '../../notification-screen/notificationscreen.dart';
import '../../terms_conditions_screen/terms_conditions_screen.dart';

class _P {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
  static const danger       = Color(0xFFE53935);
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..getProfile(),
      child: Scaffold(
        backgroundColor: _P.surface,
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(
                child: CircularProgressIndicator(color: _P.primary),
              );
            }
            if (state is ProfileError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: _P.textLight, size: 48),
                    const SizedBox(height: 12),
                    Text(state.message,
                        style: const TextStyle(color: _P.textMid)),
                  ],
                ),
              );
            }
            if (state is ProfileSuccess) {
              return _ProfileBody(user: state.profile);
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  final dynamic user;
  const _ProfileBody({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CustomScrollView(
      slivers: [
        // ── Collapsible header ────────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 240,
          pinned: true,
          backgroundColor: _P.primary,
          automaticallyImplyLeading: false,
          title: Text(
            l10n.myProfile,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: _buildProfileHeader(context),
          ),
        ),

        // ── Content ───────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Account section
                _sectionLabel(l10n.profileAccount),
                const SizedBox(height: 10),
                _buildMenuCard(context, [
                  _MenuEntry(
                    icon: Icons.person_outline_rounded,
                    label: l10n.editProfile,
                    iconBg: _P.primaryLight,
                    iconColor: _P.primary,
                    onTap: () => Navigator.pushNamed(
                        context, EditProfileScreen.routeName),
                  ),
                  _MenuEntry(
                    icon: Icons.favorite_border_rounded,
                    label: l10n.favourites,
                    iconBg: const Color(0xFFFFE4EE),
                    iconColor: Colors.pink,
                    onTap: () => Navigator.pushNamed(
                        context, FavoriteScreen.routeName),
                  ),
                  _MenuEntry(
                    icon: Icons.notifications_none_rounded,
                    label: l10n.notifications,
                    iconBg: const Color(0xFFFFF3E4),
                    iconColor: Colors.orange,
                    onTap: () => Navigator.pushNamed(
                        context, NotificationScreen.routeName),
                  ),
                ]),

                const SizedBox(height: 20),

                // Preferences section
                _sectionLabel(l10n.profilePreferences),
                const SizedBox(height: 10),
                _buildMenuCard(context, [
                  _MenuEntry(
                    icon: Icons.language_rounded,
                    label: l10n.languageSettings,
                    iconBg: const Color(0xFFE4E8FF),
                    iconColor: const Color(0xFF5C6BC0),
                    onTap: () => Navigator.pushNamed(
                        context, LanguageSettingsScreen.routeName),
                  ),
                  _MenuEntry(
                    icon: Icons.help_outline_rounded,
                    label: l10n.helpSupport,
                    iconBg: const Color(0xFFE4F4E6),
                    iconColor: Colors.green,
                    onTap: () => Navigator.pushNamed(
                        context, HelpSupportScreen.routeName),
                  ),
                  _MenuEntry(
                    icon: Icons.description_outlined,
                    label: l10n.termsConditions,
                    iconBg: const Color(0xFFF0E4FF),
                    iconColor: const Color(0xFF9C27B0),
                    onTap: () => Navigator.pushNamed(
                        context, TermsConditionsScreen.routeName),
                  ),
                ]),

                const SizedBox(height: 20),

                _buildLogoutButton(context, l10n),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _P.primary,
        borderRadius: BorderRadius.only(
          bottomLeft:  Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Stack(
            children: [
              Container(
                width: 96, height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.4), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16, offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: ClipOval(
                  child: (user.photoUrl != null &&
                      (user.photoUrl as String).isNotEmpty)
                      ? Image.network(
                    user.photoUrl as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: _P.primaryLight,
                      child: const Icon(Icons.person_rounded,
                          size: 48, color: _P.primary),
                    ),
                  )
                      : Container(
                    color: _P.primaryLight,
                    child: const Icon(Icons.person_rounded,
                        size: 48, color: _P.primary),
                  ),
                ),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(
                      context, EditProfileScreen.routeName),
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: _P.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.edit_rounded,
                        color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user.name ?? "User",
            style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.w800,
              color: Colors.white, letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          if (user.phoneNumber != null &&
              (user.phoneNumber as String).isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone_outlined,
                    size: 13, color: Colors.white.withOpacity(0.7)),
                const SizedBox(width: 4),
                Text(
                  user.phoneNumber as String,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 4, height: 16,
          decoration: BoxDecoration(
              color: _P.accent, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(
              fontSize: 13.5, fontWeight: FontWeight.w700,
              color: _P.textDark, letterSpacing: 0.2,
            )),
      ],
    );
  }

  Widget _buildMenuCard(BuildContext context, List<_MenuEntry> entries) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: _P.shadow, blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        children: List.generate(entries.length, (i) {
          final e      = entries[i];
          final isLast = i == entries.length - 1;
          return Column(
            children: [
              _buildMenuTile(e),
              if (!isLast)
                const Divider(
                    height: 1, indent: 60, endIndent: 16,
                    color: _P.divider),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildMenuTile(_MenuEntry entry) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: entry.onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: entry.iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(entry.icon, color: entry.iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(entry.label,
                    style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w600,
                      color: _P.textDark,
                    )),
              ),
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: _P.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.arrow_forward_ios_rounded,
                    size: 13, color: _P.textLight),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () => _showLogoutSheet(context, l10n),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _P.danger.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: _P.danger, size: 20),
            const SizedBox(width: 10),
            Text(l10n.logOut,
                style: const TextStyle(
                  color: _P.danger, fontSize: 15,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }

  void _showLogoutSheet(BuildContext ctx, AppLocalizations l10n) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: _P.divider,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            Container(
              width: 64, height: 64,
              decoration: const BoxDecoration(
                  color: Color(0xFFFFF0F0), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded,
                  color: _P.danger, size: 30),
            ),
            const SizedBox(height: 16),
            Text(l10n.logOutTitle,
                style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800,
                  color: _P.textDark,
                )),
            const SizedBox(height: 8),
            Text(l10n.logOutConfirm,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _P.textMid, fontSize: 14, height: 1.5,
                )),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: _P.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(l10n.cancel,
                            style: const TextStyle(
                              color: _P.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            )),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(ctx);
                      final sharedPref = SharedPreference();
                      await sharedPref.removeToken();
                      Navigator.pushAndRemoveUntil(
                        ctx,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                            (route) => false,
                      );
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: _P.danger,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: _P.danger.withOpacity(0.35),
                            blurRadius: 12, offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(l10n.yesLogout,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            )),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuEntry {
  final IconData icon;
  final String label;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback? onTap;

  const _MenuEntry({
    required this.icon,
    required this.label,
    required this.iconBg,
    required this.iconColor,
    this.onTap,
  });
}