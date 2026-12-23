import 'package:json_annotation/json_annotation.dart';

import '../ch06/product.dart';
import '../ch09/catalog_page.dart' show CatalogRepository;
import '../ch15/data/orders_api.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'product_dto.dart';

// #docregion catalog
/// Chapter 9's repository, now backed by the server.
class HttpCatalogRepository implements CatalogRepository {
  HttpCatalogRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Product>> fetchProducts() async =>
      _products(await _client.getJson('/products'));

  Future<List<Product>> search(String query) async =>
      _products(await _client.getJson('/products', query: {'q': query}));

  Future<Product> fetchProduct(String id) async =>
      _product(await _client.getJson('/products/$id'));

  static List<Product> _products(Object? json) {
    if (json is! List) throw const BadResponseException('Expected a list');
    return [for (final item in json) _product(item)];
  }

  static Product _product(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('Expected a product');
    }
    try {
      return ProductDto.fromJson(json).toProduct();
    } on CheckedFromJsonException catch (e) {
      throw BadResponseException('Bad field "${e.key}": ${e.message}');
    }
  }
}
// #enddocregion catalog

// #docregion orders
/// Chapter 15's service over HTTP. The repository, view models and
/// widgets of Chapter 15 work with it unchanged.
class HttpOrdersApi implements OrdersApi {
  HttpOrdersApi(this._client);

  final ApiClient _client;

  @override
  Future<List<Map<String, Object?>>> getOrders() async {
    final json = await _client.getJson('/orders');
    if (json is! List) throw const BadResponseException('Expected a list');
    return [
      for (final item in json)
        switch (item) {
          Map<String, Object?>() => item,
          _ => throw const BadResponseException('Expected an order'),
        },
    ];
  }

  @override
  Future<void> updateStatus(int id, String status) =>
      _client.patchJson('/orders/$id', {'status': status});
}
// #enddocregion orders
