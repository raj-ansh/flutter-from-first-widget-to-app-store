import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch06/product_card.dart';

void main() =>
    runApp(MaterialApp(home: ProductDetailPage(product: sampleProducts.first)));

// #docregion page
/// A product page that adapts to the available width.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  /// Widths at or above this value get a two-column layout.
  static const wideBreakpoint = 700.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= wideBreakpoint;
            final image = ProductImage(url: product.imageUrl);
            final details = _ProductDetails(product: product);

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: AspectRatio(aspectRatio: 1, child: image),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: details,
                    ),
                  ),
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(aspectRatio: 4 / 3, child: image),
                  Padding(padding: const EdgeInsets.all(16), child: details),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
// #enddocregion page

// #docregion details
class _ProductDetails extends StatelessWidget {
  const _ProductDetails({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.category.toUpperCase(), style: textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(product.name, style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        RatingRow(rating: product.rating, reviewCount: product.reviewCount),
        const SizedBox(height: 16),
        Text(product.formattedPrice, style: textTheme.headlineMedium),
        const SizedBox(height: 16),
        const Text(
          'Lightweight, comfortable and built to last. This description is '
          'long enough to wrap onto several lines, which shows that text in '
          'a Column receives a bounded width and wraps correctly.',
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: product.inStock ? () {} : null,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.favorite_border),
              label: const Text('Save'),
            ),
          ],
        ),
      ],
    );
  }
}

// #enddocregion details
