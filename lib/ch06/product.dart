/// The product model shared by the catalog examples (Chapters 6 and 9).
library;

// #docregion product
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.imageUrl,
    this.rating = 0,
    this.reviewCount = 0,
    this.inStock = true,
    this.category = 'General',
  });

  final String id;
  final String name;
  final int priceCents;
  final String imageUrl;
  final double rating; // 0 to 5
  final int reviewCount;
  final bool inStock;
  final String category;

  String get formattedPrice =>
      '\$${priceCents ~/ 100}.${(priceCents % 100).toString().padLeft(2, '0')}';
}
// #enddocregion product

/// Sample data used by the examples. Image URLs point to a placeholder
/// service; the widgets show an icon if an image cannot be loaded.
const sampleProducts = [
  Product(
    id: 'p1',
    name: 'Wireless Earbuds',
    priceCents: 4999,
    imageUrl: 'https://picsum.photos/seed/earbuds/400/300',
    rating: 4.5,
    reviewCount: 1287,
    category: 'Audio',
  ),
  Product(
    id: 'p2',
    name: 'Mechanical Keyboard',
    priceCents: 8900,
    imageUrl: 'https://picsum.photos/seed/keyboard/400/300',
    rating: 4.8,
    reviewCount: 532,
    category: 'Computers',
  ),
  Product(
    id: 'p3',
    name: 'Smart Water Bottle',
    priceCents: 2950,
    imageUrl: 'https://picsum.photos/seed/bottle/400/300',
    rating: 3.9,
    reviewCount: 76,
    inStock: false,
    category: 'Lifestyle',
  ),
  Product(
    id: 'p4',
    name: 'Noise-Canceling Headphones',
    priceCents: 19900,
    imageUrl: 'https://picsum.photos/seed/headphones/400/300',
    rating: 4.6,
    reviewCount: 2210,
    category: 'Audio',
  ),
  Product(
    id: 'p5',
    name: 'USB-C Hub, 7-in-1',
    priceCents: 3599,
    imageUrl: 'https://picsum.photos/seed/hub/400/300',
    rating: 4.2,
    reviewCount: 340,
    category: 'Computers',
  ),
  Product(
    id: 'p6',
    name: 'Desk Plant (Pothos)',
    priceCents: 1800,
    imageUrl: 'https://picsum.photos/seed/plant/400/300',
    rating: 4.7,
    reviewCount: 98,
    category: 'Lifestyle',
  ),
];
