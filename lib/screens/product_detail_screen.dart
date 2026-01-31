import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/analytics_service.dart';
import '../services/api_service.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';

class ProductDetailScreen
    extends
        StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.apiService,
    required this.analyticsService,
    required this.initialFavorite,
    required this.onFavoriteChanged,
  });

  final int productId;
  final ApiService apiService;
  final AnalyticsService analyticsService;
  final bool initialFavorite;
  final ValueChanged<
    bool
  >
  onFavoriteChanged;

  @override
  State<
    ProductDetailScreen
  >
  createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState
    extends
        State<
          ProductDetailScreen
        > {
  ProductModel? _product;
  bool _loading = true;
  String? _error;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialFavorite;
    _loadProduct();
  }

  Future<
    void
  >
  _loadProduct() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final product = await widget.apiService.getProduct(
        widget.productId,
      );
      setState(
        () => _product = product,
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
  _toggleFavorite() async {
    setState(
      () => _isFavorite = !_isFavorite,
    );
    try {
      if (_isFavorite) {
        await widget.apiService.addFavorite(
          widget.productId,
        );
      } else {
        await widget.apiService.removeFavorite(
          widget.productId,
        );
      }
      widget.onFavoriteChanged(
        _isFavorite,
      );
    } catch (
      _
    ) {
      setState(
        () => _isFavorite = !_isFavorite,
      );
    }
  }

  Future<
    void
  >
  _report() async {
    final controller = TextEditingController();
    final reason =
        await showDialog<
          String
        >(
          context: context,
          builder:
              (
                context,
              ) => AlertDialog(
                title: const Text(
                  'Raporla',
                ),
                content: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Sebep girin',
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                    ),
                    child: const Text(
                      'İptal',
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      controller.text.trim(),
                    ),
                    child: const Text(
                      'Gönder',
                    ),
                  ),
                ],
              ),
        );
    if (reason ==
            null ||
        reason.isEmpty) {
      return;
    }
    await widget.apiService.reportProduct(
      productId: widget.productId,
      reason: reason,
    );
    await widget.analyticsService.track(
      'report_product',
      payload: {
        'product_id': widget.productId,
      },
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Raporunuz alındı.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_loading) {
      return const Scaffold(
        body: LoadingWidget(
          message: 'Ürün yükleniyor...',
        ),
      );
    }
    if (_error !=
        null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Ürün Detayı',
          ),
        ),
        body: ErrorStateWidget(
          message: _error!,
          onRetry: _loadProduct,
        ),
      );
    }
    if (_product ==
        null) {
      return const Scaffold(
        body: ErrorStateWidget(
          message: 'Ürün bulunamadı.',
        ),
      );
    }
    final product = _product!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.title,
        ),
        actions: [
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(
          16,
        ),
        children: [
          if (product.images.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(
                12,
              ),
              child: Image.network(
                product.images.first.url,
                height: 220,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(
                  12,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.image,
                  size: 60,
                ),
              ),
            ),
          const SizedBox(
            height: 16,
          ),
          Text(
            product.title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall,
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            product.description,
          ),
          const SizedBox(
            height: 12,
          ),
          Text(
            'Kategori: ${product.category}',
          ),
          Text(
            'Konum: ${product.location}',
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            'Fiyat: ${product.price.toStringAsFixed(0)} ₺',
            style: Theme.of(
              context,
            ).textTheme.titleLarge,
          ),
          const SizedBox(
            height: 20,
          ),
          OutlinedButton.icon(
            onPressed: _report,
            icon: const Icon(
              Icons.report,
            ),
            label: const Text(
              'Raporla',
            ),
          ),
        ],
      ),
    );
  }
}
