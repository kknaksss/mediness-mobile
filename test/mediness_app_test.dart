import 'package:flutter_test/flutter_test.dart';
import 'package:mediness_mobile/app/mediness_app.dart';
import 'package:mediness_mobile/core/app_environment.dart';

void main() {
  testWidgets('development launch surface identifies the app and environment', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MedinessApp(environment: AppEnvironment.development),
    );

    expect(find.text('Mediness Dev'), findsNWidgets(2));
    expect(find.text('Environment: development'), findsOneWidget);
  });

  testWidgets('production launch surface identifies the app and environment', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MedinessApp(environment: AppEnvironment.production),
    );

    expect(find.text('Mediness'), findsNWidgets(2));
    expect(find.text('Environment: production'), findsOneWidget);
  });
}
