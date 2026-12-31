import 'package:material_ui/material_ui.dart';

/// Fixed-column and maximum-extent grids.
class GridDemo extends StatelessWidget {
  const GridDemo({super.key});

  static const icons = [
    Icons.home,
    Icons.shopping_bag,
    Icons.favorite,
    Icons.local_shipping,
    Icons.receipt_long,
    Icons.support_agent,
    Icons.settings,
    Icons.logout,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Grids')),
      body: Column(
        children: [
          // #docregion count
          SizedBox(
            height: 180,
            child: GridView.count(
              crossAxisCount: 4, // always four columns
              padding: const EdgeInsets.all(12),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final icon in icons)
                  Card.filled(child: Icon(icon, color: colors.primary)),
              ],
            ),
          ),
          // #enddocregion count
          // #docregion extent
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 120, // as many columns as fit
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1, // square cells
              ),
              itemCount: 60,
              itemBuilder: (context, index) => ColoredBox(
                color: Color.lerp(
                  colors.primaryContainer,
                  colors.tertiaryContainer,
                  index / 60,
                )!,
                child: Center(child: Text('${index + 1}')),
              ),
            ),
          ),
          // #enddocregion extent
        ],
      ),
    );
  }
}
