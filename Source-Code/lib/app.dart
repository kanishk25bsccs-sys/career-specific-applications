import 'package:flutter/material.dart';

class CareerApplicationsApp extends StatelessWidget {
  const CareerApplicationsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3659A2),
    );
    final theme = ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Carrear Specific Applications',
      theme: theme,
      home: Scaffold(
        appBar: AppBar(title: const Text('Carrear Specific Applications')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.work_outline,
                  color: colorScheme.primary,
                  size: 64,
                ),
                const SizedBox(height: 20),
                Text(
                  'Your career journey starts here',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Welcome to your new Flutter application.',
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
