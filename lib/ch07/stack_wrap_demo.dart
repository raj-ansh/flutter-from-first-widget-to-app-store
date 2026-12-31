import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: StackWrapDemo()));

// #docregion badge
/// An icon with a count badge in its top-right corner.
class BadgeIcon extends StatelessWidget {
  const BadgeIcon({super.key, required this.icon, required this.count});

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none, // allow the badge to extend past the icon
      children: [
        Icon(icon, size: 32),
        if (count > 0)
          Positioned(
            right: -6,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
      ],
    );
  }
}
// #enddocregion badge

class StackWrapDemo extends StatefulWidget {
  const StackWrapDemo({super.key});

  @override
  State<StackWrapDemo> createState() => _StackWrapDemoState();
}

class _StackWrapDemoState extends State<StackWrapDemo> {
  int _page = 0;
  final Set<String> _selected = {'Flutter'};

  static const _skills = [
    'Flutter',
    'Dart',
    'Firebase',
    'REST',
    'GraphQL',
    'Testing',
    'CI/CD',
    'Animations',
    'Accessibility',
    'SQLite',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stack and Wrap'),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: BadgeIcon(icon: Icons.notifications_none, count: 7),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // #docregion overlay
          SizedBox(
            height: 160,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Colors.blueGrey),
                const Center(
                  child: Icon(Icons.landscape, size: 64, color: Colors.white70),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.black54,
                    child: const Text(
                      'Caption on top of the image',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // #enddocregion overlay
          const SizedBox(height: 16),
          // #docregion indexed
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Details')),
              ButtonSegment(value: 1, label: Text('Reviews')),
            ],
            selected: {_page},
            onSelectionChanged: (s) => setState(() => _page = s.first),
          ),
          IndexedStack(
            index: _page, // shows one child but keeps all of them alive
            children: const [
              ListTile(title: Text('Details page')),
              ListTile(title: Text('Reviews page')),
            ],
          ),
          // #enddocregion indexed
          const SizedBox(height: 16),
          // #docregion wrap
          Wrap(
            spacing: 8, // horizontal gap
            runSpacing: 4, // gap between lines
            children: [
              for (final skill in _skills)
                FilterChip(
                  label: Text(skill),
                  selected: _selected.contains(skill),
                  onSelected: (on) => setState(
                    () => on ? _selected.add(skill) : _selected.remove(skill),
                  ),
                ),
            ],
          ),
          // #enddocregion wrap
        ],
      ),
    );
  }
}
