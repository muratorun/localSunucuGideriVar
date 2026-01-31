import 'package:flutter/material.dart';

import '../models/favorite_model.dart';
import '../services/api_service.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';

class FavoritesScreen
    extends
        StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.apiService,
  });

  final ApiService apiService;

  @override
  State<
    FavoritesScreen
  >
  createState() => _FavoritesScreenState();
}

class _FavoritesScreenState
    extends
        State<
          FavoritesScreen
        > {
  List<
    FavoriteModel
  >
  _favorites = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<
    void
  >
  _loadFavorites() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final favorites = await widget.apiService.getFavorites();
      setState(
        () => _favorites = favorites,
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
      return const LoadingWidget(
        message: 'Favoriler yükleniyor...',
      );
    }
    if (_error !=
        null) {
      return ErrorStateWidget(
        message: _error!,
        onRetry: _loadFavorites,
      );
    }
    if (_favorites.isEmpty) {
      return const Center(
        child: Text(
          'Henüz favoriniz yok.',
        ),
      );
    }
    return ListView.builder(
      itemCount: _favorites.length,
      itemBuilder:
          (
            context,
            index,
          ) {
            final favorite = _favorites[index];
            return ListTile(
              leading: favorite.product.images.isNotEmpty
                  ? CircleAvatar(
                      backgroundImage: NetworkImage(
                        favorite.product.images.first.url,
                      ),
                    )
                  : const CircleAvatar(
                      child: Icon(
                        Icons.image,
                      ),
                    ),
              title: Text(
                favorite.product.title,
              ),
              subtitle: Text(
                '${favorite.product.price.toStringAsFixed(0)} ₺',
              ),
            );
          },
    );
  }
}
