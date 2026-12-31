import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ch06/product.dart';
import '../ch09/catalog_page.dart'
    show CatalogRepository, FakeCatalogRepository;
import '../ch11/app_theme.dart';
import '../ch13/explicit_animations.dart' show CartBadge;
import 'cart_model.dart';
import 'cart_screen.dart';

// #docregion providers
/// The shop, with its services and state provided above [MaterialApp], so
/// every route can reach them.
class ProviderShopApp extends StatelessWidget {
  const ProviderShopApp({
    super.key,
    this.createCatalog = FakeCatalogRepository.new,
  });

  /// Creates the catalog; tests pass a fake that answers at once.
  final CatalogRepository Function() createCatalog;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // A service: created once, when first read, and never changes.
        Provider<CatalogRepository>(create: (_) => createCatalog()),
        // App state: dependents rebuild when it notifies. The provider
        // disposes the model when it leaves the tree.
        ChangeNotifierProvider(create: (_) => CartModel()),
      ],
      child: MaterialApp(
        title: 'Provider shop',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const CatalogScreen(),
      ),
    );
  }
}
// #enddocregion providers

// #docregion catalog
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final Future<List<Product>> _products;

  @override
  void initState() {
    super.initState();
    // read: get the repository once, without listening to it.
    _products = context.read<CatalogRepository>().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: const [CartIconButton()],
      ),
      body: FutureBuilder(
        future: _products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load the catalog'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              for (final product in snapshot.data!)
                CatalogTile(product: product),
            ],
          );
        },
      ),
    );
  }
}
// #enddocregion catalog

// #docregion select
/// Rebuilds only when the number of items in the cart changes.
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select((CartModel cart) => cart.count);
    return IconButton(
      tooltip: 'Cart ($count)',
      icon: CartBadge(count: count),
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const CartScreen())),
    );
  }
}

/// Rebuilds only when the quantity of *this* product changes.
class CatalogTile extends StatelessWidget {
  const CatalogTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final quantity = context.select(
      (CartModel cart) => cart.quantityOf(product.id),
    );
    return ListTile(
      title: Text(product.name),
      subtitle: Text(
        !product.inStock
            ? 'Out of stock'
            : quantity == 0
            ? product.formattedPrice
            : '${product.formattedPrice} · $quantity in cart',
      ),
      trailing: IconButton(
        tooltip: 'Add ${product.name} to cart',
        icon: const Icon(Icons.add_shopping_cart),
        // read in callbacks: no rebuilds, just access.
        onPressed: product.inStock
            ? () => context.read<CartModel>().add(product)
            : null,
      ),
    );
  }
}
// #enddocregion select
