import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../models/product_model.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_card.dart';
import 'add_product_screen.dart';
import 'admin_screen.dart';
import 'favorites_screen.dart';
import 'notifications_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen
    extends
        StatefulWidget {
  const HomeScreen({
    super.key,
    required this.authService,
    required this.apiService,
    required this.analyticsService,
    required this.storageService,
  });

  final AuthService authService;
  final ApiService apiService;
  final AnalyticsService analyticsService;
  final StorageService storageService;

  @override
  State<
    HomeScreen
  >
  createState() => _HomeScreenState();
}

class _HomeScreenState
    extends
        State<
          HomeScreen
        > {
  int _currentIndex = 0;
  late final TextEditingController _searchController;
  List<
    ProductModel
  >
  _products = [];
  Set<
    int
  >
  _favoriteIds = {};
  bool _loading = true;
  String? _error;
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadData();
    _bannerAd = AdsService.instance.createBannerAd(
      size: AdSize.banner,
    );
  }

  Future<
    void
  >
  _loadData() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final products = await widget.apiService.fetchProducts();
      final favorites = await widget.apiService.getFavorites();
      setState(
        () {
          _products = products;
          _favoriteIds = favorites
              .map(
                (
                  favorite,
                ) => favorite.product.id,
              )
              .toSet();
        },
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
  _search() async {
    setState(
      () {
        _loading = true;
        _error = null;
      },
    );
    try {
      final products = await widget.apiService.fetchProducts(
        search: _searchController.text.trim(),
      );
      setState(
        () {
          _products = products;
        },
      );
      await widget.analyticsService.track(
        'search',
        payload: {
          'query': _searchController.text.trim(),
        },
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
  _toggleFavorite(
    ProductModel product,
  ) async {
    final isFavorite = _favoriteIds.contains(
      product.id,
    );
    setState(
      () {
        if (isFavorite) {
          _favoriteIds.remove(
            product.id,
          );
        } else {
          _favoriteIds.add(
            product.id,
          );
        }
      },
    );
    try {
      if (isFavorite) {
        await widget.apiService.removeFavorite(
          product.id,
        );
      } else {
        await widget.apiService.addFavorite(
          product.id,
        );
      }
    } catch (
      _
    ) {
      setState(
        () {
          if (isFavorite) {
            _favoriteIds.add(
              product.id,
            );
          } else {
            _favoriteIds.remove(
              product.id,
            );
          }
        },
      );
    }
  }

  Future<
    void
  >
  _openProduct(
    ProductModel product,
  ) async {
    final interstitial = await AdsService.instance.loadInterstitial();
    if (interstitial !=
        null) {
      interstitial.show();
    }
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(
      MaterialPageRoute(
        builder:
            (
              _,
            ) => ProductDetailScreen(
              productId: product.id,
              apiService: widget.apiService,
              analyticsService: widget.analyticsService,
              initialFavorite: _favoriteIds.contains(
                product.id,
              ),
              onFavoriteChanged:
                  (
                    isFavorite,
                  ) {
                    setState(
                      () {
                        if (isFavorite) {
                          _favoriteIds.add(
                            product.id,
                          );
                        } else {
                          _favoriteIds.remove(
                            product.id,
                          );
                        }
                      },
                    );
                  },
            ),
      ),
    );
    await widget.analyticsService.track(
      'product_open',
      payload: {
        'product_id': product.id,
      },
    );
  }

  Widget _buildHomeTab() {
    if (_loading) {
      return const LoadingWidget(
        message: 'Ürünler yükleniyor...',
      );
    }
    if (_error !=
        null) {
      return ErrorStateWidget(
        message: _error!,
        onRetry: _loadData,
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.only(
          bottom: 80,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(
              16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Ürün ara',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted:
                        (
                          _,
                        ) => _search(),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                IconButton(
                  onPressed: _search,
                  icon: const Icon(
                    Icons.search,
                  ),
                ),
              ],
            ),
          ),
          for (final product in _products)
            ProductCard(
              product: product,
              isFavorite: _favoriteIds.contains(
                product.id,
              ),
              onTap: () => _openProduct(
                product,
              ),
              onFavoriteToggle: () => _toggleFavorite(
                product,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return FavoritesScreen(
          apiService: widget.apiService,
        );
      case 2:
        return AddProductScreen(
          apiService: widget.apiService,
          storageService: widget.storageService,
          analyticsService: widget.analyticsService,
          onProductCreated: _loadData,
        );
      case 3:
        return const NotificationsScreen();
      case 4:
        return ProfileScreen(
          apiService: widget.apiService,
          authService: widget.authService,
          analyticsService: widget.analyticsService,
          onAdminTap: () =>
              Navigator.of(
                context,
              ).push(
                MaterialPageRoute(
                  builder:
                      (
                        _,
                      ) => AdminScreen(
                        apiService: widget.apiService,
                      ),
                ),
              ),
        );
      default:
        return _buildHomeTab();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GideriVar',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildCurrentTab(),
          ),
          if (_bannerAd !=
              null)
            SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(
                ad: _bannerAd!,
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected:
            (
              value,
            ) {
              setState(
                () => _currentIndex = value,
              );
            },
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home,
            ),
            label: 'Akış',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.favorite,
            ),
            label: 'Favoriler',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.add_circle,
            ),
            label: 'Ekle',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.notifications,
            ),
            label: 'Bildirim',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.person,
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
