double _parsePrice(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

class ProductImage {
  ProductImage({
    required this.id,
    required this.url,
  });

  final int id;
  final String url;

  factory ProductImage.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return ProductImage(
      id:
          json['id']
              as int,
      url:
          json['url']
              as String,
    );
  }
}

class ProductModel {
  ProductModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
    required this.images,
  });

  final int id;
  final int ownerId;
  final String title;
  final String description;
  final String category;
  final double price;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<
    ProductImage
  >
  images;

  factory ProductModel.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return ProductModel(
      id:
          json['id']
              as int,
      ownerId:
          json['owner_id']
              as int,
      title:
          json['title']
              as String,
      description:
          json['description']
              as String,
      category:
          json['category']
              as String,
      price: _parsePrice(json['price']),
      location:
          json['location']
              as String,
      createdAt: DateTime.parse(
        json['created_at']
            as String,
      ),
      updatedAt: DateTime.parse(
        json['updated_at']
            as String,
      ),
      images:
          (json['images']
                      as List<
                        dynamic
                      >? ??
                  [])
              .map(
                (
                  image,
                ) => ProductImage.fromJson(
                  image,
                ),
              )
              .toList(),
    );
  }

  Map<
    String,
    dynamic
  >
  toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'location': location,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'images': images
          .map(
            (
              image,
            ) => {
              'id': image.id,
              'url': image.url,
            },
          )
          .toList(),
    };
  }
}
