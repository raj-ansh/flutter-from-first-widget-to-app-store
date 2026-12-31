import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// A short clip that stands in for a real "how returns work" video.
final sampleClip = Uri.parse(
  'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
);

// #docregion video
class TutorialVideoPage extends StatefulWidget {
  const TutorialVideoPage({super.key, required this.url});

  final Uri url;

  @override
  State<TutorialVideoPage> createState() => _TutorialVideoPageState();
}

class _TutorialVideoPageState extends State<TutorialVideoPage> {
  late final _controller = VideoPlayerController.networkUrl(widget.url);
  late final Future<void> _ready = _controller.initialize();

  @override
  void dispose() {
    _controller.dispose(); // releases the native player
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('How returns work')),
    body: Center(
      child: FutureBuilder(
        future: _ready,
        builder: (context, snapshot) => switch (snapshot) {
          AsyncSnapshot(
            connectionState: ConnectionState.done,
            hasError: false,
          ) =>
            AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  VideoPlayer(_controller),
                  VideoProgressIndicator(_controller, allowScrubbing: true),
                ],
              ),
            ),
          AsyncSnapshot(hasError: true) => const Text(
            'The video could not be loaded.',
          ),
          _ => const CircularProgressIndicator(),
        },
      ),
    ),
    floatingActionButton: ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, _) => FloatingActionButton(
        tooltip: value.isPlaying ? 'Pause' : 'Play',
        onPressed: value.isInitialized
            ? (value.isPlaying ? _controller.pause : _controller.play)
            : null,
        child: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
      ),
    ),
  );
}
// #enddocregion video
