import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

// #docregion rule
/// The help pages ship inside the app; everything else is the web.
bool staysInApp(Uri uri) => uri.isScheme('file') || uri.isScheme('about');
// #enddocregion rule

// #docregion page
/// Bundled HTML help pages. Links to other sites open in the browser.
class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key, required this.openExternally});

  final Future<bool> Function(Uri uri) openExternally;

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  late final WebViewController _controller;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    // JavaScript stays off (the default): these pages don't need it.
    _controller = WebViewController()
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (percent) => setState(() => _progress = percent),
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            if (staysInApp(uri)) return NavigationDecision.navigate;
            widget.openExternally(uri);
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadFlutterAsset('assets/help/index.html');
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false, // Back walks the page history first
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      if (await _controller.canGoBack()) {
        await _controller.goBack();
      } else if (context.mounted) {
        Navigator.pop(context);
      }
    },
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Help center'),
        bottom: _progress < 100
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(value: _progress / 100),
              )
            : null,
      ),
      body: WebViewWidget(controller: _controller),
    ),
  );
}
// #enddocregion page
