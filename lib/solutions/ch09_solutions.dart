import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch09/catalog_page.dart' show ProductTile;
import 'ch03_solutions.dart' show initials;

// #docregion contacts
const _first = [
  'Ada',
  'Ben',
  'Chen',
  'Dina',
  'Eli',
  'Fatima',
  'Gus',
  'Hana',
  'Ivan',
  'Jun',
  'Kofi',
  'Lea',
  'Mia',
  'Noor',
  'Omar',
  'Priya',
  'Quinn',
  'Rosa',
  'Sven',
  'Tara',
];
const _last = [
  'Ali',
  'Brown',
  'Costa',
  'Diaz',
  'Evans',
  'Fischer',
  'Garcia',
  'Haddad',
  'Ito',
  'Jones',
];

/// 200 names, sorted: every first name with every last name.
final List<String> sampleContacts = [
  for (final f in _first)
    for (final l in _last) '$f $l',
]..sort();

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Contacts')),
    // builder creates rows only as they scroll into view.
    body: ListView.builder(
      itemCount: sampleContacts.length,
      itemBuilder: (context, index) => ContactTile(sampleContacts[index]),
    ),
  );
}

class ContactTile extends StatelessWidget {
  const ContactTile(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(child: Text(initials(name))),
    title: Text(name),
    onTap: () => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(name))),
  );
}
// #enddocregion contacts

// #docregion sections
class SectionedContactsScreen extends StatelessWidget {
  const SectionedContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Group the sorted names by first letter; a map keeps insertion order.
    final groups = <String, List<String>>{};
    for (final name in sampleContacts) {
      (groups[name[0]] ??= []).add(name);
    }
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.medium(title: Text('Contacts')),
          for (final MapEntry(key: letter, value: names) in groups.entries) ...[
            PinnedHeaderSliver(
              child: Container(
                key: ValueKey('header-$letter'),
                color: scheme.surfaceContainerHigh,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(letter, style: TextStyle(color: scheme.primary)),
              ),
            ),
            SliverList.builder(
              itemCount: names.length,
              itemBuilder: (context, i) => ContactTile(names[i]),
            ),
          ],
        ],
      ),
    );
  }
}
// #enddocregion sections

// #docregion paged-repository
/// A catalog that arrives in pages, as most server APIs deliver it.
abstract interface class PagedCatalogRepository {
  /// Page 1 is the first. An empty or short page means there is no more.
  Future<List<Product>> fetchPage(int page, {int pageSize = 12});
}

class FakePagedCatalog implements PagedCatalogRepository {
  FakePagedCatalog({this.total = 40, this.delay = Duration.zero});

  final int total;
  final Duration delay;
  final requestedPages = <int>[];

  @override
  Future<List<Product>> fetchPage(int page, {int pageSize = 12}) async {
    requestedPages.add(page);
    await Future<void>.delayed(delay);
    final start = (page - 1) * pageSize;
    return [
      for (var i = start; i < total && i < start + pageSize; i++)
        Product(
          id: 'p$i',
          name: 'Product ${i + 1}',
          priceCents: 999 + i * 100,
          imageUrl: '',
        ),
    ];
  }
}
// #enddocregion paged-repository

// #docregion paged-page
class PagedCatalogPage extends StatefulWidget {
  const PagedCatalogPage({super.key, required this.repository});

  final PagedCatalogRepository repository;

  @override
  State<PagedCatalogPage> createState() => _PagedCatalogPageState();
}

class _PagedCatalogPageState extends State<PagedCatalogPage> {
  static const pageSize = 12;
  static const loadWithin = 300.0; // pixels before the end

  final _scroll = ScrollController();
  final _products = <Product>[];
  int _nextPage = 1;
  bool _loading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoad);
    _loadNext();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoad() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < loadWithin) _loadNext();
  }

  Future<void> _loadNext() async {
    if (_loading || !_hasMore) return; // never the same page twice
    setState(() => _loading = true);
    final page = await widget.repository.fetchPage(
      _nextPage,
      pageSize: pageSize,
    );
    if (!mounted) return;
    setState(() {
      _products.addAll(page);
      _nextPage++;
      _hasMore = page.length == pageSize;
      _loading = false;
    });
    // A page may not fill a tall screen, and then no scroll ever
    // happens: check again once the new items are laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoad());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Catalog')),
    body: CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.75,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: _products.length,
            itemBuilder: (context, i) =>
                ProductTile(product: _products[i], onAddToCart: () {}),
          ),
        ),
        if (_loading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    ),
  );
}
// #enddocregion paged-page
