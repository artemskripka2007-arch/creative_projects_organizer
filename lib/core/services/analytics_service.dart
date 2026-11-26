import 'package:firebase_analytics/firebase_analytics.dart';

/// Події лабораторної роботи №4.
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logSignUp() => _analytics.logSignUp(signUpMethod: 'password');
  Future<void> logLogin() => _analytics.logLogin(loginMethod: 'password');
  Future<void> logScreen(String screenName) =>
      _analytics.logScreenView(screenName: screenName);

  Future<void> logTab(String tabName) => _analytics.logEvent(
        name: 'creative_tab_opened',
        parameters: {'tab_name': tabName},
      );

  Future<void> logProfileUpdated() => _analytics.logEvent(
        name: 'creative_profile_updated',
      );
}
