import 'package:material_ui/material_ui.dart';

/// A box that reports the gestures it recognizes, and can be dragged.
class GestureLab extends StatefulWidget {
  const GestureLab({super.key});

  @override
  State<GestureLab> createState() => _GestureLabState();
}

class _GestureLabState extends State<GestureLab> {
  String _last = 'Tap, double-tap, long-press or drag the box';
  Offset _offset = Offset.zero;

  void _log(String message) => setState(() => _last = message);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Gestures')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_last, key: const Key('gesture-log')),
          ),
          Expanded(
            child: Center(
              child: Transform.translate(
                offset: _offset,
                // #docregion detector
                child: GestureDetector(
                  onTap: () => _log('Tap'),
                  onDoubleTap: () => _log('Double tap'),
                  onLongPress: () => _log('Long press'),
                  onPanUpdate: (details) =>
                      setState(() => _offset += details.delta),
                  onPanEnd: (details) {
                    final speed = details.velocity.pixelsPerSecond.distance;
                    _log('Released at ${speed.round()} px/s');
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'Drag me',
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                ),
                // #enddocregion detector
              ),
            ),
          ),
        ],
      ),
    );
  }
}
