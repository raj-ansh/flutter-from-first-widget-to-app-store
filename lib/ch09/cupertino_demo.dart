import 'package:cupertino_ui/cupertino_ui.dart';

// #docregion tabs
/// An iOS-style app structure: a tab bar with a navigation stack per tab.
class CupertinoShopDemo extends StatelessWidget {
  const CupertinoShopDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bag),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
      tabBuilder: (context, index) => CupertinoTabView(
        builder: (context) =>
            index == 0 ? const _ShopTab() : const _SettingsTab(),
      ),
    );
  }
}
// #enddocregion tabs

class _ShopTab extends StatelessWidget {
  const _ShopTab();

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text('Shop')),
      child: Center(child: Text('Featured products')),
    );
  }
}

// #docregion settings
class _SettingsTab extends StatefulWidget {
  const _SettingsTab();

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Settings')),
      child: SafeArea(
        child: ListView(
          children: [
            CupertinoListSection.insetGrouped(
              header: const Text('ACCOUNT'),
              children: [
                const CupertinoListTile(
                  leading: Icon(CupertinoIcons.person),
                  title: Text('Profile'),
                  trailing: CupertinoListTileChevron(),
                ),
                CupertinoListTile(
                  leading: const Icon(CupertinoIcons.bell),
                  title: const Text('Notifications'),
                  trailing: CupertinoSwitch(
                    value: _notifications,
                    onChanged: (value) =>
                        setState(() => _notifications = value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// #enddocregion settings
