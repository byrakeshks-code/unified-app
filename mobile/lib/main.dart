import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'core/device/device_bootstrap.dart';
import 'core/storage/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  try {
    await SystemChannels.platform.invokeMethod<void>('SystemChrome.setPreferredRefreshRate', 120);
  } catch (_) {}

  await LocalStore.instance.init();

  unawaited(
    DeviceBootstrap(LocalStore.instance).ensureRegistered().catchError(
          (_) => (uuid: '', token: ''),
        ),
  );

  const dsn = String.fromEnvironment('SENTRY_DSN');
  await SentryFlutter.init(
    (o) {
      o.dsn = dsn;
      o.tracesSampleRate = dsn.isEmpty ? 0.0 : 0.2;
      o.debug = false;
    },
    appRunner: () => runApp(const ProviderScope(child: UnifiedMediaApp())),
  );
}
