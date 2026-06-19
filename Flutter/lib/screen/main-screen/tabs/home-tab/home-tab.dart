import 'package:appointment2/constant/images/app-images.dart';
import 'package:appointment2/screen/main-screen/search-screen/search-screen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../di.dart';
import '../../health_tracker_screen/health_tracker_screen.dart';
import '../../notification-screen/notificationscreen.dart';
import '../../notification-screen/notificationviewmodel.dart';
import '../../notification-screen/notification_state.dart';


// ── Design tokens ─────────────────────────────────────────────────────────────
class _AppColors {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const cardBg       = Colors.white;
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
}
// ─────────────────────────────────────────────────────────────────────────────

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with SingleTickerProviderStateMixin {
  int _currentBanner = 0;
  AnimationController? _fadeCtrl;
  Animation<double> _fadeAnim = const AlwaysStoppedAnimation(1.0);

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl!, curve: Curves.easeOut);
    _fadeCtrl!.forward();
  }

  @override
  void dispose() {
    _fadeCtrl?.dispose();
    super.dispose();
  }

  // ── Banner data ─────────────────────────────────────────────────────────────
  List<Map<String, String>> _bannerData(AppLocalizations l10n) => [
    {
      'asset':    AppAssets.Banner,
      'title':    l10n.bannerTitle1,
      'subtitle': l10n.bannerSubtitle1,
    },
    {
      'asset':    AppAssets.b1,
      'title':    l10n.bannerTitle2,
      'subtitle': l10n.bannerSubtitle2,
    },
    {
      'asset':    AppAssets.b2,
      'title':    l10n.bannerTitle3,
      'subtitle': l10n.bannerSubtitle3,
    },
    {
      'asset':    AppAssets.b3,
      'title':    l10n.bannerTitle4,
      'subtitle': l10n.bannerSubtitle4,
    },
  ];

  List<Widget> _buildBanners(List<Map<String, String>> data) =>
      data.map((d) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(d['asset']!, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      _AppColors.primary.withOpacity(0.82),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 20, top: 18, right: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d['title']!,
                      style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800,
                        color: Colors.white, height: 1.3, letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      d['subtitle']!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withOpacity(0.88),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList();

  // ── Category data ────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _categories(AppLocalizations l10n) => [
    {'icon': AppAssets.dentistry,  'label': l10n.dentistry,  'color': const Color(0xFFFFE4EE)},
    {'icon': AppAssets.cardiology, 'label': l10n.cardiology, 'color': const Color(0xFFE4F9EF)},
    {'icon': AppAssets.pulmono,    'label': l10n.pulmono,    'color': const Color(0xFFFFF3E4)},
    {'icon': AppAssets.general,    'label': l10n.general,    'color': const Color(0xFFF0E4FF)},
    {'icon': AppAssets.neurology,  'label': l10n.neurology,  'color': const Color(0xFFE4F4E6)},
    {'icon': AppAssets.gastro,     'label': l10n.gastro,     'color': const Color(0xFFE4E8FF)},
    {'icon': AppAssets.laborato,   'label': l10n.lab,        'color': const Color(0xFFFFE4E4)},
    {'icon': AppAssets.vaccinat,   'label': l10n.vaccine,    'color': const Color(0xFFE4F7F6)},
  ];

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n       = AppLocalizations.of(context)!;
    final bannerData = _bannerData(l10n);
    final banners    = _buildBanners(bannerData);
    final categories = _categories(l10n);

    return Scaffold(
      backgroundColor: _AppColors.surface,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context, l10n),
              const SizedBox(height: 18),
              _buildSearchBar(l10n),
              const SizedBox(height: 20),
              _buildCarousel(banners),
              const SizedBox(height: 10),
              _buildDotsIndicator(banners.length),
              const SizedBox(height: 26),
              _buildSectionHeader(
                context,
                title: l10n.categories,
                onSeeAll: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AllDoctorsScreen()),
                ),
              ),
              const SizedBox(height: 14),
              _buildCategoryGrid(context, categories),
              const SizedBox(height: 24),
              _buildHealthTrackerCard(context, l10n),
              const SizedBox(height: 26),
              _buildSectionHeader(context, title: l10n.myClinicCenters),
              const SizedBox(height: 14),
              _buildClinicCard(context, l10n),
            ],
          ),
        ),
      ),
    );
  }

  // ── Widgets ──────────────────────────────────────────────────────────────────

  Widget _buildTopBar(BuildContext context, AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.goodMorning,
              style: const TextStyle(
                fontSize: 12.5, color: _AppColors.textMid,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.location_on_rounded,
                    color: _AppColors.accent, size: 16),
                const SizedBox(width: 4),
                Text(
                  l10n.location,
                  style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: _AppColors.textDark,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    color: _AppColors.textMid, size: 18),
              ],
            ),
          ],
        ),

        // ── Notification bell wired to BLoC ───────────────────────────────
        BlocProvider(
          create: (_) => NotificationViewModel(getIt())..loadNotifications(),
          child: BlocBuilder<NotificationViewModel, NotificationState>(
            builder: (context, state) {
              final hasUnread = state is NotificationSuccess &&
                  state.notifications.any((n) => !(n.isRead ?? true));

              return GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, NotificationScreen.routeName)
                        .then((_) => context
                        .read<NotificationViewModel>()
                        .loadNotifications()),
                child: Container(
                  width: 44, height: 44,
                  decoration: const BoxDecoration(
                    color: _AppColors.cardBg,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _AppColors.shadow,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      )
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.notifications_none_rounded,
                          color: _AppColors.textDark, size: 22),
                      if (hasUnread)
                        Positioned(
                          top: 9, right: 10,
                          child: Container(
                            width: 8, height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: _AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: _AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: TextField(
        style: const TextStyle(fontSize: 14, color: _AppColors.textDark),
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          hintStyle: const TextStyle(color: _AppColors.textLight, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: _AppColors.textLight),
          suffixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
          ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCarousel(List<Widget> banners) {
    return CarouselSlider(
      items: banners,
      options: CarouselOptions(
        height: 165,
        autoPlay: true,
        viewportFraction: 1.0,
        enlargeCenterPage: false,
        enableInfiniteScroll: true,
        autoPlayCurve: Curves.easeInOut,
        autoPlayAnimationDuration: const Duration(milliseconds: 600),
        onPageChanged: (index, _) =>
            setState(() => _currentBanner = index),
      ),
    );
  }

  Widget _buildDotsIndicator(int count) {
    return Center(
      child: AnimatedSmoothIndicator(
        activeIndex: _currentBanner,
        count: count,
        effect: const ExpandingDotsEffect(
          dotHeight: 7, dotWidth: 7, spacing: 5,
          activeDotColor: _AppColors.primary,
          dotColor: _AppColors.divider,
          expansionFactor: 3,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, {
        required String title,
        VoidCallback? onSeeAll,
      }) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: _AppColors.textDark,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                l10n.seeAll,
                style: const TextStyle(
                  color: _AppColors.primary,
                  fontSize: 12.5, fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryGrid(
      BuildContext context, List<Map<String, dynamic>> categories) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, childAspectRatio: 0.82,
        crossAxisSpacing: 10, mainAxisSpacing: 12,
      ),
      itemBuilder: (_, i) {
        final c = categories[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  AllDoctorsScreen(initialCategory: c['label'] as String),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 58, height: 58,
                decoration: BoxDecoration(
                  color: c['color'] as Color,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: (c['color'] as Color).withOpacity(0.5),
                      blurRadius: 8, offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(c['icon'] as String, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                c['label'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5, color: _AppColors.textMid,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Clinic card ──────────────────────────────────────────────────────────────
  Widget _buildClinicCard(BuildContext context, AppLocalizations l10n) {
    const locationUrl =
        "https://www.google.com/maps/search/?api=1&query=30.0444,31.2357";

    Future<void> openMaps() async {
      final uri = Uri.parse(locationUrl);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: _AppColors.shadow, blurRadius: 14, offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.asset(
              AppAssets.test1,
              height: 160, width: double.infinity, fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: _AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.local_hospital_rounded,
                      color: _AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.myClinic,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: _AppColors.textDark)),
                    const SizedBox(height: 2),
                    Text(l10n.cairoEgypt,
                        style: const TextStyle(
                            fontSize: 12, color: _AppColors.textLight)),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                      SizedBox(width: 3),
                      Text('4.8',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700,
                              color: Color(0xFF8B6914))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(
              height: 1, color: _AppColors.divider, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: SizedBox(
              width: double.infinity, height: 48,
              child: ElevatedButton.icon(
                onPressed: openMaps,
                icon: const Icon(Icons.directions_rounded,
                    size: 20, color: Colors.white),
                label: Text(
                  l10n.getDirections,
                  style: const TextStyle(
                    fontSize: 14.5, fontWeight: FontWeight.w700,
                    color: Colors.white, letterSpacing: 0.4,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  shadowColor: _AppColors.primary.withOpacity(0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Health tracker card ──────────────────────────────────────────────────────
  Widget _buildHealthTrackerCard(BuildContext context, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HealthTrackerScreen()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0A6E6E), Color(0xFF00C2B2)],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.teal.withOpacity(0.25),
              blurRadius: 12, offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.favorite_rounded,
                  color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.healthTracker,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(l10n.healthTrackerSubtitle,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13, height: 1.4)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}