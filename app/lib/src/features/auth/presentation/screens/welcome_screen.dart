import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/src/core/config/router/app_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Spacer(),
            Text(
              'Collaborate on notes in real time.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Invite teammates, capture ideas, and stay aligned across every device.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.goNamed(AppRoute.signIn.name),
                child: const Text('Get started'),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => context.goNamed(AppRoute.registration.name),
                child: Text(
                  'Create an account',
                  style: TextStyle(color: scheme.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
