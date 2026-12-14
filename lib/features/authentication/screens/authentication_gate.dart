import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/authentication_service.dart';
import 'login_screen.dart';
import 'registration_screen.dart';
import '../../dashboard/screens/dashboard_placeholder_screen.dart';
import '../../welcome/screens/welcome_screen.dart';

class AuthenticationGate extends StatelessWidget {
  const AuthenticationGate({required this.authenticationService, super.key});

  final AuthenticationService authenticationService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authenticationService.authStateChanges,
      initialData: authenticationService.currentUser,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _AuthenticationErrorScreen();
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user != null) {
          return DashboardPlaceholderScreen(
            authenticationService: authenticationService,
            user: user,
          );
        }

        return WelcomeScreen(
          onLogin: () => _openLogin(context),
          onRegister: () => _openRegistration(context),
        );
      },
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          authenticationService: authenticationService,
          onRegister: () => _replaceWithRegistration(context),
        ),
      ),
    );
  }

  void _openRegistration(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RegistrationScreen(
          authenticationService: authenticationService,
          onLogin: () => _replaceWithLogin(context),
        ),
      ),
    );
  }

  void _replaceWithLogin(BuildContext context) {
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          authenticationService: authenticationService,
          onRegister: () => _replaceWithRegistration(context),
        ),
      ),
    );
  }

  void _replaceWithRegistration(BuildContext context) {
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => RegistrationScreen(
          authenticationService: authenticationService,
          onLogin: () => _replaceWithLogin(context),
        ),
      ),
    );
  }
}

class _AuthenticationErrorScreen extends StatelessWidget {
  const _AuthenticationErrorScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'We could not check your sign-in status. Please restart the app '
            'or check your connection.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
