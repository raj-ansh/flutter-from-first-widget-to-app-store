import 'package:material_ui/material_ui.dart';

enum Delivery {
  standard('Standard (3 to 5 days)'),
  express('Express (next day)'),
  pickup('Pick up in store');

  const Delivery(this.label);
  final String label;
}

enum ShirtSize { s, m, l, xl }

const countries = ['Australia', 'Canada', 'Germany', 'India', 'Japan', 'USA'];

/// Checkboxes, switches, radio buttons, sliders, chips and a dropdown menu.
class SelectionControlsDemo extends StatefulWidget {
  const SelectionControlsDemo({super.key});

  @override
  State<SelectionControlsDemo> createState() => _SelectionControlsDemoState();
}

class _SelectionControlsDemoState extends State<SelectionControlsDemo> {
  bool _newsletter = false;
  bool _giftWrap = false;
  Delivery _delivery = Delivery.standard;
  double _budget = 50;
  RangeValues _priceRange = const RangeValues(20, 80);
  ShirtSize _size = ShirtSize.m;
  String? _country;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selection controls')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // #docregion checkbox
          CheckboxListTile(
            title: const Text('Send me the newsletter'),
            subtitle: const Text('About one email a month'),
            value: _newsletter,
            onChanged: (value) => setState(() => _newsletter = value ?? false),
          ),
          // #enddocregion checkbox
          // #docregion switch
          SwitchListTile(
            title: const Text('Gift wrap'),
            value: _giftWrap,
            onChanged: (value) => setState(() => _giftWrap = value),
          ),
          // #enddocregion switch
          const Divider(),
          // #docregion radio
          RadioGroup<Delivery>(
            groupValue: _delivery,
            onChanged: (value) {
              if (value != null) setState(() => _delivery = value);
            },
            child: Column(
              children: [
                for (final option in Delivery.values)
                  RadioListTile<Delivery>(
                    value: option,
                    title: Text(option.label),
                  ),
              ],
            ),
          ),
          // #enddocregion radio
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // #docregion slider
                Text('Budget: \$${_budget.round()}'),
                Slider(
                  value: _budget,
                  max: 200,
                  divisions: 20, // snap to steps of 10
                  label: '\$${_budget.round()}',
                  onChanged: (value) => setState(() => _budget = value),
                ),
                RangeSlider(
                  values: _priceRange,
                  max: 100,
                  divisions: 10,
                  labels: RangeLabels(
                    '\$${_priceRange.start.round()}',
                    '\$${_priceRange.end.round()}',
                  ),
                  onChanged: (values) => setState(() => _priceRange = values),
                ),
                // #enddocregion slider
                const SizedBox(height: 8),
                // #docregion chips
                Wrap(
                  spacing: 8,
                  children: [
                    for (final size in ShirtSize.values)
                      ChoiceChip(
                        label: Text(size.name.toUpperCase()),
                        selected: _size == size,
                        onSelected: (_) => setState(() => _size = size),
                      ),
                  ],
                ),
                // #enddocregion chips
                const SizedBox(height: 16),
                // #docregion dropdown
                DropdownMenu<String>(
                  label: const Text('Country'),
                  initialSelection: _country,
                  enableFilter: true, // typing narrows the list
                  requestFocusOnTap: true, // allow typing on mobile too
                  expandedInsets: EdgeInsets.zero, // as wide as its parent
                  onSelected: (value) => setState(() => _country = value),
                  dropdownMenuEntries: [
                    for (final country in countries)
                      DropdownMenuEntry(value: country, label: country),
                  ],
                ),
                // #enddocregion dropdown
                const SizedBox(height: 16),
                Text(
                  'Newsletter: $_newsletter, gift wrap: $_giftWrap, '
                  'delivery: ${_delivery.name}, size: ${_size.name}, '
                  'country: ${_country ?? '-'}',
                  key: const Key('summary'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
