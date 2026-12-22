class ApiEndpoints {
  ApiEndpoints._();

  // Base API Configuration
  // For local testing: flutter run --dart-define=API_BASE_URL=http://localhost:4002/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.ebadzmn.live/api/v1',
  );

  // Timeout configurations
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  // Authentication
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh-token';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyResetOtp = '/auth/verify-reset-otp';
  static const String resetPassword = '/auth/reset-password';

  // Profile Onboarding & Setup
  static const String profile = '/profile';
  static const String basicInfo = '/profile/basic-info';
  static const String lifestyle = '/profile/lifestyle';
  static const String deen = '/profile/deen';
  static const String intentions = '/profile/intentions';
  static const String dealbreakers = '/profile/dealbreakers';
  static const String verifyProfile = '/profile/verify';
  static const String submitVerification = '/profile/verification/submit';
  static const String verificationStatus = '/profile/verification/status';
  static const String privacy = '/profile/privacy';
  static const String completeSetup = '/profile/complete-setup';

  // Matching & Discovery
  static const String feed = '/matching/feed';
  static const String swipe = '/matching/swipe';
  static const String readinessQuestions = '/readiness/questions';
  static const String readinessStatus = '/readiness/status';
  static const String readinessSubmit = '/readiness/submit';
  static const String readinessIntentStatement = '/readiness/intent-statement';
  static const String dailyMatches = '/matching/daily';
  static String matchInsights(String targetUserId) => '/matching/insights/$targetUserId';
  static const String matches = '/matching/matches';
  static const String likesReceived = '/matching/likes-received';
  static const String unmatch = '/matching/unmatch';

  // Chat
  static const String chat = '/chat';

  // Calls & RTC
  static const String callsToken = '/calls/token';

  // Media
  static const String uploadMedia = '/media/upload';

  // Ummah Community & Resources
  static const String ummahPosts = '/ummah/posts';
  static const String ummahResources = '/ummah/resources';

  // Safety & Moderation
  static const String safetyReport = '/safety/report';
  static const String safetyBlock = '/safety/block';
  static const String safetyBlocked = '/safety/blocked';

  // Nikah Roadmap Endpoints
  static String roadmap(String matchId) => '/roadmap/$matchId';
  static String roadmapRequestStart(String matchId) => '/roadmap/$matchId/request-start';
  static String roadmapRespondStart(String matchId) => '/roadmap/$matchId/respond-start';
  static String roadmapApprove(String matchId) => '/roadmap/$matchId/approve';
  static String roadmapTopicToggle(String matchId) =>
      '/roadmap/$matchId/topic-toggle';
  static String roadmapReflection(String matchId) =>
      '/roadmap/$matchId/reflection';
  static String roadmapPause(String matchId) => '/roadmap/$matchId/pause';
  static String roadmapRecalculate(String matchId) =>
      '/roadmap/$matchId/recalculate-compatibility';
  static String roadmapCompatibility(String matchId) => '/roadmap/$matchId/compatibility';
  static String roadmapTopicQuestions(String matchId, String topic) =>
      '/roadmap/$matchId/topics/$topic/questions';
  static String roadmapTopicAnswers(String matchId, String topic) =>
      '/roadmap/$matchId/topics/$topic/answers';
  static String roadmapNikahTaskToggle(String matchId) =>
      '/roadmap/$matchId/nikah-task-toggle';
  static const String roadmapBarakahSchedule = '/roadmap/barakah-room/schedule';
  static String roadmapBarakahToken(String meetingId) =>
      '/roadmap/barakah-room/token/$meetingId';
  static String roadmapBarakahCancel(String meetingId) =>
      '/roadmap/barakah-room/$meetingId/cancel';

  // Azura AI Pre-marital Advisor Endpoints
  static const String azuraAsk = '/azura/ask';
  static const String azuraSettings = '/azura/settings';
  static const String azuraSessions = '/azura/sessions';
  static String azuraSession(String sessionId) => '/azura/sessions/$sessionId';
}
