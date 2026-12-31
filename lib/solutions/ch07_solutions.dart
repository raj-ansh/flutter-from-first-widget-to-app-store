import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch06/product_card.dart';
import '../ch07/product_detail_page.dart';

// #docregion header
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.jobTitle,
    required this.onEdit,
  });

  final String name;
  final String jobTitle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(radius: 28, child: Text(name[0])),
          const SizedBox(width: 16),
          // Expanded gives the texts a bounded width: without it, a long
          // name asks for more width than the Row has, and overflows.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                Text(
                  jobTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text('Edit')),
        ],
      ),
    );
  }
}
// #enddocregion header

// #docregion three-pane
/// Chapter 7's product page with a third layout from 1200 pixels: a
/// category list, the photo and the details. Narrower windows get the
/// existing page, unchanged.
class ResponsiveProductPage extends StatelessWidget {
  const ResponsiveProductPage({super.key, required this.product});

  final Product product;

  static const extraWideBreakpoint = 1200.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth >= extraWideBreakpoint
        ? _ThreePanes(product: product)
        : ProductDetailPage(product: product),
  );
}

class _ThreePanes extends StatelessWidget {
  const _ThreePanes({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final categories = {for (final p in sampleProducts) p.category};
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 240, // fixed: a list of names needs no more
            child: ListView(
              key: const ValueKey('categories'),
              children: [
                for (final category in categories)
                  ListTile(
                    title: Text(category),
                    selected: category == product.category,
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AspectRatio(
                aspectRatio: 1,
                child: ProductImage(url: product.imageUrl),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  RatingRow(
                    rating: product.rating,
                    reviewCount: product.reviewCount,
                  ),
                  const SizedBox(height: 16),
                  Text(product.formattedPrice, style: textTheme.headlineMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// #enddocregion three-pane
