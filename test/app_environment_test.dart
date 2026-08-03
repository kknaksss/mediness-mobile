import 'package:flutter_test/flutter_test.dart';
import 'package:mediness_mobile/core/app_environment.dart';

void main() {
  group('AppEnvironment.resolve', () {
    for (final environment in AppEnvironment.values) {
      test('maps matching ${environment.name} inputs', () {
        expect(
          AppEnvironment.resolve(
            platformFlavor: environment.name,
            compileTimeEnvironment: environment.name,
          ),
          environment,
        );
      });
    }

    test('rejects a missing platform flavor', () {
      expect(
        () => AppEnvironment.resolve(
          platformFlavor: null,
          compileTimeEnvironment: 'development',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Missing platform appFlavor'),
          ),
        ),
      );
    });

    test('rejects a missing APP_ENV', () {
      expect(
        () => AppEnvironment.resolve(
          platformFlavor: 'development',
          compileTimeEnvironment: '',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Missing APP_ENV'),
          ),
        ),
      );
    });

    test('rejects unknown input', () {
      expect(
        () => AppEnvironment.resolve(
          platformFlavor: 'staging',
          compileTimeEnvironment: 'staging',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Unknown platform appFlavor'),
          ),
        ),
      );
    });

    test('rejects mismatched inputs', () {
      expect(
        () => AppEnvironment.resolve(
          platformFlavor: 'production',
          compileTimeEnvironment: 'development',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Environment mismatch'),
          ),
        ),
      );
    });
  });
}
