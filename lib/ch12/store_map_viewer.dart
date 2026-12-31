import 'package:material_ui/material_ui.dart';

/// A store floor plan that can be panned and zoomed, with double-tap zoom.
class StoreMapViewer extends StatefulWidget {
  const StoreMapViewer({super.key});

  static const zoom = 2.5;

  @override
  State<StoreMapViewer> createState() => _StoreMapViewerState();
}

class _StoreMapViewerState extends State<StoreMapViewer> {
  final _transform = TransformationController();
  Offset _doubleTapPosition = Offset.zero;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  // #docregion double-tap
  void _toggleZoom() {
    if (_transform.value.getMaxScaleOnAxis() > 1) {
      _transform.value = Matrix4.identity();
      return;
    }
    // Scale around the tapped point, so it stays under the finger.
    const s = StoreMapViewer.zoom;
    final p = _doubleTapPosition;
    _transform.value = Matrix4.identity()
      ..translateByDouble(-p.dx * (s - 1), -p.dy * (s - 1), 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }
  // #enddocregion double-tap

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store map'),
        actions: [
          IconButton(
            tooltip: 'Reset zoom',
            icon: const Icon(Icons.zoom_out_map),
            onPressed: () => _transform.value = Matrix4.identity(),
          ),
        ],
      ),
      // #docregion viewer
      body: GestureDetector(
        onDoubleTapDown: (details) =>
            _doubleTapPosition = details.localPosition,
        onDoubleTap: _toggleZoom,
        child: InteractiveViewer(
          transformationController: _transform,
          minScale: 1,
          maxScale: 5,
          // Fill the viewport: an image that has not loaded yet, or the
          // bands beside it, would otherwise receive no gestures.
          child: SizedBox.expand(
            child: Image.asset(
              'assets/images/store_map.png',
              semanticLabel: 'Store floor plan',
            ),
          ),
        ),
      ),
      // #enddocregion viewer
    );
  }
}
