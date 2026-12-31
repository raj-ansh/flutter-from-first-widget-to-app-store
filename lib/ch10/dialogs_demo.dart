import 'package:material_ui/material_ui.dart';

enum SortOrder {
  popular('Most popular'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low');

  const SortOrder(this.label);
  final String label;
}

/// Dialogs, a bottom sheet and a menu, each returning a result.
class DialogsDemo extends StatefulWidget {
  const DialogsDemo({super.key});

  @override
  State<DialogsDemo> createState() => _DialogsDemoState();
}

class _DialogsDemoState extends State<DialogsDemo> {
  String _status = 'Nothing chosen yet';
  SortOrder _sort = SortOrder.popular;

  void _show(String status) => setState(() => _status = status);

  // #docregion confirm
  Future<void> _confirmDelete() async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Delete this address?'),
        content: const Text('You can add it again later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // null: the user tapped outside the dialog or pressed back.
    if (!mounted) return;
    _show(delete ?? false ? 'Address deleted' : 'Address kept');
  }
  // #enddocregion confirm

  // #docregion simple
  Future<void> _chooseLanguage() async {
    final language = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Language'),
        children: [
          for (final language in ['English', 'Deutsch', 'Español', 'Français'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, language),
              child: Text(language),
            ),
        ],
      ),
    );
    if (language != null && mounted) _show('Language: $language');
  }
  // #enddocregion simple

  // #docregion sheet
  Future<void> _chooseSort() async {
    final sort = await showModalBottomSheet<SortOrder>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: RadioGroup<SortOrder>(
          groupValue: _sort,
          onChanged: (value) => Navigator.pop(context, value),
          child: Column(
            mainAxisSize: MainAxisSize.min, // only as tall as its content
            children: [
              for (final order in SortOrder.values)
                RadioListTile<SortOrder>(
                  value: order,
                  title: Text(order.label),
                ),
            ],
          ),
        ),
      ),
    );
    if (sort == null || !mounted) return;
    setState(() => _sort = sort);
    _show('Sorted by ${sort.label.toLowerCase()}');
  }
  // #enddocregion sheet

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dialogs and menus'),
        actions: [
          // #docregion menu
          MenuAnchor(
            builder: (context, controller, child) => IconButton(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert),
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
            ),
            menuChildren: [
              MenuItemButton(
                leadingIcon: const Icon(Icons.share),
                onPressed: () => _show('Share chosen'),
                child: const Text('Share'),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.help_outline),
                onPressed: () => _show('Help chosen'),
                child: const Text('Help'),
              ),
            ],
          ),
          // #enddocregion menu
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_status, key: const Key('status')),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _confirmDelete,
            child: const Text('Delete address'),
          ),
          OutlinedButton(
            onPressed: _chooseLanguage,
            child: const Text('Choose language'),
          ),
          OutlinedButton(
            onPressed: _chooseSort,
            child: const Text('Sort products'),
          ),
        ],
      ),
    );
  }
}
