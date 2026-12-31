import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: CustomLayoutDemo()));

// #docregion delegate
enum _Slot { label, value }

/// Lays out a label and a value on one line when they fit, and stacks the
/// value under the label when they do not.
class _LabelValueDelegate extends MultiChildLayoutDelegate {
  _LabelValueDelegate({required this.gap});

  final double gap;

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints.loose(size);
    final labelSize = layoutChild(_Slot.label, loose);
    final valueSize = layoutChild(_Slot.value, loose);

    final fitsOnOneLine = labelSize.width + gap + valueSize.width <= size.width;
    positionChild(_Slot.label, Offset.zero);
    positionChild(
      _Slot.value,
      fitsOnOneLine
          ? Offset(size.width - valueSize.width, 0) // right-aligned
          : Offset(0, labelSize.height + 4), // on the next line
    );
  }

  @override
  bool shouldRelayout(_LabelValueDelegate oldDelegate) =>
      gap != oldDelegate.gap;
}
// #enddocregion delegate

// #docregion widget
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    // CustomMultiChildLayout cannot size itself from its children, so we
    // give it a height that is large enough for the two-line case.
    return SizedBox(
      height: 44,
      child: CustomMultiChildLayout(
        delegate: _LabelValueDelegate(gap: 12),
        children: [
          LayoutId(
            id: _Slot.label,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          LayoutId(
            id: _Slot.value,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
// #enddocregion widget

class CustomLayoutDemo extends StatelessWidget {
  const CustomLayoutDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom layout')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            LabelValueRow(label: 'Order', value: '#1042'),
            LabelValueRow(
              label: 'Delivery address',
              value: '221B Baker Street, London NW1 6XE',
            ),
          ],
        ),
      ),
    );
  }
}
