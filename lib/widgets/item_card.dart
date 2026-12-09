import 'package:flutter/material.dart';
import 'package:techmate_mobile/routes/explorer_page.dart';
import 'package:techmate_mobile/routes/forum_page.dart';
import 'package:techmate_mobile/routes/market_page.dart';
import 'package:techmate_mobile/routes/menu.dart';
import 'package:techmate_mobile/routes/troubleshooting_page.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Kamu menekan menu ${item.title}!'),
              ),
            );

          if (item.title == 'Tech Forum') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ForumPage(),
              ),
            );
          } else if (item.title == 'Devices') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ExplorerPage(),
              ),
            );
          } else if (item.title == 'Troubleshoot') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TroubleshootingPage(),
              ),
            );
          } else if (item.title == 'Market') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MarketPage(),
              ),
            );
          }
          // Tambahkan navigator lainnya disini ya, pakai else if kayak 
          // else if (item.title == 'Nama Page') {
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Icon(
                  item.icon,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}