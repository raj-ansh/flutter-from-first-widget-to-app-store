import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch09/orders.dart' show money;

// #docregion stepper
/// A quantity control without state of its own: the parent owns the value
/// and is told when the user wants to change it.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease',
          icon: const Icon(Icons.remove),
          // A null callback disables the button.
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            semanticsLabel: 'Quantity $value',
          ),
        ),
        IconButton(
          tooltip: 'Increase',
          icon: const Icon(Icons.add),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}
// #enddocregion stepper

// #docregion lifted
/// Two widgets need the quantity: the stepper changes it and the total
/// shows it. So it lives in their closest common ancestor.
class OrderLineEditor extends StatefulWidget {
  const OrderLineEditor({super.key, required this.product});

  final Product product;

  @override
  State<OrderLineEditor> createState() => _OrderLineEditorState();
}

class _OrderLineEditorState extends State<OrderLineEditor> {
  int _quantity = 1; // the state, lifted out of the stepper

  @override
  Widget build(BuildContext context) {
    final total = widget.product.priceCents * _quantity;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Row(
              children: [
                QuantityStepper(
                  value: _quantity,
                  min: 1,
                  onChanged: (value) => setState(() => _quantity = value),
                ),
                const Spacer(),
                Text(
                  money(total),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion lifted

class LiftingStateDemo extends StatelessWidget {
  const LiftingStateDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lifting state up')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final product in sampleProducts.take(3))
            OrderLineEditor(product: product),
        ],
      ),
    );
  }
}
