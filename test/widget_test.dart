// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_mate/app.dart';
import 'package:study_mate/core/services/authentication_service.dart';
import 'package:study_mate/features/authentication/screens/login_screen.dart';
import 'package:study_mate/features/authentication/screens/registration_screen.dart';

void main() {
  testWidgets('shows the Study Mate welcome screen', (tester) async {
    await tester.pumpWidget(
      StudyMateApp(authenticationService: FakeAuthenticationService()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Study Mate'), findsOneWidget);
    expect(find.text('A calmer way to\nplan your studies.'), findsOneWidget);
    expect(find.text('Plan with intention'), findsOneWidget);
  });

  testWidgets('welcome screen adapts to a narrow viewport', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      StudyMateApp(authenticationService: FakeAuthenticationService()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Study Mate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration validates required fields before submitting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RegistrationScreen(
          authenticationService: FakeAuthenticationService(),
          onLogin: () {},
        ),
      ),
    );

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('login validates email and password before submitting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authenticationService: FakeAuthenticationService(),
          onRegister: () {},
        ),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });
}

class FakeAuthenticationService implements AuthenticationService {
  @override
  Stream<User?> get authStateChanges => Stream<User?>.value(null);

  @override
  User? get currentUser => null;

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}
