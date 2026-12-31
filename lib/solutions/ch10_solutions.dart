import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch10/shop_router/app_router.dart' show shopRedirect;
import '../ch10/shop_router/auth.dart';
import '../ch10/shop_router/shop_pages.dart'
    show AccountScreen, LoginScreen, NotFoundScreen;

// Exercise 10.1 ---------------------------------------------------------

// #docregion confirm
/// Asks before removing [name]. Returns true only when the user confirms:
/// tapping outside the dialog, or the back button, returns null, which
/// counts as "keep it".
Future<bool> confirmRemove(BuildContext context, String name) async {
  final remove = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Remove from cart?'),
      content: Text('$name will be removed from your cart.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  return remove ?? false;
}
// #enddocregion confirm

/// A cart with a remove button on every line.
class CartPage extends StatefulWidget {
  const CartPage({super.key, required this.initialItems});

  final List<Product> initialItems;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late final _items = [...widget.initialItems];

  // #docregion remove
  Future<void> _remove(Product product) async {
    final remove = await confirmRemove(context, product.name);
    if (!mounted) return;
    if (remove) setState(() => _items.remove(product));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          remove ? 'Removed ${product.name}' : 'Kept ${product.name}',
        ),
      ),
    );
  }
  // #enddocregion remove

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cart (${_items.length})')),
      body: ListView(
        children: [
          for (final product in _items)
            ListTile(
              title: Text(product.name),
              subtitle: Text(product.formattedPrice),
              trailing: IconButton(
                tooltip: 'Remove ${product.name}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _remove(product),
              ),
            ),
        ],
      ),
    );
  }
}

// Exercises 10.3 and 10.5 -----------------------------------------------

// #docregion checkout-state
/// The cart and the answers given so far in the checkout.
class CheckoutState extends ChangeNotifier {
  final _cart = <Product>[];
  String? _address;
  String? _payment;

  List<Product> get cart => List.unmodifiable(_cart);
  String? get address => _address;
  String? get payment => _payment;

  void add(Product product) {
    _cart.add(product);
    notifyListeners();
  }

  void setAddress(String address) {
    _address = address;
    notifyListeners();
  }

  void setPayment(String payment) {
    _payment = payment;
    notifyListeners();
  }

  /// Empties the cart and forgets the payment method; the address is
  /// kept for the next order.
  void placeOrder() {
    _cart.clear();
    _payment = null;
    notifyListeners();
  }
}
// #enddocregion checkout-state

// #docregion checkout-redirect
/// The checkout rules, as a pure function like `shopRedirect`. Returns
/// where to go instead, or null to allow the location.
String? checkoutRedirect({
  required String path,
  required bool cartEmpty,
  required bool hasAddress,
  required bool hasPayment,
}) {
  if (!path.startsWith('/checkout')) return null;
  if (cartEmpty) return '/catalog';
  if (path == '/checkout') return '/checkout/address';
  // Each step needs the steps before it. Send the user to the first
  // step that is still missing.
  final needsAddress =
      path == '/checkout/payment' || path == '/checkout/review';
  if (needsAddress && !hasAddress) return '/checkout/address';
  if (path == '/checkout/review' && !hasPayment) return '/checkout/payment';
  return null;
}
// #enddocregion checkout-redirect

// #docregion named-router
GoRouter createNamedShopRouter(
  AuthState auth,
  CheckoutState checkout, {
  String initialLocation = '/catalog',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    // Either object changing can change a redirect's answer.
    refreshListenable: Listenable.merge([auth, checkout]),
    redirect: (context, state) =>
        shopRedirect(signedIn: auth.signedIn, location: state.uri) ??
        checkoutRedirect(
          path: state.uri.path,
          cartEmpty: checkout.cart.isEmpty,
          hasAddress: checkout.address != null,
          hasPayment: checkout.payment != null,
        ),
    errorBuilder: (context, state) =>
        NotFoundScreen(location: state.uri.toString()),
    routes: [
      GoRoute(
        name: 'login',
        path: '/login',
        builder: (context, state) => LoginScreen(auth: auth),
      ),
      GoRoute(
        name: 'catalog',
        path: '/catalog',
        builder: (context, state) => NamedCatalogScreen(checkout: checkout),
        routes: [
          GoRoute(
            name: 'product',
            path: 'product/:id',
            builder: (context, state) => CartProductScreen(
              id: state.pathParameters['id']!,
              checkout: checkout,
            ),
          ),
        ],
      ),
      GoRoute(
        name: 'account',
        path: '/account',
        builder: (context, state) => AccountScreen(auth: auth),
      ),
      // #enddocregion named-router
      // #docregion checkout-routes
      GoRoute(
        path: '/checkout',
        // No page of its own: checkoutRedirect sends /checkout to a step.
        redirect: (context, state) => null,
        routes: [
          GoRoute(
            name: 'checkout-address',
            path: 'address',
            builder: (context, state) => AddressStep(checkout: checkout),
          ),
          GoRoute(
            name: 'checkout-payment',
            path: 'payment',
            builder: (context, state) => PaymentStep(checkout: checkout),
          ),
          GoRoute(
            name: 'checkout-review',
            path: 'review',
            builder: (context, state) => ReviewStep(checkout: checkout),
          ),
        ],
      ),
      // #enddocregion checkout-routes
      // #docregion named-router
    ],
  );
}
// #enddocregion named-router

class NamedCatalogScreen extends StatelessWidget {
  const NamedCatalogScreen({super.key, required this.checkout});

  final CheckoutState checkout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All products'),
        actions: [
          ListenableBuilder(
            listenable: checkout,
            builder: (context, _) => TextButton(
              onPressed: checkout.cart.isEmpty
                  ? null
                  : () => context.goNamed('checkout-address'),
              child: Text('Checkout (${checkout.cart.length})'),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          for (final product in sampleProducts)
            ListTile(
              title: Text(product.name),
              subtitle: Text(product.formattedPrice),
              // #docregion go-named
              onTap: () => context.goNamed(
                'product',
                pathParameters: {'id': product.id},
              ),
              // #enddocregion go-named
            ),
        ],
      ),
    );
  }
}

class CartProductScreen extends StatelessWidget {
  const CartProductScreen({
    super.key,
    required this.id,
    required this.checkout,
  });

  final String id;
  final CheckoutState checkout;

  @override
  Widget build(BuildContext context) {
    final product = sampleProducts.where((p) => p.id == id).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(product?.name ?? 'Unknown product')),
      body: Center(
        child: product == null
            ? Text('There is no product with ID "$id".')
            : FilledButton(
                onPressed: () {
                  checkout.add(product);
                  context.goNamed('catalog');
                },
                child: Text('Add to cart: ${product.formattedPrice}'),
              ),
      ),
    );
  }
}

// #docregion steps
class AddressStep extends StatefulWidget {
  const AddressStep({super.key, required this.checkout});

  final CheckoutState checkout;

  @override
  State<AddressStep> createState() => _AddressStepState();
}

class _AddressStepState extends State<AddressStep> {
  late final _address = TextEditingController(text: widget.checkout.address);

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('1 of 3: Address')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            TextField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            FilledButton(
              onPressed: () {
                final address = _address.text.trim();
                if (address.isEmpty) return;
                widget.checkout.setAddress(address);
                context.goNamed('checkout-payment');
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion steps

class PaymentStep extends StatelessWidget {
  const PaymentStep({super.key, required this.checkout});

  final CheckoutState checkout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('2 of 3: Payment')),
      body: ListView(
        children: [
          for (final method in ['Card', 'Bank transfer'])
            ListTile(
              title: Text(method),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                checkout.setPayment(method);
                context.goNamed('checkout-review');
              },
            ),
        ],
      ),
    );
  }
}

class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.checkout});

  final CheckoutState checkout;

  @override
  Widget build(BuildContext context) {
    final total = checkout.cart.fold(0, (sum, p) => sum + p.priceCents);
    return Scaffold(
      appBar: AppBar(title: const Text('3 of 3: Review')),
      body: ListView(
        children: [
          for (final product in checkout.cart)
            ListTile(title: Text(product.name)),
          ListTile(title: Text('Deliver to ${checkout.address}')),
          ListTile(title: Text('Pay by ${checkout.payment}')),
          ListTile(
            title: Text(
              'Total \$${total ~/ 100}.'
              '${(total % 100).toString().padLeft(2, '0')}',
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            // #docregion place-order
            child: FilledButton(
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                // The cart is now empty, so the redirect itself moves
                // the user out of the checkout, to /catalog.
                checkout.placeOrder();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Order placed')),
                );
              },
              child: const Text('Place order'),
            ),
            // #enddocregion place-order
          ),
        ],
      ),
    );
  }
}
