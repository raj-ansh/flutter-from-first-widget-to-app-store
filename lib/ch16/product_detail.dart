import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import 'api_exception.dart';

// #docregion detail
class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.productId,
    required this.load,
  });

  final String productId;
  final Future<Product> Function(String id) load;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  // Created once, not in build(): every build would start a new request.
  late Future<Product> _product = widget.load(widget.productId);

  void _retry() {
    setState(() {
      // A block body: "() => _product = ..." would return the Future,
      // and setState() rejects callbacks that return one.
      _product = widget.load(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product')),
      body: FutureBuilder<Product>(
        future: _product,
        builder: (context, snapshot) => switch (snapshot) {
          // Waiting: first load, or a retry (old data may still be there).
          AsyncSnapshot(connectionState: ConnectionState.waiting) =>
            const Center(child: CircularProgressIndicator()),
          AsyncSnapshot(:final Product data) => ListTile(
            title: Text(data.name),
            subtitle: Text('${data.formattedPrice} · ${data.category}'),
          ),
          AsyncSnapshot(:final ApiException error) => _Failure(
            message: userMessage(error),
            onRetry: _retry,
          ),
          AsyncSnapshot() => _Failure(
            message: 'Something went wrong.',
            onRetry: _retry,
          ),
        },
      ),
    );
  }
}
// #enddocregion detail

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
