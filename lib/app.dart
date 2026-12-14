import 'package:flutter/material.dart';

import 'core/services/authentication_service.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/screens/authentication_gate.dart';

class StudyMateApp extends StatelessWidget {
  const StudyMateApp({required this.authenticationService, super.key});

  final AuthenticationService authenticationService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Mate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AuthenticationGate(authenticationService: authenticationService),
    );
  }
}
