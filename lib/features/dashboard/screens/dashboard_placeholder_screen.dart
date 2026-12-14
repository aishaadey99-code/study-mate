import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/authentication_service.dart';
import '../../../shared/widgets/responsive_layout.dart';

class DashboardPlaceholderScreen extends StatefulWidget {
  const DashboardPlaceholderScreen({
    required this.authenticationService,
    required this.user,
    super.key,
  });

  final AuthenticationService authenticationService;
  final User user;

  @override
  State<DashboardPlaceholderScreen> createState() =>
      _DashboardPlaceholderScreenState();
}

class _DashboardPlaceholderScreenState
    extends State<DashboardPlaceholderScreen> {
  bool _isSigningOut = false;
  String? _errorMessage;

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
      _errorMessage = null;
    });

    try {
      await widget.authenticationService.signOut();
    } on Object {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not sign out. Please try again.';
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user.displayName?.trim();
    final greeting = (name == null || name.isEmpty)
        ? 'Welcome'
        : 'Welcome, $name';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Mate'),
        actions: [
          TextButton.icon(
            onPressed: _isSigningOut ? null : _signOut,
            icon: _isSigningOut
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
          const SizedBox(width: AppSpacing.small),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.large),
          child: ResponsiveLayout(
            maxWidth: 880,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      'Your study planner dashboard will be built in a later phase.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.medium),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
