import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../ch05/retry.dart' show Debounce;
import '../ch06/product.dart';
import 'api_exception.dart';

// #docregion state
/// What the search screen shows. Sealed, like LoadState in Chapter 4.
sealed class SearchState {
  const SearchState();
}

final class SearchIdle extends SearchState {
  const SearchIdle();
}

final class Searching extends SearchState {
  const Searching();
}

final class SearchResults extends SearchState {
  const SearchResults(this.products);
  final List<Product> products;
}

final class SearchFailed extends SearchState {
  const SearchFailed(this.error);
  final ApiException error;
}
// #enddocregion state

typedef SearchFunction = Future<List<Product>> Function(String query);

// #docregion page
class ProductSearchPage extends StatefulWidget {
  const ProductSearchPage({super.key, required this.search});

  final SearchFunction search;

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final _queries = StreamController<String>();
  late final StreamSubscription<String> _subscription;
  SearchState _state = const SearchIdle();
  int _latest = 0; // numbers the requests, to ignore stale answers

  @override
  void initState() {
    super.initState();
    _subscription = _queries.stream
        .map((text) => text.trim())
        .debounce(const Duration(milliseconds: 300)) // Chapter 5
        .distinct() // same query as last time: nothing to do
        .listen(_search);
  }

  Future<void> _search(String query) async {
    final request = ++_latest;
    if (query.isEmpty) {
      setState(() => _state = const SearchIdle());
      return;
    }
    setState(() => _state = const Searching());
    try {
      final products = await widget.search(query);
      if (!mounted || request != _latest) return; // a newer search won
      setState(() => _state = SearchResults(products));
    } on ApiException catch (e) {
      if (!mounted || request != _latest) return;
      setState(() => _state = SearchFailed(e));
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _queries.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search products',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _queries.add,
            ),
          ),
          Expanded(
            child: switch (_state) {
              SearchIdle() => const Center(child: Text('Type to search')),
              Searching() => const Center(child: CircularProgressIndicator()),
              SearchFailed(:final error) => Center(
                child: Text(userMessage(error)),
              ),
              SearchResults(products: []) => const Center(
                child: Text('No products found'),
              ),
              SearchResults(:final products) => ListView(
                children: [
                  for (final p in products)
                    ListTile(
                      title: Text(p.name),
                      subtitle: Text(p.formattedPrice),
                    ),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
// #enddocregion page
