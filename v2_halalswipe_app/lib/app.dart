import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/utils/app_colors.dart';
import 'core/utils/app_constants.dart';
import 'routes/app_pages.dart';
import 'core/services/socket_service.dart';
import 'features/home/controller/home_controller.dart';
import 'features/home/widgets/its_a_match_dialog.dart';
import 'features/messages/page/messages_page.dart';
import 'features/messages/widgets/incoming_call_dialog.dart';
import 'features/roadmap/controller/roadmap_controller.dart';
import 'features/roadmap/page/roadmap_journey_page.dart';
import 'features/roadmap/widgets/roadmap_start_request_dialog.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Global incoming call listener across entire app lifecycle
    SocketService().onIncomingCall = (data) {
      final context = appNavigatorKey.currentContext;
      if (context != null) {
        IncomingCallDialog.show(context, Map<String, dynamic>.from(data));
      }
    };

    SocketService().onNewMatch = (data) {
      final context = appNavigatorKey.currentContext;
      if (context != null && data is Map && data['partner'] is Map) {
        final partnerProfile = MatchProfile.fromJson(
          Map<String, dynamic>.from(data['partner']),
        );
        ItsAMatchDialog.show(
          context,
          profile: partnerProfile,
          onKeepSwiping: () {},
          onSendMessage: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const MessagesPage(showAppBar: true),
              ),
            );
          },
        );
      }
    };

    SocketService().onRoadmapStartRequested = (data) {
      final context = appNavigatorKey.currentContext;
      if (context != null && data is Map) {
        RoadmapStartRequestDialog.show(context, Map<String, dynamic>.from(data));
      }
    };

    SocketService().onRoadmapStartAccepted = (data) {
      final context = appNavigatorKey.currentContext;
      if (context != null && data is Map) {
        final matchId = data['matchId']?.toString() ?? '';
        final partnerName = data['acceptedByName']?.toString() ?? 'Your Match';
        final partnerPhoto = data['acceptedByPhoto']?.toString() ?? '';
        final partnerId = data['acceptedById']?.toString() ?? '';
        if (matchId.isEmpty) return;

        RoadmapController().activateSeriousConnection(
          connectionId: matchId,
          partnerId: partnerId,
          partnerName: partnerName,
          partnerPhoto: partnerPhoto,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$partnerName accepted! Nikah Roadmap is now active.'),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Open',
              textColor: Colors.white,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RoadmapJourneyPage(connectionId: matchId),
                  ),
                );
              },
            ),
          ),
        );
      }
    };

    SocketService().onRoadmapStartDeclined = (data) {
      final context = appNavigatorKey.currentContext;
      if (context != null && data is Map) {
        final partnerName = data['declinedByName']?.toString() ?? 'Your Match';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$partnerName prefers to chat a bit longer before starting the Nikah Roadmap.'),
            backgroundColor: const Color(0xFF8C1436),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    };

    SocketService().onRoadmapStageUpdated = (data) {
      if (data is Map) {
        final matchId = data['matchId']?.toString() ?? '';
        if (matchId.isNotEmpty) {
          RoadmapController().fetchRoadmapProgress(matchId);
        }
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.warmCream,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primaryBurgundy,
          onPrimary: AppColors.white,
          secondary: AppColors.rosePink,
          onSecondary: AppColors.white,
          error: AppColors.error,
          onError: AppColors.white,
          surface: AppColors.warmCream,
          onSurface: AppColors.darkText,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.light().textTheme.apply(
                bodyColor: AppColors.darkText,
                displayColor: AppColors.darkText,
              ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: AppColors.darkText),
        ),
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          ),
        ),
        dividerColor: AppColors.borderLight,
      ),
      initialRoute: AppPages.initial,
      routes: AppPages.routes,
      onGenerateRoute: AppPages.onGenerateRoute,
    );
  }
}
