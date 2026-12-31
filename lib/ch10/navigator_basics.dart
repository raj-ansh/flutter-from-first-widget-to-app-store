import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';

/// A list of products; tapping one opens its detail page.
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  int _inCart = 0;

  // #docregion push
  Future<void> _openDetails(Product product) async {
    // push() returns a Future that completes when the new page is popped,
    // with the value the page passed to pop(), or null.
    final quantity = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) => ProductDetailsPage(product: product),
      ),
    );
    if (quantity == null || !mounted) return; // back button: no result
    setState(() => _inCart += quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added $quantity × ${product.name}')),
    );
  }
  // #enddocregion push

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Products ($_inCart in cart)')),
      body: ListView(
        children: [
          for (final product in sampleProducts)
            ListTile(
              title: Text(product.name),
              subtitle: Text(product.formattedPrice),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDetails(product),
            ),
        ],
      ),
    );
  }
}

// #docregion details
/// Receives its data through the constructor and returns a quantity.
class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(widget.product.formattedPrice),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Less',
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$_quantity'),
                IconButton(
                  tooltip: 'More',
                  onPressed: () => setState(() => _quantity++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            FilledButton(
              // Close this page and hand the quantity back to the caller.
              onPressed: () => Navigator.of(context).pop(_quantity),
              child: const Text('Add to cart'),
            ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion details

// #docregion observer
/// Sees every route change: useful for analytics and debugging.
class LoggingNavigatorObserver extends NavigatorObserver {
  final log = <String>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      log.add('push ${route.settings.name ?? route.runtimeType}');

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      log.add('pop ${route.settings.name ?? route.runtimeType}');
}
// #enddocregion observer
