import 'package:flutter/material.dart';
import '../features/auth/login/page/login_page.dart';
import '../features/auth/signup/page/signup_page.dart';
import '../features/azura/page/azura_advisor_page.dart';
import '../features/home/controller/home_controller.dart';
import '../features/home/page/filter_page.dart';
import '../features/home/page/home_page.dart';
import '../features/messages/page/messages_page.dart';
import '../features/onboarding/page/onboarding_page.dart';
import '../features/profile/page/my_profile_page.dart';
import '../features/profile_detail/page/profile_detail_page.dart';
import '../features/profile_setup/page/profile_setup_page.dart';
import '../features/roadmap/page/roadmap_journey_page.dart';
import '../features/splash/page/splash_page.dart';
import '../features/ummah/page/ummah_page.dart';
import '../features/verification_gatekeeper/page/under_review_page.dart';
import '../features/welcome/page/welcome_page.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.splash;

  static Map<String, WidgetBuilder> get routes => {
        AppRoutes.splash: (context) => const SplashPage(),
        AppRoutes.welcome: (context) => const WelcomePage(),
        AppRoutes.onboarding: (context) => const OnboardingPage(),
        AppRoutes.login: (context) => const LoginPage(),
        AppRoutes.signup: (context) => const SignupPage(),
        AppRoutes.profileSetup: (context) => const ProfileSetupPage(),
        AppRoutes.underReview: (context) => const UnderReviewPage(),
        AppRoutes.home: (context) => const HomePage(),
        AppRoutes.messages: (context) => const MessagesPage(showAppBar: true),
        AppRoutes.filter: (context) => const FilterPage(),
        AppRoutes.ummah: (context) => const UmmahPage(showAppBar: true),
        AppRoutes.profile: (context) => const MyProfilePage(),
        AppRoutes.azura: (context) => const AzuraAdvisorPage(showAppBar: true),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == AppRoutes.profileDetail && settings.arguments is MatchProfile) {
      return MaterialPageRoute(
        builder: (context) => ProfileDetailPage(profile: settings.arguments as MatchProfile),
        settings: settings,
      );
    }

    if (settings.name == AppRoutes.roadmap) {
      final connectionId = (settings.arguments is String) ? settings.arguments as String : '1';
      return MaterialPageRoute(
        builder: (context) => RoadmapJourneyPage(connectionId: connectionId),
        settings: settings,
      );
    }

    final builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(
        builder: builder,
        settings: settings,
      );
    }
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        body: Center(
          child: Text('No route defined for ${settings.name}'),
        ),
      ),
    );
  }
}
