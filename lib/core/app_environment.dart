enum AppEnvironment {
  development(appName: 'Mediness Dev'),
  production(appName: 'Mediness');

  const AppEnvironment({required this.appName});

  final String appName;

  String get label => name;

  static AppEnvironment resolve({
    required String? platformFlavor,
    required String compileTimeEnvironment,
  }) {
    final flavor = _parse(platformFlavor, source: 'platform appFlavor');
    final buildEnvironment = _parse(compileTimeEnvironment, source: 'APP_ENV');

    if (flavor != buildEnvironment) {
      throw StateError(
        'Environment mismatch: platform appFlavor is ${flavor.name}, '
        'but APP_ENV is ${buildEnvironment.name}.',
      );
    }

    return flavor;
  }

  static AppEnvironment _parse(String? value, {required String source}) {
    if (value == null || value.isEmpty) {
      throw StateError('Missing $source. Expected development or production.');
    }

    return switch (value) {
      'development' => AppEnvironment.development,
      'production' => AppEnvironment.production,
      _ => throw StateError(
        'Unknown $source "$value". Expected development or production.',
      ),
    };
  }
}
