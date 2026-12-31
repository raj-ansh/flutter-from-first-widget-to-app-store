import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../ch15/data/order_repository.dart';
import '../ch15/mvvm/orders_view.dart';
import 'api_client.dart';
import 'http_repositories.dart';
import 'order_feed.dart';
import 'product_detail.dart';
import 'product_search.dart';

// #docregion config
/// The server's address, chosen at build time:
///   flutter run --dart-define=API_URL=http://10.0.2.2:8080
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8080',
);
// #enddocregion config

// #docregion owner
/// Owns one HTTP client for the whole demo, and closes it at the end.
/// Opening a new client for every request wastes connections.
class NetworkDemo extends StatefulWidget {
  const NetworkDemo({super.key, required this.builder});

  final Widget Function(ApiClient client) builder;

  @override
  State<NetworkDemo> createState() => _NetworkDemoState();
}

class _NetworkDemoState extends State<NetworkDemo> {
  final _http = http.Client();
  late final _client = ApiClient(_http, baseUrl: Uri.parse(apiUrl));

  @override
  void dispose() {
    _http.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_client);
}
// #enddocregion owner

class SearchDemo extends StatelessWidget {
  const SearchDemo({super.key});

  @override
  Widget build(BuildContext context) => NetworkDemo(
    builder: (client) =>
        ProductSearchPage(search: HttpCatalogRepository(client).search),
  );
}

class DetailDemo extends StatelessWidget {
  const DetailDemo({super.key});

  @override
  Widget build(BuildContext context) => NetworkDemo(
    builder: (client) => ProductDetailPage(
      productId: 'p1',
      load: HttpCatalogRepository(client).fetchProduct,
    ),
  );
}

class HttpOrdersDemo extends StatelessWidget {
  const HttpOrdersDemo({super.key});

  @override
  Widget build(BuildContext context) => NetworkDemo(
    builder: (client) => MvvmOrdersScreen(repository: _repository(client)),
  );

  static OrderRepository _repository(ApiClient client) =>
      ApiOrderRepository(HttpOrdersApi(client));
}

/// Connects to the live feed and shows its events.
class LiveOrdersDemo extends StatefulWidget {
  const LiveOrdersDemo({super.key});

  @override
  State<LiveOrdersDemo> createState() => _LiveOrdersDemoState();
}

class _LiveOrdersDemoState extends State<LiveOrdersDemo> {
  late final Future<OrderFeed> _feed = OrderFeed.connect(_liveUrl())
      .then((feed) => feed..subscribe());

  static Uri _liveUrl() {
    final api = Uri.parse(apiUrl);
    final scheme = api.scheme == 'https' ? 'wss' : 'ws';
    return api.replace(scheme: scheme, path: '/orders/live');
  }

  @override
  void dispose() {
    _feed.then((feed) => feed.close()).ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live orders')),
      body: FutureBuilder(
        future: _feed,
        builder: (context, snapshot) => switch (snapshot) {
          AsyncSnapshot(:final OrderFeed data) => LiveOrdersPanel(feed: data),
          AsyncSnapshot(:final Object error) => ListTile(
            title: const Text('Could not connect'),
            subtitle: Text('$error'),
          ),
          _ => const LinearProgressIndicator(),
        },
      ),
    );
  }
}
