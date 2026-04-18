import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';
import 'data/providers/app_state.dart';

import 'dart:async';

void main() {
  // Capture Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print('!!! FLUTTER FRAMEWORK ERROR: ${details.exception}');
    print('Stack Trace: ${details.stack}');
  };

  runZonedGuarded(() {
    runApp(
      ChangeNotifierProvider(
        create: (_) => AppState()..init(),
        child: const PawtechApp(),
      ),
    );
  }, (error, stack) {
    print('!!! CRITICAL ASYNC ERROR: $error');
    print('Stack Trace: $stack');
  });
}

class PawtechApp extends StatefulWidget {
  const PawtechApp({super.key});

  @override
  State<PawtechApp> createState() => _PawtechAppState();
}

class _PawtechAppState extends State<PawtechApp> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cache the heavy background image used across auth screens
    precacheImage(const AssetImage('img/pexels-rinoadamo-34958235.jpg'), context);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pawtech - Bảo Tồn Động Vật',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
