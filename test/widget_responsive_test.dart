import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mothermind/agents/safety_agent.dart';
import 'package:mothermind/core/constants/assessment_instruments.dart';
import 'package:mothermind/core/theme/app_theme.dart';
import 'package:mothermind/models/user_profile.dart';
import 'package:mothermind/screens/activities/activities_hub_screen.dart';
import 'package:mothermind/screens/assessment/assessment_runner_screen.dart';
import 'package:mothermind/screens/auth/auth_screen.dart';
import 'package:mothermind/screens/emergency/emergency_support_screen.dart';
import 'package:mothermind/screens/shell/main_shell_screen.dart';
import 'package:mothermind/screens/welcome/welcome_screen.dart';
import 'package:mothermind/services/auth_service.dart';
import 'package:mothermind/services/connectivity_service.dart';
import 'package:mothermind/services/firestore_service.dart';
import 'package:mothermind/state/app_state.dart';
import 'package:provider/provider.dart';

AppState _createSyntheticState() {
  final now = DateTime.now();
  final state = AppState(
    authService: AuthService(),
    firestoreService: FirestoreService(),
    connectivityService: ConnectivityService(),
  );
  state.currentUid = 'synthetic_user';
  state.currentDisplayName = 'Meera';
  state.profile = UserProfile(
    uid: 'synthetic_user',
    fullName: 'Meera Nair',
    age: 30,
    deliveryDate: now.subtract(const Duration(days: 25)),
    preferredLanguage: 'English',
    physicalRecoveryStatus: PhysicalRecoveryStatus.lightMobility,
    emotionalBaseline: 'Steady',
    familySupportLevel: FamilySupportLevel.strong,
    consentAccepted: true,
    consentTimestamp: now,
    createdAt: now,
    updatedAt: now,
  );
  return state;
}

Widget _wrapWithSize(Widget child, Size size, {AppState? state}) {
  final appState = state ?? _createSyntheticState();
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: child,
      ),
    ),
  );
}

void main() {
  const screenSizes = <String, Size>{
    'Small Mobile Portrait': Size(360, 740),
    'Large Mobile Portrait': Size(412, 915),
    'Mobile Landscape': Size(800, 360),
    'Tablet Portrait': Size(768, 1024),
    'Tablet Landscape': Size(1280, 800),
  };

  testWidgets('Welcome page displays only Get Started and hides Sign In/Sign Up',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithSize(const WelcomeScreen(), const Size(390, 844)),
    );
    await tester.pumpAndSettle();

    expect(find.text('MOTHERMIND'), findsOneWidget);
    expect(find.text('Supporting Mothers. Strengthening Minds.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
    expect(find.text('Sign Up'), findsNothing);
  });

  testWidgets('Auth screen offers Continue with Google, no email/password, and offline Emergency',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithSize(const AuthScreen(), const Size(390, 844)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Open Emergency Assistance'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Emergency Support screen shows 14416, 112, and disclaimer on (!) tap',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithSize(const EmergencySupportScreen(), const Size(390, 844)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('14416'), findsWidgets);
    expect(find.textContaining('112'), findsWidgets);
    // Disclaimer text stays hidden until (!) icon is tapped.
    expect(find.textContaining('NOT a medical device'), findsNothing);

    await tester.ensureVisible(find.byIcon(Icons.error_outline_rounded));
    await tester.tap(find.byIcon(Icons.error_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('NOT a medical device'), findsOneWidget);
  });

  for (final entry in screenSizes.entries) {
    testWidgets('Responsive layout renders without overflow on ${entry.key}',
        (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrapWithSize(const MainShellScreen(), entry.value),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Assessment'), findsOneWidget);
      expect(find.text('Activities'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Assessment runner shows one question at a time with progress',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithSize(
        const AssessmentRunnerScreen(type: AssessmentType.dailyMood),
        const Size(412, 915),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 4'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets(
      'Activities hub renders cleanly with moderate assessment and no consultation activity',
      (tester) async {
    final state = _createSyntheticState();
    final record = state.assessmentAgent.evaluate(
      id: 'test_asmt_mod',
      userId: state.profile!.uid,
      type: AssessmentType.stress,
      responses: const {'pss_1': 2, 'pss_2': 2, 'pss_3': 2, 'pss_4': 2},
      safetyAgent: state.safetyAgent,
    );
    final rec = state.recommendationAgent.generate(
      recommendationId: 'test_rec_mod',
      profile: state.profile!,
      latestAssessment: record,
      safetyDecision: SafetyDecision.clear,
    );
    state.assessments = [record];
    state.recommendations = [rec.record];

    await tester.pumpWidget(
      _wrapWithSize(
        const ActivitiesHubScreen(),
        const Size(320, 640),
        state: state,
      ),
    );
    await tester.pumpAndSettle();

    final titleFinder = find.text('Tailored For Your Latest Reflection');
    expect(titleFinder, findsOneWidget);
    // Ensure title spans full card width cleanly (not vertical 1-letter wrapping).
    final titleSize = tester.getSize(titleFinder);
    expect(titleSize.width, greaterThan(200));
    expect(titleSize.height, lessThan(90));
    expect(find.text('Prepare for a Healthcare Consultation'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
