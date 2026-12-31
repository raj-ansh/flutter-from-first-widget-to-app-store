import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch06/product_card.dart' show ProductImage;

// #docregion repository
/// Where the catalog comes from. Chapter 16 implements it over HTTP.
abstract interface class CatalogRepository {
  Future<List<Product>> fetchProducts();
}

/// Returns the sample products after a short delay, like a slow network.
class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    this.delay = const Duration(milliseconds: 600),
    this.failures = 0,
  });

  final Duration delay;

  /// How many calls fail before the repository starts to succeed.
  int failures;
  int calls = 0;

  @override
  Future<List<Product>> fetchProducts() async {
    calls++;
    await Future<void>.delayed(delay);
    if (failures > 0) {
      failures--;
      throw Exception('network unavailable');
    }
    return sampleProducts;
  }
}
// #enddocregion repository

// #docregion tile
/// A compact product cell for grids: the image takes whatever height the
/// grid cell leaves after the text, so the tile can never overflow.
class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ProductImage(url: product.imageUrl)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.inStock ? product.formattedPrice : 'Sold out',
                        style: text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Add ${product.name} to cart',
                      onPressed: product.inStock ? onAddToCart : null,
                      icon: const Icon(Icons.add_shopping_cart),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// #enddocregion tile

/// The product catalog: search, category filter, pull-to-refresh and a
/// responsive grid, with loading, error and empty states.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, required this.repository});

  final CatalogRepository repository;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  // #docregion state
  List<Product>? _products; // null until the first load succeeds
  Object? _error;
  String _query = '';
  String? _category; // null means all categories
  int _cartCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final products = await widget.repository.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _error = null;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  List<Product> get _visible => [
    for (final product in _products ?? const <Product>[])
      if ((_category == null || product.category == _category) &&
          product.name.toLowerCase().contains(_query.toLowerCase()))
        product,
  ];
  // #enddocregion state

  void _addToCart(Product product) {
    setState(() => _cartCount++);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${product.name} added')));
  }

  @override
  Widget build(BuildContext context) {
    final categories = {for (final p in _products ?? <Product>[]) p.category};
    final colors = Theme.of(context).colorScheme;

    // #docregion page
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load, // the spinner stays until the future completes
        child: CustomScrollView(
          // Allow pulling to refresh even when the content is short.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar.large(
              title: const Text('Catalog'),
              actions: [
                IconButton(
                  tooltip: 'Cart',
                  onPressed: () {},
                  icon: Badge.count(
                    count: _cartCount,
                    isLabelVisible: _cartCount > 0,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: SearchBar(
                  hintText: 'Search products',
                  leading: const Icon(Icons.search),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            PinnedHeaderSliver(
              // Stays at the top while the grid scrolls underneath.
              child: ColoredBox(
                color: colors.surface,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final category in [null, ...categories])
                        ChoiceChip(
                          label: Text(category ?? 'All'),
                          selected: _category == category,
                          onSelected: (_) =>
                              setState(() => _category = category),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            ..._content(),
          ],
        ),
      ),
    );
    // #enddocregion page
  }

  // #docregion content
  List<Widget> _content() {
    if (_products == null && _error == null) {
      return const [
        SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
      ];
    }
    if (_products == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Message(
            icon: Icons.cloud_off,
            text: 'Could not load products.',
            action: FilledButton(
              onPressed: () {
                setState(() => _error = null); // show the spinner again
                _load();
              },
              child: const Text('Try again'),
            ),
          ),
        ),
      ];
    }
    final products = _visible;
    if (products.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Message(
            icon: Icons.search_off,
            text: 'No products match your search.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.all(12),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72, // a little taller than wide
          ),
          itemCount: products.length,
          itemBuilder: (context, index) => ProductTile(
            product: products[index],
            onAddToCart: () => _addToCart(products[index]),
          ),
        ),
      ),
    ];
  }

  // #enddocregion content
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          Icon(icon, size: 48),
          Text(text, textAlign: TextAlign.center),
          ?action, // a null-aware element: added only when not null
        ],
      ),
    );
  }
}
