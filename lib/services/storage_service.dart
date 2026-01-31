import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_service.dart';

class StorageService {
  StorageService({
    required ApiService apiService,
  }) : _apiService = apiService;

  final ApiService _apiService;

  Future<
    String
  >
  uploadProductImage({
    required int productId,
    required File file,
  }) async {
    final uploadData = await _apiService.createUploadUrl(
      productId,
    );
    final uploadUrl =
        uploadData['upload_url']
            as String;
    final fileUrl =
        uploadData['file_url']
            as String;

    final bytes = await file.readAsBytes();
    final response = await http.put(
      Uri.parse(
        uploadUrl,
      ),
      body: bytes,
      headers: {
        'Content-Type': 'application/octet-stream',
      },
    );
    if (response.statusCode >=
        400) {
      throw Exception(
        'Görsel yüklenemedi: ${response.body}',
      );
    }
    return fileUrl;
  }
}
