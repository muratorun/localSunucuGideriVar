import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/ads_service.dart';
import 'services/analytics_service.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';

Future<
  void
>
main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Firebase'i başlat (eğer başlatılmamışsa)
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (
    e
  ) {
    debugPrint(
      'Firebase initialization error: $e',
    );
  }

  await AdsService.instance.initialize();
  runApp(
    const GideriVarApp(),
  );
}

class GideriVarApp
    extends
        StatelessWidget {
  const GideriVarApp({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GideriVar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
        useMaterial3: true,
      ),
      routes: {
        LoginScreen.routeName:
            (
              _,
            ) => const LoginScreen(),
        RegisterScreen.routeName:
            (
              _,
            ) => const RegisterScreen(),
      },
      home: const _AuthGate(),
    );
  }
}

class _AuthGate
    extends
        StatefulWidget {
  const _AuthGate();

  @override
  State<
    _AuthGate
  >
  createState() => _AuthGateState();
}

class _AuthGateState
    extends
        State<
          _AuthGate
        > {
  late final AuthService _authService;
  late final ApiService _apiService;
  late final AnalyticsService _analyticsService;
  late final StorageService _storageService;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
    _apiService = ApiService();
    _analyticsService = AnalyticsService(
      apiService: _apiService,
    );
    _storageService = StorageService(
      apiService: _apiService,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return StreamBuilder<
      User?
    >(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder:
          (
            context,
            snapshot,
          ) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (snapshot.data ==
                null) {
              return LoginScreen(
                authService: _authService,
                apiService: _apiService,
                analyticsService: _analyticsService,
              );
            }
            return HomeScreen(
              authService: _authService,
              apiService: _apiService,
              analyticsService: _analyticsService,
              storageService: _storageService,
            );
          },
    );
  }
}
