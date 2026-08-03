import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mediness_mobile/app/mediness_app.dart';
import 'package:mediness_mobile/core/app_environment.dart';

void main() {
  final environment = AppEnvironment.resolve(
    platformFlavor: appFlavor,
    compileTimeEnvironment: const String.fromEnvironment('APP_ENV'),
  );

  runApp(MedinessApp(environment: environment));
}
