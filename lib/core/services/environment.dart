import 'package:flutter/services.dart';

class Environment {
  static String get name => appFlavor ?? 'prod';

  static bool get isDev => name == 'dev';

  static String get appName => isDev ? 'Creative Space DEV' : 'Creative Space';
}
