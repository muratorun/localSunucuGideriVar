import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';

class AdminScreen
    extends
        StatefulWidget {
  const AdminScreen({
    super.key,
    required this.apiService,
  });

  final ApiService apiService;

  @override
  State<
    AdminScreen
  >
  createState() => _AdminScreenState();
}

class _AdminScreenState
    extends
        State<
          AdminScreen
        > {
  List<
    Map<
      String,
      dynamic
    >
  >
  _reports = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<
    void
  >
  _loadReports() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final reports = await widget.apiService.getReports();
      setState(
        () => _reports = reports,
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

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_loading) {
      return const Scaffold(
        body: LoadingWidget(
          message: 'Raporlar yükleniyor...',
        ),
      );
    }
    if (_error !=
        null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Admin Paneli',
          ),
        ),
        body: ErrorStateWidget(
          message: _error!,
          onRetry: _loadReports,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Paneli',
        ),
      ),
      body: ListView.separated(
        itemCount: _reports.length,
        separatorBuilder:
            (
              _,
              __,
            ) => const Divider(
              height: 1,
            ),
        itemBuilder:
            (
              context,
              index,
            ) {
              final report = _reports[index];
              return ListTile(
                leading: const Icon(
                  Icons.report,
                ),
                title: Text(
                  'Ürün: ${report['product_id']}',
                ),
                subtitle: Text(
                  report['reason'] ??
                      '',
                ),
                trailing: Text(
                  report['created_at']?.toString() ??
                      '',
                ),
              );
            },
      ),
    );
  }
}
