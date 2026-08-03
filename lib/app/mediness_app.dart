import 'package:flutter/material.dart';
import 'package:mediness_mobile/core/app_environment.dart';

class MedinessApp extends StatelessWidget {
  const MedinessApp({required this.environment, super.key});

  final AppEnvironment environment;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: environment.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1967D2)),
        useMaterial3: true,
      ),
      home: _LaunchSurface(environment: environment),
    );
  }
}

class _LaunchSurface extends StatelessWidget {
  const _LaunchSurface({required this.environment});

  final AppEnvironment environment;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(environment.appName)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.health_and_safety_outlined, size: 64),
            const SizedBox(height: 16),
            Text(
              environment.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text('Environment: ${environment.label}'),
          ],
        ),
      ),
    );
  }
}
