import 'review.dart';

class Dimensions {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  factory Dimensions.fromJson(Map<String, dynamic> json) {
    return Dimensions(
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      depth: (json['depth'] as num).toDouble(),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.rating,
    required this.tags,
    required this.thumbnail,
    required this.dimensions,
    this.brand,
    this.description = '',
    this.reviews = const [],
    this.images = const [],
  });

  final int id;
  final String title;
  final double price;
  final double rating;
  final String? brand;
  final List<String> tags;
  final String thumbnail;
  final Dimensions dimensions;
  final String description;
  final List<Review> reviews;
  final List<String> images;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : <String>[];

    final rawReviews = json['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
            .map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList()
        : <Review>[];

    final rawImages = json['images'];
    final images = rawImages is List
        ? rawImages.map((e) => e.toString()).toList()
        : <String>[];

    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      brand: json['brand'] as String?,
      tags: tags,
      thumbnail: (json['thumbnail'] as String?) ?? '',
      dimensions: Dimensions.fromJson(
        (json['dimensions'] as Map<String, dynamic>?) ??
            {'width': 0, 'height': 0, 'depth': 0},
      ),
      description: (json['description'] as String?) ?? '',
      reviews: reviews,
      images: images,
    );
  }
}
