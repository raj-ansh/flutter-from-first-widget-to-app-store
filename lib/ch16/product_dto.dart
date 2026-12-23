import 'package:json_annotation/json_annotation.dart';

import '../ch06/product.dart';

// The generated code goes into this part file:
// dart run build_runner build
part 'product_dto.g.dart';

// #docregion dto
/// The product as the server sends it (a data transfer object).
/// json_serializable writes fromJson and toJson for it.
@JsonSerializable(
  fieldRename: FieldRename.snake, // priceCents <-> "price_cents"
  checked: true, // wrong data throws CheckedFromJsonException
)
class ProductDto {
  const ProductDto({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.imageUrl,
    this.rating = 0,
    this.reviewCount = 0,
    this.inStock = true,
    this.category = 'General',
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  final String id;
  final String name;
  final int priceCents;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final String category;

  Map<String, dynamic> toJson() => _$ProductDtoToJson(this);

  /// The app's model. Keeping the two separate lets the server's format
  /// change without touching the rest of the app.
  Product toProduct() => Product(
    id: id,
    name: name,
    priceCents: priceCents,
    imageUrl: imageUrl,
    rating: rating,
    reviewCount: reviewCount,
    inStock: inStock,
    category: category,
  );
}
// #enddocregion dto
