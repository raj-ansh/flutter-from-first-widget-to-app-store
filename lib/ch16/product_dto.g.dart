// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDto _$ProductDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'ProductDto',
  json,
  ($checkedConvert) {
    final val = ProductDto(
      id: $checkedConvert('id', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      priceCents: $checkedConvert('price_cents', (v) => (v as num).toInt()),
      imageUrl: $checkedConvert('image_url', (v) => v as String),
      rating: $checkedConvert('rating', (v) => (v as num?)?.toDouble() ?? 0),
      reviewCount: $checkedConvert(
        'review_count',
        (v) => (v as num?)?.toInt() ?? 0,
      ),
      inStock: $checkedConvert('in_stock', (v) => v as bool? ?? true),
      category: $checkedConvert('category', (v) => v as String? ?? 'General'),
    );
    return val;
  },
  fieldKeyMap: const {
    'priceCents': 'price_cents',
    'imageUrl': 'image_url',
    'reviewCount': 'review_count',
    'inStock': 'in_stock',
  },
);

Map<String, dynamic> _$ProductDtoToJson(ProductDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'price_cents': instance.priceCents,
      'image_url': instance.imageUrl,
      'rating': instance.rating,
      'review_count': instance.reviewCount,
      'in_stock': instance.inStock,
      'category': instance.category,
    };
