import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

// #docregion action
/// A dialog button in the style of the current platform.
Widget adaptiveAction({
  required BuildContext context,
  required VoidCallback onPressed,
  required Widget child,
  bool destructive = false,
}) {
  return switch (Theme.of(context).platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => CupertinoDialogAction(
      onPressed: onPressed,
      isDestructiveAction: destructive,
      child: child,
    ),
    _ => TextButton(onPressed: onPressed, child: child),
  };
}
// #enddocregion action

/// Controls that look native on each platform.
class AdaptiveControlsDemo extends StatefulWidget {
  const AdaptiveControlsDemo({super.key});

  @override
  State<AdaptiveControlsDemo> createState() => _AdaptiveControlsDemoState();
}

class _AdaptiveControlsDemoState extends State<AdaptiveControlsDemo> {
  bool _notifications = true;
  String _status = 'Nothing deleted';

  // #docregion dialog
  Future<void> _confirmDelete() async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Delete draft?'),
        content: const Text('The draft order cannot be restored.'),
        actions: [
          adaptiveAction(
            context: context,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          adaptiveAction(
            context: context,
            destructive: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) setState(() => _status = 'Draft deleted');
  }
  // #enddocregion dialog

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adaptive controls')),
      body: ListView(
        children: [
          // #docregion controls
          SwitchListTile.adaptive(
            title: const Text('Order notifications'),
            value: _notifications,
            onChanged: (value) => setState(() => _notifications = value),
          ),
          const ListTile(
            title: Text('Syncing orders'),
            trailing: CircularProgressIndicator.adaptive(),
          ),
          // #enddocregion controls
          ListTile(
            title: const Text('Delete draft'),
            subtitle: Text(_status, key: const Key('status')),
            onTap: _confirmDelete,
          ),
        ],
      ),
    );
  }
}
