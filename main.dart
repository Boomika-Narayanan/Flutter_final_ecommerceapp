import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zmkmnlpziwtrciriqdbs.supabase.co',
    anonKey: 'sb_publishable_iYKYCB2vcOEk9FKF-p2aOA_OIi0rQW4',
  );

  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://c206b1973ad2d032073e2f0936039d9b@o4510968193351680.ingest.de.sentry.io/4510968218058832';
    },
    appRunner: () => runApp(
      const ProviderScope(child: MyApp()),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
