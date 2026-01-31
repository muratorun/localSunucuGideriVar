import 'product_model.dart';

class FavoriteModel {
  FavoriteModel({
    required this.id,
    required this.product,
    required this.createdAt,
  });

  final int id;
  final ProductModel product;
  final DateTime createdAt;

  factory FavoriteModel.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return FavoriteModel(
      id:
          json['id']
              as int,
      product: ProductModel.fromJson(
        json['product']
            as Map<
              String,
              dynamic
            >,
      ),
      createdAt: DateTime.parse(
        json['created_at']
            as String,
      ),
    );
  }
}
