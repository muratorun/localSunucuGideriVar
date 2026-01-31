import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/analytics_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';

class ProfileScreen
    extends
        StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.apiService,
    required this.authService,
    required this.analyticsService,
    required this.onAdminTap,
  });

  final ApiService apiService;
  final AuthService authService;
  final AnalyticsService analyticsService;
  final VoidCallback onAdminTap;

  @override
  State<
    ProfileScreen
  >
  createState() => _ProfileScreenState();
}

class _ProfileScreenState
    extends
        State<
          ProfileScreen
        > {
  UserModel? _user;
  bool _loading = true;
  String? _error;
  final _displayNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<
    void
  >
  _loadProfile() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final user = await widget.apiService.getCurrentUser();
      setState(
        () {
          _user = user;
          _displayNameController.text =
              user.displayName ??
              '';
        },
      );
    } catch (
      error
    ) {
      setState(
        () => _error = error.toString(),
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
  _updateProfile() async {
    final name = _displayNameController.text.trim();
    try {
      final updated = await widget.apiService.updateProfile(
        displayName: name,
      );
      setState(
        () => _user = updated,
      );
      await widget.analyticsService.track(
        'profile_update',
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(
            content: Text(
              'Profil güncellendi.',
            ),
          ),
        );
      }
    } catch (
      error
    ) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              error.toString(),
            ),
          ),
        );
      }
    }
  }

  Future<
    void
  >
  _signOut() async {
    await widget.authService.signOut();
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_loading) {
      return const LoadingWidget(
        message: 'Profil yükleniyor...',
      );
    }
    if (_error !=
        null) {
      return ErrorStateWidget(
        message: _error!,
        onRetry: _loadProfile,
      );
    }
    if (_user ==
        null) {
      return const ErrorStateWidget(
        message: 'Profil bulunamadı.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(
        16,
      ),
      children: [
        const SizedBox(
          height: 12,
        ),
        CircleAvatar(
          radius: 36,
          child: Text(
            _user!.displayName?.substring(
                  0,
                  1,
                ) ??
                'U',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        Text(
          _user!.email,
          textAlign: TextAlign.center,
        ),
        const SizedBox(
          height: 16,
        ),
        TextField(
          controller: _displayNameController,
          decoration: const InputDecoration(
            labelText: 'Ad Soyad',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        FilledButton(
          onPressed: _updateProfile,
          child: const Text(
            'Güncelle',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        OutlinedButton.icon(
          onPressed: widget.onAdminTap,
          icon: const Icon(
            Icons.admin_panel_settings,
          ),
          label: const Text(
            'Admin Paneli',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        TextButton(
          onPressed: _signOut,
          child: const Text(
            'Çıkış Yap',
          ),
        ),
      ],
    );
  }
}
