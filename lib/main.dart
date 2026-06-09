import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/quran_audio.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  // Catch synchronous and async errors so silent crashes don't leave the
  // screen frozen. In debug, errors still go to the console.
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      if (kReleaseMode) {
        // In release, swallow framework errors that would otherwise crash to
        // a red screen — best we can do without a crash-reporting backend.
        debugPrint('FlutterError: ${details.exceptionAsString()}');
      }
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('PlatformDispatcher error: $error\n$stack');
      return true;
    };

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    final state = AppState();
    try {
      await state.load();
    } catch (e, st) {
      // Boot must not fail if shared_prefs is corrupt — proceed with defaults.
      debugPrint('AppState.load failed: $e\n$st');
    }

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>.value(value: state),
          ChangeNotifierProvider<AudioController>(create: (_) => AudioController()),
        ],
        child: const JuzAmmaApp(),
      ),
    );
  }, (error, stack) {
    debugPrint('Unhandled zone error: $error\n$stack');
  });
}

class JuzAmmaApp extends StatelessWidget {
  const JuzAmmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hafalan Juz Amma',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _Root(),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

enum _Stage { splash, onboarding, shell }

class _RootState extends State<_Root> {
  _Stage _stage = _Stage.splash;

  void _afterSplash() {
    if (!mounted) return;
    final state = context.read<AppState>();
    setState(() {
      _stage = state.onboarded ? _Stage.shell : _Stage.onboarding;
    });
  }

  void _afterOnboarding() {
    setState(() => _stage = _Stage.shell);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_stage) {
      _Stage.splash => SplashScreen(onDone: _afterSplash),
      _Stage.onboarding => OnboardingScreen(onDone: _afterOnboarding),
      _Stage.shell => const AppShell(),
    };
  }
}
