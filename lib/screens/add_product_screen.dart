import 'dart:io';

import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/image_uploader.dart';
import '../widgets/loading_widget.dart';

class AddProductScreen
    extends
        StatefulWidget {
  const AddProductScreen({
    super.key,
    required this.apiService,
    required this.storageService,
    required this.analyticsService,
    required this.onProductCreated,
  });

  final ApiService apiService;
  final StorageService storageService;
  final AnalyticsService analyticsService;
  final VoidCallback onProductCreated;

  @override
  State<
    AddProductScreen
  >
  createState() => _AddProductScreenState();
}

class _AddProductScreenState
    extends
        State<
          AddProductScreen
        > {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  File? _image;
  bool _loading = false;
  String? _error;

  Future<
    void
  >
  _submit() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final price =
          double.tryParse(
            _priceController.text.trim(),
          ) ??
          0;
      final product = await widget.apiService.createProduct(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        price: price,
        location: _locationController.text.trim(),
      );
      if (_image !=
          null) {
        await widget.storageService.uploadProductImage(
          productId: product.id,
          file: _image!,
        );
      }
      await widget.analyticsService.track(
        'product_create',
        payload: {
          'product_id': product.id,
        },
      );
      widget.onProductCreated();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(
            content: Text(
              'Ürün oluşturuldu.',
            ),
          ),
        );
      }
      _titleController.clear();
      _descriptionController.clear();
      _categoryController.clear();
      _priceController.clear();
      _locationController.clear();
      setState(
        () => _image = null,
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
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_loading) {
      return const LoadingWidget(
        message: 'Ürün ekleniyor...',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(
        16,
      ),
      children: [
        ImageUploader(
          onImageSelected:
              (
                file,
              ) => _image = file,
        ),
        const SizedBox(
          height: 16,
        ),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Başlık',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        TextField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Açıklama',
          ),
          maxLines: 3,
        ),
        const SizedBox(
          height: 12,
        ),
        TextField(
          controller: _categoryController,
          decoration: const InputDecoration(
            labelText: 'Kategori',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        TextField(
          controller: _priceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Fiyat',
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        TextField(
          controller: _locationController,
          decoration: const InputDecoration(
            labelText: 'Konum',
          ),
        ),
        const SizedBox(
          height: 16,
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(
            'Kaydet',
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
    );
  }
}
