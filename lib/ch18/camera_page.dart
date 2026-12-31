import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

// #docregion camera
/// An in-app viewfinder. Returns the photo with Navigator.pop.
class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({super.key});

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  Future<void> _start() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'This device has no camera.');
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false, // photos only: no microphone prompt
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = switch (e.code) {
          'CameraAccessDenied' ||
          'CameraAccessDeniedWithoutPrompt' => 'Camera access is off.',
          _ => e.description ?? e.code,
        },
      );
    }
  }

  // The camera belongs to whoever is in front: let it go when the app
  // leaves the screen, and take it back on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state == AppLifecycleState.inactive && controller != null) {
      _controller = null;
      controller.dispose();
    } else if (state == AppLifecycleState.resumed && controller == null) {
      _start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final photo = await _controller?.takePicture();
    if (mounted && photo != null) Navigator.pop(context, photo);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Photograph the item')),
    body: Center(
      child: switch ((_controller, _error)) {
        (_, final String error) => Text(error),
        (final CameraController c, _) => CameraPreview(c),
        _ => const CircularProgressIndicator(),
      },
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Take photo',
      onPressed: _controller == null ? null : _capture,
      child: const Icon(Icons.camera_alt),
    ),
  );
}
// #enddocregion camera
