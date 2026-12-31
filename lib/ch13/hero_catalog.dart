import 'package:material_ui/material_ui.dart';

/// A product with an icon instead of a photo, so the example works offline.
class ShowcaseProduct {
  const ShowcaseProduct(this.id, this.name, this.icon, this.description);

  final String id;
  final String name;
  final IconData icon;
  final String description;
}

const showcaseProducts = [
  ShowcaseProduct(
    'p1',
    'Wireless Earbuds',
    Icons.headphones,
    'Twelve hours of music on one charge.',
  ),
  ShowcaseProduct(
    'p2',
    'Smart Watch',
    Icons.watch,
    'Steps, sleep and heart rate at a glance.',
  ),
  ShowcaseProduct(
    'p3',
    'Water Bottle',
    Icons.water_drop,
    'Keeps drinks cold for a whole day.',
  ),
  ShowcaseProduct(
    'p4',
    'Desk Lamp',
    Icons.light,
    'Warm or cool light, dimmable.',
  ),
];

/// The product's picture: an icon on a colored background.
class ProductArt extends StatelessWidget {
  const ProductArt({super.key, required this.product});

  final ShowcaseProduct product;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Icon(product.icon, size: 48, color: scheme.onPrimaryContainer),
      ),
    );
  }
}

// #docregion route
/// A page route that fades the new page in, instead of sliding it.
Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: Durations.medium4,
    reverseTransitionDuration: Durations.medium2,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          // drive() with a CurveTween needs no dispose(), unlike a
          // CurvedAnimation created here on every build.
          opacity: animation.drive(CurveTween(curve: Easing.standard)),
          child: child,
        ),
  );
}
// #enddocregion route

/// A grid of products. Tapping one flies its picture to the details page.
class HeroCatalog extends StatelessWidget {
  const HeroCatalog({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final product in showcaseProducts)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(
                  context,
                ).push(fadeRoute<void>(ProductShowcasePage(product: product))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // #docregion hero-source
                    Expanded(
                      child: Hero(
                        tag: 'product-${product.id}',
                        child: ProductArt(product: product),
                      ),
                    ),
                    // #enddocregion hero-source
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(product.name),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The details page, with the same Hero tag as the grid tile.
class ProductShowcasePage extends StatelessWidget {
  const ProductShowcasePage({super.key, required this.product});

  final ShowcaseProduct product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        children: [
          // #docregion hero-target
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Hero(
              tag: 'product-${product.id}',
              child: ProductArt(product: product),
            ),
          ),
          // #enddocregion hero-target
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(product.description),
          ),
        ],
      ),
    );
  }
}
