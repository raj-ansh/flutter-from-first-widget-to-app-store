import 'package:material_ui/material_ui.dart';

import '../ch17/json_file_store.dart';
import '../ch17/token_store.dart';
import 'data/fake_api.dart';
import 'data/inspection_store.dart';
import 'sitecheck_app.dart';

/// SiteCheck with the fake server, for the catalog. The switch in the
/// corner turns the "network" off and on. Password: inspect.
class SiteCheckDemo extends StatefulWidget {
  const SiteCheckDemo({super.key});

  @override
  State<SiteCheckDemo> createState() => _SiteCheckDemoState();
}

class _SiteCheckDemoState extends State<SiteCheckDemo> {
  final _api = FakeSiteCheckApi(delay: const Duration(milliseconds: 600));
  final _store = InspectionStore(JsonFileStore('sitecheck_demo.json'));

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      SiteCheckApp(api: _api, store: _store, tokens: TokenStore()),
      PositionedDirectional(
        start: 8,
        bottom: 88,
        child: SafeArea(
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_api.online ? Icons.wifi : Icons.wifi_off, size: 20),
                  Switch(
                    value: _api.online,
                    onChanged: (value) => setState(() => _api.online = value),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
