import 'package:material_ui/material_ui.dart';

import 'product.dart';

void main() => runApp(const MaterialApp(home: ProductCardDemo()));

// #docregion card
/// A product card composed from small, focused widgets.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
    this.onTap,
  });

  final Product product;
  final VoidCallback onAddToCart;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias, // clip the image to the rounded corners
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ProductImage(url: product.imageUrl),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  RatingRow(
                    rating: product.rating,
                    reviewCount: product.reviewCount,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Expanded + ellipsis: the price shrinks instead of
                      // overflowing when the card is narrow.
                      Expanded(
                        child: Text(
                          product.formattedPrice,
                          style: textTheme.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AddToCartButton(
                        enabled: product.inStock,
                        onPressed: onAddToCart,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion card

// #docregion image
/// Loads a network image with loading and error placeholders.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: 'Product photo',
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child; // finished loading
        return ColoredBox(
          color: colors.surfaceContainerHighest,
          child: const Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
// #enddocregion image

// #docregion rating
/// Five star icons plus the review count, for example ★★★★½ (1,287).
class RatingRow extends StatelessWidget {
  const RatingRow({super.key, required this.rating, required this.reviewCount});

  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    final color = Colors.amber.shade700;
    return Row(
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star
                : rating >= i - 0.5
                ? Icons.star_half
                : Icons.star_border,
            size: 16,
            color: color,
          ),
        const SizedBox(width: 4),
        Text(
          '($reviewCount)',
          style: Theme.of(context).textTheme.bodySmall,
          semanticsLabel: '$reviewCount reviews',
        ),
      ],
    );
  }
}
// #enddocregion rating

// #docregion button
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({
    super.key,
    required this.enabled,
    required this.onPressed,
  });

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return enabled
        ? IconButton.filled(
            onPressed: onPressed,
            icon: const Icon(Icons.add_shopping_cart),
            tooltip: 'Add to cart',
          )
        : const Chip(label: Text('Sold out'));
  }
}
// #enddocregion button

// #docregion demo
class ProductCardDemo extends StatelessWidget {
  const ProductCardDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product cards')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final product in sampleProducts.take(3))
            ProductCard(
              product: product,
              onAddToCart: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} added to cart')),
              ),
            ),
        ],
      ),
    );
  }
}

// #enddocregion demo
