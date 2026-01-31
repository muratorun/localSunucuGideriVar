import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/loading_widget.dart';

class LoginScreen
    extends
        StatefulWidget {
  const LoginScreen({
    super.key,
    this.authService,
    this.apiService,
    this.analyticsService,
  });

  static const routeName = '/login';

  final AuthService? authService;
  final ApiService? apiService;
  final AnalyticsService? analyticsService;

  @override
  State<
    LoginScreen
  >
  createState() => _LoginScreenState();
}

class _LoginScreenState
    extends
        State<
          LoginScreen
        > {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  AuthService get _authService =>
      widget.authService ??
      AuthService();
  ApiService get _apiService =>
      widget.apiService ??
      ApiService();
  AnalyticsService get _analyticsService =>
      widget.analyticsService ??
      AnalyticsService(
        apiService: _apiService,
      );

  Future<
    void
  >
  _handleEmailLogin() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      await _authService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      final token = await _authService.getIdToken();
      await _apiService.loginWithFirebaseToken(
        token,
      );
      await _analyticsService.track(
        'login_email',
      );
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

  Future<
    void
  >
  _handleGoogleLogin() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      await _authService.signInWithGoogle();
      final token = await _authService.getIdToken();
      await _apiService.loginWithFirebaseToken(
        token,
      );
      await _analyticsService.track(
        'login_google',
      );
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

  Future<
    void
  >
  _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(
        () {
          _error = 'Şifre sıfırlama için e-posta girin.';
        },
      );
      return;
    }
    await _authService.sendPasswordReset(
      email,
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Şifre sıfırlama e-postası gönderildi.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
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
          message: 'Giriş yapılıyor...',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Giriş Yap',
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
              onPressed: _handleEmailLogin,
              child: const Text(
                'Giriş Yap',
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            OutlinedButton.icon(
              onPressed: _handleGoogleLogin,
              icon: const Icon(
                Icons.login,
              ),
              label: const Text(
                'Google ile giriş',
              ),
            ),
            TextButton(
              onPressed: _resetPassword,
              child: const Text(
                'Şifremi unuttum',
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(
                    context,
                  ).pushNamed(
                    '/register',
                  ),
              child: const Text(
                'Hesabın yok mu? Kayıt ol',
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
