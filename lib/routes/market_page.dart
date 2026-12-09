import 'package:flutter/material.dart';
import 'package:techmate_mobile/models/market.dart';
import 'package:techmate_mobile/widgets/bottom_nav.dart';

class MarketPage extends StatefulWidget {
  static const String routeName = '/market';

  const MarketPage({
    super.key,
    this.initialItems = const [],
    this.onFetchItems,
  });

  final List<Market> initialItems;
  final Future<List<Market>> Function()? onFetchItems;

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  late Future<List<Market>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadItems();
  }

  Future<List<Market>> _loadItems() async {
    if (widget.onFetchItems != null) {
      return widget.onFetchItems!();
    }
    return widget.initialItems;
  }

  Future<void> _refreshItems() async {
    setState(() {
      _itemsFuture = _loadItems();
    });
    await _itemsFuture;
  }

  String _formatPrice(int price) {
    return 'Rp $price';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshItems,
        child: FutureBuilder<List<Market>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Gagal memuat data: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _refreshItems,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final items = snapshot.data ?? const <Market>[];
            if (items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Belum ada item di market.')),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final Market item = items[index];
                final String title = (item.name != null && item.name!.isNotEmpty)
                    ? item.name!
                    : 'Item #${item.id ?? index + 1}';

                return Card(
                  child: ListTile(
                    title: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: item.description.isNotEmpty
                        ? Text(
                            item.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    trailing: Text(
                      _formatPrice(item.price),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        MarketDetailPage.routeName,
                        arguments: item,
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 3),
    );
  }
}

class MarketDetailPage extends StatelessWidget {
  static const String routeName = '/market/detail';

  const MarketDetailPage({
    super.key,
    required this.item,
  });

  final Market item;

  @override
  Widget build(BuildContext context) {
    final String title = (item.name != null && item.name!.isNotEmpty)
        ? item.name!
        : 'Detail Item';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.id != null) ...[
              Text('ID: ${item.id}'),
              const SizedBox(height: 8),
            ],
            Text(
              'Harga: Rp ${item.price}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              item.description.isNotEmpty
                  ? item.description
                  : 'Tidak ada deskripsi.',
            ),
          ],
        ),
      ),
    );
  }
}
