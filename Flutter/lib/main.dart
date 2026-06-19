import 'package:appointment2/screen/main-screen/edit_profile/edit_profile_screen.dart';
import 'package:appointment2/screen/main-screen/favorites/favorites-screen.dart';
import 'package:appointment2/screen/main-screen/health_tracker_screen/health_tracker_screen.dart';
import 'package:appointment2/screen/main-screen/help_support_screen/help_support_screen.dart';
import 'package:appointment2/screen/main-screen/language_settings_screen/language_settings_screen.dart';
import 'package:appointment2/screen/main-screen/notification-screen/notificationscreen.dart';
import 'package:appointment2/screen/main-screen/appointment_qr_screen/appointment_qr_screen.dart';
import 'package:appointment2/screen/main-screen/prescription/prescription_detail_screen.dart';
import 'package:appointment2/screen/main-screen/prescription/prescription_list_screen.dart';
import 'package:appointment2/screen/main-screen/search-screen/doctor_details_screen/bookappointmentscreen/bookappointmentscreen.dart';
import 'package:appointment2/screen/main-screen/search-screen/doctor_details_screen/doctor_details_screen.dart';
import 'package:appointment2/screen/main-screen/terms_conditions_screen/terms_conditions_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/notification_service/notification_service.dart';
import 'di.dart';
import 'locale_provider.dart';
import 'data/auth-repo/auth-repo.dart';
import 'firebase_options.dart';
import 'screen/auth/login-screen/login-screen.dart';
import 'screen/auth/register-screen/register-screen.dart';
import 'screen/auth/register-screen/register-view-model.dart';
import 'screen/auth/register-screen/register-screen2.dart';
import 'screen/auth/forget-password/create-new-password.dart';
import 'screen/auth/forget-password/forgetpassword.dart';
import 'screen/auth/forget-password/verify_code.dart';
import 'screen/main-screen/main-screen.dart';
import 'screen/onbording/onbording1.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");


  // ── 1. Firebase ───────────────────────────────────────────────────────────
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── 2. Push notifications ─────────────────────────────────────────────────
  await NotificationService().initialize();

  // ── 3. Status bar ─────────────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // ── 4. DI ─────────────────────────────────────────────────────────────────
  configureDependencies();

  // ── 5. Locale ─────────────────────────────────────────────────────────────
  final localeProvider = LocaleProvider();
  await localeProvider.loadSavedLocale();

  runApp(
    ChangeNotifierProvider.value(
      value: localeProvider,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<Widget> _getInitialScreen() async {
    final prefs          = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool('onboarding_done') ?? false;
    if (!seenOnboarding) return const OnboardingScreen();

    final authRepo = getIt<AuthRepo>();
    final token    = await authRepo.getToken();
    if (token != null && token.isNotEmpty) return const MainScreen();

    return const LoginScreen();
  }

  @override
  Widget build(BuildContext context) {
    // ── Listen to locale changes ───────────────────────────────────────────
    final locale = context.watch<LocaleProvider>().locale;

    return MultiBlocProvider(
      providers: [
        BlocProvider<RegisterFillViewModel>(
          create: (_) => getIt<RegisterFillViewModel>(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        // ── Localization ────────────────────────────────────────────────────
        locale: locale,
        supportedLocales: const [
          Locale('en'),
          Locale('ar'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        theme: ThemeData(
          primaryColor:            const Color(0xFF0A6E6E),
          scaffoldBackgroundColor: const Color(0xFFF7FAFA),
          colorScheme: ColorScheme.fromSeed(
            seedColor:  const Color(0xFF0A6E6E),
            primary:    const Color(0xFF0A6E6E),
            secondary:  const Color(0xFF00C2B2),
            surface:    const Color(0xFFF7FAFA),
            background: const Color(0xFFF7FAFA),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0A6E6E),
            foregroundColor: Colors.white,
            elevation:       0,
            centerTitle:     true,
            titleTextStyle:  TextStyle(
                fontSize:   17,
                fontWeight: FontWeight.w700,
                color:      Colors.white),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A6E6E),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              minimumSize: const Size(double.infinity, 54),
              textStyle: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          useMaterial3: true,
        ),

        home: FutureBuilder<Widget>(
          future: _getInitialScreen(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _SplashLoader();
            }
            return snapshot.data ?? const LoginScreen();
          },
        ),

        routes: {
          LoginScreen.routeName:            (_) => const LoginScreen(),
          RegisterScreen.routeName:         (_) => const RegisterScreen(),
          FillProfileScreen.routeName:      (_) => const FillProfileScreen(),
          MainScreen.routeName:             (_) => const MainScreen(),
          ResetPasswordScreen.routeName:    (_) => ResetPasswordScreen(),
          ForgetPasswordScreen.routeName:   (_) => ForgetPasswordScreen(),
          TermsConditionsScreen.routeName:  (_) => const TermsConditionsScreen(),
          HelpSupportScreen.routeName:      (_) => const HelpSupportScreen(),
          VerifyCodeScreen.routeName:       (_) => const VerifyCodeScreen(),
          FavoriteScreen.routeName:         (_) => const FavoriteScreen(),
          LanguageSettingsScreen.routeName: (_) => const LanguageSettingsScreen(),
          BookAppointmentScreen.routeName:  (_) => const BookAppointmentScreen(),
          NotificationScreen.routeName:     (_) => const NotificationScreen(),
          EditProfileScreen.routeName:      (_) => const EditProfileScreen(),
          UserPrescriptionsScreen.routeName: (context) {
            final doctorId =
            ModalRoute.of(context)!.settings.arguments as String;

            return UserPrescriptionsScreen(
              doctorId: doctorId,
            );
          },          HealthTrackerScreen.routeName:    (_) => const HealthTrackerScreen(),

          DoctorDetailsScreen.routeName: (context) {
            final doctorId =
            ModalRoute.of(context)!.settings.arguments as String;
            return DoctorDetailsScreen(doctorId: doctorId);
          },

          AppointmentQrScreen.routeName: (context) {
            final args = ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>;
            return AppointmentQrScreen(
              doctorid:(args['doctorId']  ?? '').toString(),
              bookingId:  (args['bookingId']  ?? '').toString(),
              doctorName: (args['doctorName'] ?? '').toString(),
              specialty:  (args['specialty']  ?? '').toString(),
              date:       (args['date']       ?? '').toString(),
              time:       (args['time']       ?? '').toString(),
            );
          },


        },
      ),
    );
  }
}

class _SplashLoader extends StatelessWidget {
  const _SplashLoader();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A6E6E),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.health_and_safety_outlined,
                color: Colors.white, size: 64),
            SizedBox(height: 24),
            SizedBox(
              width: 28, height: 28,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}