import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ch09/orders.dart' show money;
import 'cart_model.dart';
import 'lifting_state.dart' show QuantityStepper;

// #docregion screen
/// The cart. The screen itself never rebuilds; the two widgets that show
/// cart data each listen to the cart on their own.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: const CartLines(),
      bottomNavigationBar: const CartTotalBar(),
    );
  }
}
// #enddocregion screen

// #docregion watch
class CartLines extends StatelessWidget {
  const CartLines({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: rebuild whenever the cart notifies.
    final cart = context.watch<CartModel>();
    if (cart.isEmpty) {
      return const Center(child: Text('Your cart is empty'));
    }
    return ListView(
      children: [
        for (final line in cart.lines)
          ListTile(
            key: ValueKey(line.product.id),
            title: Text(line.product.name),
            subtitle: Text(money(line.totalCents)),
            trailing: QuantityStepper(
              value: line.quantity,
              onChanged: (n) => cart.setQuantity(line.product, n),
            ),
          ),
      ],
    );
  }
}
// #enddocregion watch

// #docregion consumer
class CartTotalBar extends StatelessWidget {
  const CartTotalBar({super.key});

  void _placeOrder(BuildContext context) {
    final cart = context.read<CartModel>();
    final messenger = ScaffoldMessenger.of(context); // before leaving
    final count = cart.count;
    cart.clear();
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Order placed: ${itemCount(count)}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        // Consumer rebuilds only its builder; child is built once.
        child: Consumer<CartModel>(
          builder: (context, cart, child) => Row(
            children: [
              Expanded(
                child: Text(
                  'Total ${money(cart.totalCents)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              FilledButton(
                onPressed: cart.isEmpty ? null : () => _placeOrder(context),
                child: child,
              ),
            ],
          ),
          child: const Text('Place order'),
        ),
      ),
    );
  }
}
// #enddocregion consumer
