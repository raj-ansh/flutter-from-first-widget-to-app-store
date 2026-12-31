import 'package:material_ui/material_ui.dart';

import '../data/order_repository.dart';
import '../data/orders_api.dart';
import '../domain/order.dart';
import '../shared/order_widgets.dart';
import 'orders_view_model.dart';

// #docregion view
/// The view: displays the view model's state and forwards user actions.
/// It contains no logic of its own.
class OrdersView extends StatelessWidget {
  const OrdersView({super.key, required this.viewModel});

  final OrdersViewModel viewModel;

  Future<void> _ship(BuildContext context, Order order) async {
    final shipped = await viewModel.ship(order);
    if (!shipped && context.mounted) showShipFailed(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders (MVVM)')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.hasError) {
            return ErrorRetry(onRetry: viewModel.load);
          }
          return OrderList(
            orders: viewModel.orders,
            onShip: (order) => _ship(context, order),
          );
        },
      ),
    );
  }
}
// #enddocregion view

// #docregion wiring
/// Creates the view model with its repository, starts loading, and
/// disposes it with the screen.
class MvvmOrdersScreen extends StatefulWidget {
  const MvvmOrdersScreen({super.key, this.repository});

  /// Defaults to the repository over the fake server.
  final OrderRepository? repository;

  @override
  State<MvvmOrdersScreen> createState() => _MvvmOrdersScreenState();
}

class _MvvmOrdersScreenState extends State<MvvmOrdersScreen> {
  late final _viewModel = OrdersViewModel(
    widget.repository ?? ApiOrderRepository(FakeOrdersApi()),
  )..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OrdersView(viewModel: _viewModel);
}
// #enddocregion wiring
