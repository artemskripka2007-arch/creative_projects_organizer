import 'dart:ui' as ui;

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashReportingService {
  CrashReportingService._();
  static final CrashReportingService instance = CrashReportingService._();

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> initialize() async {
    if (!isSupported) return;
    // Для лабораторної дозволяємо надсилання тестових помилок і в debug.
    // Для production-проєкту політику збору слід переглянути.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };
    ui.PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Безпечна контрольована помилка для перевірки сторінки Crashlytics.
  Future<void> sendTestNonFatal() async {
    if (!isSupported) {
      throw StateError('Crashlytics не підтримується на цій платформі.');
    }
    await FirebaseCrashlytics.instance.recordError(
      StateError('Creative Space Lab 4: test non-fatal error'),
      StackTrace.current,
      reason: 'Контрольна перевірка інтеграції Crashlytics для ЛР №4',
      fatal: false,
    );
  }
}
