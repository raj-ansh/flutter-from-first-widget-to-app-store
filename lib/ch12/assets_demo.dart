import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';

// #docregion logo
/// The shop logo, bundled in three resolutions.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      semanticLabel: 'Shop logo',
    );
  }
}
// #enddocregion logo

// #docregion load-json
const productsAsset = 'assets/data/products.json';

/// Reads the products that ship with the app.
Future<List<Product>> loadBundledProducts(AssetBundle bundle) async {
  final text = await bundle.loadString(productsAsset);
  final items = jsonDecode(text) as List<Object?>;
  return [
    for (final item in items) productFromJson(item as Map<String, Object?>),
  ];
}

Product productFromJson(Map<String, Object?> json) => switch (json) {
  {
    'id': final String id,
    'name': final String name,
    'priceCents': final int priceCents,
    'category': final String category,
  } =>
    Product(
      id: id,
      name: name,
      priceCents: priceCents,
      category: category,
      imageUrl: '',
    ),
  _ => throw FormatException('Not a product: $json'),
};
// #enddocregion load-json

// #docregion licenses
/// Adds the bundled font's license to the app's license page.
/// Call it once, before runApp().
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL-Archivo.txt');
    yield LicenseEntryWithLineBreaks(const ['Archivo font'], text);
  });
}
// #enddocregion licenses

/// The logo, the bundled font and the bundled product data on one page.
class AssetsDemo extends StatefulWidget {
  const AssetsDemo({super.key});

  @override
  State<AssetsDemo> createState() => _AssetsDemoState();
}

class _AssetsDemoState extends State<AssetsDemo> {
  Future<List<Product>>? _products;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Started once. DefaultAssetBundle lets tests supply other assets.
    _products ??= loadBundledProducts(DefaultAssetBundle.of(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assets and fonts')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            spacing: 16,
            children: [
              BrandLogo(),
              // #docregion font
              Expanded(
                child: Text(
                  'Shop admin',
                  style: TextStyle(
                    fontFamily: 'Archivo',
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              // #enddocregion font
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder(
            future: _products,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Could not read products: ${snapshot.error}');
              }
              final products = snapshot.data;
              if (products == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  for (final product in products)
                    ListTile(
                      title: Text(product.name),
                      subtitle: Text(product.category),
                      trailing: Text(product.formattedPrice),
                    ),
                ],
              );
            },
          ),
          TextButton(
            onPressed: () => showLicensePage(context: context),
            child: const Text('View licenses'),
          ),
        ],
      ),
    );
  }
}
