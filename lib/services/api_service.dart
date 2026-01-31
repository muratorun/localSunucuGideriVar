import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../config/environment_config.dart';
import '../models/favorite_model.dart';
import '../models/product_model.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';

class ApiService {
  ApiService({
    http.Client? client,
    FirebaseAuth? auth,
  }) : _client =
           client ??
           http.Client(),
       _auth =
           auth ??
           FirebaseAuth.instance;

  final http.Client _client;
  final FirebaseAuth _auth;

  String get _baseUrl => EnvironmentConfig.apiBaseUrl;

  Future<
    Map<
      String,
      String
    >
  >
  _authHeaders() async {
    final token = await _auth.currentUser?.getIdToken();
    if (token ==
        null) {
      return {
        'Content-Type': 'application/json',
      };
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<
    void
  >
  loginWithFirebaseToken(
    String token,
  ) async {
    final response = await _client.post(
      Uri.parse(
        '$_baseUrl/auth/login',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Giriş senkronizasyonu başarısız: ${response.body}',
      );
    }
  }

  Future<
    UserModel
  >
  getCurrentUser() async {
    final response = await _client.get(
      Uri.parse(
        '$_baseUrl/users/me',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Profil alınamadı: ${response.body}',
      );
    }
    return UserModel.fromJson(
      jsonDecode(
            response.body,
          )
          as Map<
            String,
            dynamic
          >,
    );
  }

  Future<
    UserModel
  >
  updateProfile({
    String? displayName,
    String? avatarUrl,
  }) async {
    final payload =
        <
          String,
          dynamic
        >{};
    if (displayName !=
        null) {
      payload['display_name'] = displayName;
    }
    if (avatarUrl !=
        null) {
      payload['avatar_url'] = avatarUrl;
    }
    final response = await _client.patch(
      Uri.parse(
        '$_baseUrl/users/me',
      ),
      headers: await _authHeaders(),
      body: jsonEncode(
        payload,
      ),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Profil güncellenemedi: ${response.body}',
      );
    }
    return UserModel.fromJson(
      jsonDecode(
            response.body,
          )
          as Map<
            String,
            dynamic
          >,
    );
  }

  Future<
    List<
      ProductModel
    >
  >
  fetchProducts({
    String? search,
    String? category,
  }) async {
    final query =
        <
          String,
          String
        >{};
    if (search !=
            null &&
        search.isNotEmpty) {
      query['search'] = search;
    }
    if (category !=
            null &&
        category.isNotEmpty) {
      query['category'] = category;
    }
    final uri =
        Uri.parse(
          '$_baseUrl/products',
        ).replace(
          queryParameters: query.isEmpty
              ? null
              : query,
        );
    final response = await _client.get(
      uri,
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Ürün listesi alınamadı: ${response.body}',
      );
    }
    final data =
        jsonDecode(
              response.body,
            )
            as List<
              dynamic
            >;
    return data
        .map(
          (
            item,
          ) => ProductModel.fromJson(
            item
                as Map<
                  String,
                  dynamic
                >,
          ),
        )
        .toList();
  }

  Future<
    ProductModel
  >
  getProduct(
    int id,
  ) async {
    final response = await _client.get(
      Uri.parse(
        '$_baseUrl/products/$id',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Ürün bulunamadı: ${response.body}',
      );
    }
    return ProductModel.fromJson(
      jsonDecode(
            response.body,
          )
          as Map<
            String,
            dynamic
          >,
    );
  }

  Future<
    ProductModel
  >
  createProduct({
    required String title,
    required String description,
    required String category,
    required double price,
    required String location,
  }) async {
    final response = await _client.post(
      Uri.parse(
        '$_baseUrl/products',
      ),
      headers: await _authHeaders(),
      body: jsonEncode(
        {
          'title': title,
          'description': description,
          'category': category,
          'price': price,
          'location': location,
        },
      ),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Ürün oluşturulamadı: ${response.body}',
      );
    }
    return ProductModel.fromJson(
      jsonDecode(
            response.body,
          )
          as Map<
            String,
            dynamic
          >,
    );
  }

  Future<
    ProductModel
  >
  updateProduct({
    required int productId,
    String? title,
    String? description,
    String? category,
    double? price,
    String? location,
  }) async {
    final payload =
        <
          String,
          dynamic
        >{};
    if (title !=
        null) {
      payload['title'] = title;
    }
    if (description !=
        null) {
      payload['description'] = description;
    }
    if (category !=
        null) {
      payload['category'] = category;
    }
    if (price !=
        null) {
      payload['price'] = price;
    }
    if (location !=
        null) {
      payload['location'] = location;
    }
    final response = await _client.patch(
      Uri.parse(
        '$_baseUrl/products/$productId',
      ),
      headers: await _authHeaders(),
      body: jsonEncode(
        payload,
      ),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Ürün güncellenemedi: ${response.body}',
      );
    }
    return ProductModel.fromJson(
      jsonDecode(
            response.body,
          )
          as Map<
            String,
            dynamic
          >,
    );
  }

  Future<
    void
  >
  deleteProduct(
    int productId,
  ) async {
    final response = await _client.delete(
      Uri.parse(
        '$_baseUrl/products/$productId',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Ürün silinemedi: ${response.body}',
      );
    }
  }

  Future<
    Map<
      String,
      dynamic
    >
  >
  createUploadUrl(
    int productId,
  ) async {
    final response = await _client.post(
      Uri.parse(
        '$_baseUrl/products/$productId/images',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Yükleme URL alınamadı: ${response.body}',
      );
    }
    return jsonDecode(
          response.body,
        )
        as Map<
          String,
          dynamic
        >;
  }

  Future<
    List<
      FavoriteModel
    >
  >
  getFavorites() async {
    final response = await _client.get(
      Uri.parse(
        '$_baseUrl/favorites',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Favoriler alınamadı: ${response.body}',
      );
    }
    final data =
        jsonDecode(
              response.body,
            )
            as List<
              dynamic
            >;
    return data
        .map(
          (
            item,
          ) => FavoriteModel.fromJson(
            item
                as Map<
                  String,
                  dynamic
                >,
          ),
        )
        .toList();
  }

  Future<
    void
  >
  addFavorite(
    int productId,
  ) async {
    final response = await _client.post(
      Uri.parse(
        '$_baseUrl/favorites/$productId',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Favori eklenemedi: ${response.body}',
      );
    }
  }

  Future<
    void
  >
  removeFavorite(
    int productId,
  ) async {
    final response = await _client.delete(
      Uri.parse(
        '$_baseUrl/favorites/$productId',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Favori silinemedi: ${response.body}',
      );
    }
  }

  Future<
    ReportModel
  >
  reportProduct({
    required int productId,
    required String reason,
  }) async {
    final response = await _client.post(
      Uri.parse(
        '$_baseUrl/reports',
      ),
      headers: await _authHeaders(),
      body: jsonEncode(
        {
          'product_id': productId,
          'reason': reason,
        },
      ),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Rapor gönderilemedi: ${response.body}',
      );
    }
    return ReportModel.fromJson(
      jsonDecode(
            response.body,
          )
          as Map<
            String,
            dynamic
          >,
    );
  }

  Future<
    void
  >
  sendAnalyticsEvent({
    required String eventName,
    Map<
      String,
      dynamic
    >?
    payload,
  }) async {
    final response = await _client.post(
      Uri.parse(
        '$_baseUrl/analytics/event',
      ),
      headers: await _authHeaders(),
      body: jsonEncode(
        {
          'event_name': eventName,
          'payload_json':
              payload ??
              {},
        },
      ),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Analytics gönderilemedi: ${response.body}',
      );
    }
  }

  Future<
    List<
      Map<
        String,
        dynamic
      >
    >
  >
  getReports() async {
    final response = await _client.get(
      Uri.parse(
        '$_baseUrl/admin/reports',
      ),
      headers: await _authHeaders(),
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Rapor listesi alınamadı: ${response.body}',
      );
    }
    return (jsonDecode(
              response.body,
            )
            as List<
              dynamic
            >)
        .map(
          (
            item,
          ) =>
              item
                  as Map<
                    String,
                    dynamic
                  >,
        )
        .toList();
  }
}
