import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/loading_widget.dart';

class RegisterScreen
    extends
        StatefulWidget {
  const RegisterScreen({
    super.key,
  });

  static const routeName = '/register';

  @override
  State<
    RegisterScreen
  >
  createState() => _RegisterScreenState();
}

class _RegisterScreenState
    extends
        State<
          RegisterScreen
        > {
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  final _authService = AuthService();
  final _apiService = ApiService();
  late final AnalyticsService _analyticsService = AnalyticsService(
    apiService: _apiService,
  );

  Future<
    void
  >
  _handleRegister() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      await _authService.registerWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _displayNameController.text.trim(),
      );
      final token = await _authService.getIdToken();
      await _apiService.loginWithFirebaseToken(
        token,
      );
      await _analyticsService.track(
        'register_email',
      );
      if (mounted) {
        Navigator.of(
          context,
        ).pop();
      }
    } catch (
      error
    ) {
      setState(
        () {
          _error = error.toString();
        },
      );
    } finally {
      if (mounted) {
        setState(
          () => _loading = false,
        );
      }
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_loading) {
      return const Scaffold(
        body: LoadingWidget(
          message: 'Kayıt oluşturuluyor...',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kayıt Ol',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(
          20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'Ad Soyad',
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-posta',
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Şifre',
              ),
            ),
            const SizedBox(
              height: 16,
            ),
            FilledButton(
              onPressed: _handleRegister,
              child: const Text(
                'Kayıt Ol',
              ),
            ),
            if (_error !=
                null) ...[
              const SizedBox(
                height: 12,
              ),
              Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
