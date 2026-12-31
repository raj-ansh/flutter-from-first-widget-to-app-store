import 'package:material_ui/material_ui.dart';

import 'orders.dart';

typedef Line = ({String name, int quantity, int priceCents});

const invoiceLines = <Line>[
  (name: 'Wireless Earbuds', quantity: 1, priceCents: 4999),
  (name: 'USB-C Cable (2 m)', quantity: 3, priceCents: 1299),
  (name: 'Desk Lamp', quantity: 1, priceCents: 3450),
];

/// A simple invoice drawn with [Table].
class InvoiceTable extends StatelessWidget {
  const InvoiceTable({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget cell(String text, {bool header = false, bool right = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            text,
            textAlign: right ? TextAlign.right : TextAlign.left,
            style: header ? theme.textTheme.labelLarge : null,
          ),
        );

    // #docregion table
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(), // takes the remaining width
        1: IntrinsicColumnWidth(), // as wide as its widest cell
        2: FixedColumnWidth(96),
      },
      border: TableBorder(
        horizontalInside: BorderSide(color: theme.dividerColor),
      ),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          children: [
            cell('Item', header: true),
            cell('Qty', header: true, right: true),
            cell('Price', header: true, right: true),
          ],
        ),
        for (final line in invoiceLines)
          TableRow(
            children: [
              cell(line.name),
              cell('${line.quantity}', right: true),
              cell(money(line.quantity * line.priceCents), right: true),
            ],
          ),
      ],
    );
    // #enddocregion table
  }
}

/// A sortable, selectable table of orders.
class OrdersTable extends StatefulWidget {
  const OrdersTable({super.key});

  @override
  State<OrdersTable> createState() => _OrdersTableState();
}

class _OrdersTableState extends State<OrdersTable> {
  // #docregion sort
  int _sortColumn = 0;
  bool _ascending = true;
  final _selected = <int>{};

  List<Order> get _sorted {
    final orders = [...sampleOrders];
    int compare(Order a, Order b) => switch (_sortColumn) {
      0 => a.id.compareTo(b.id),
      1 => a.customer.compareTo(b.customer),
      _ => a.totalCents.compareTo(b.totalCents),
    };
    orders.sort((a, b) => _ascending ? compare(a, b) : compare(b, a));
    return orders;
  }

  void _sort(int column, bool ascending) => setState(() {
    _sortColumn = column;
    _ascending = ascending;
  });
  // #enddocregion sort

  @override
  Widget build(BuildContext context) {
    // #docregion datatable
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // wide tables scroll sideways
      child: DataTable(
        sortColumnIndex: _sortColumn,
        sortAscending: _ascending,
        columns: [
          DataColumn(label: const Text('Order'), onSort: _sort),
          DataColumn(label: const Text('Customer'), onSort: _sort),
          DataColumn(label: const Text('Total'), numeric: true, onSort: _sort),
        ],
        rows: [
          for (final order in _sorted)
            DataRow(
              selected: _selected.contains(order.id),
              onSelectChanged: (selected) => setState(
                () => selected ?? false
                    ? _selected.add(order.id)
                    : _selected.remove(order.id),
              ),
              cells: [
                DataCell(Text('#${order.id}')),
                DataCell(Text(order.customer)),
                DataCell(Text(money(order.totalCents))),
              ],
            ),
        ],
      ),
    );
    // #enddocregion datatable
  }
}

class TablesDemo extends StatelessWidget {
  const TablesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tables')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [InvoiceTable(), SizedBox(height: 24), OrdersTable()],
      ),
    );
  }
}
