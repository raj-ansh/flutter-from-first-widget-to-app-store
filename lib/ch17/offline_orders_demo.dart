import 'package:material_ui/material_ui.dart';

import '../ch15/data/order_repository.dart';
import '../ch15/mvvm/orders_view.dart';
import '../ch16/http_repositories.dart';
import '../ch16/network_demos.dart';
import 'cached_orders_api.dart';
import 'orders_database.dart';

// #docregion wiring
/// Chapter 15's orders screen over HTTP (Chapter 16), now with a cache:
/// stop the local server and the last list is still shown.
class OfflineOrdersDemo extends StatefulWidget {
  const OfflineOrdersDemo({super.key});

  @override
  State<OfflineOrdersDemo> createState() => _OfflineOrdersDemoState();
}

class _OfflineOrdersDemoState extends State<OfflineOrdersDemo> {
  late final Future<OrdersDatabase> _db = OrdersDatabase.open();

  @override
  void dispose() {
    _db.then((db) => db.close()).ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _db,
    builder: (context, snapshot) => switch (snapshot) {
      AsyncSnapshot(:final OrdersDatabase data) => NetworkDemo(
        builder: (client) => MvvmOrdersScreen(
          repository: ApiOrderRepository(
            CachedOrdersApi(HttpOrdersApi(client), data),
          ),
        ),
      ),
      AsyncSnapshot(:final Object error) => Center(child: Text('$error')),
      _ => const Center(child: CircularProgressIndicator()),
    },
  );
}
// #enddocregion wiring
