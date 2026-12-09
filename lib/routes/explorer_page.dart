import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/explorer_models.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/explorer_api.dart';
import 'package:techmate_mobile/widgets/bottom_nav.dart';

/// Halaman explorer: daftar laptop dari sumber data explorer (npoint.io),
/// adaptasi mobile dari halaman /explorer di TechMate web.
class ExplorerPage extends StatefulWidget {
  const ExplorerPage({super.key});

  @override
  State<ExplorerPage> createState() => _ExplorerPageState();
}

class _ExplorerPageState extends State<ExplorerPage> {
  List<Laptop> _laptops = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchLaptops();
  }

  Future<void> _fetchLaptops() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final laptops = await context.read<ApiClient>().getLaptops();
      if (!mounted) return;
      setState(() {
        _laptops = laptops;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat laptop: $e';
        _loading = false;
      });
    }
  }

  List<String> _useCases(Laptop laptop) {
    if (laptop.recommendedFor.isEmpty) return [];
    return laptop.recommendedFor
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explorer',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _fetchLaptops,
                        child: const Text('Muat Ulang'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchLaptops,
                  child: _laptops.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(
                              child: Text(
                                'Tidak ada laptop ditemukan.',
                                style: TextStyle(color: Colors.white60),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: _laptops.length,
                          itemBuilder: (context, index) {
                            return _buildLaptopCard(_laptops[index]);
                          },
                        ),
                ),
      bottomNavigationBar: const BottomNav(currentIndex: 1),
    );
  }

  Widget _buildLaptopCard(Laptop laptop) {
    final useCases = _useCases(laptop);

    return Card(
      color: const Color(0xFF0B1C2D),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              laptop.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              laptop.cpu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${laptop.price.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.lightGreenAccent,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildSpecChip(Icons.memory_rounded, '${laptop.ramGb} GB RAM'),
                const SizedBox(width: 8),
                _buildSpecChip(
                    Icons.videogame_asset_rounded, '${laptop.vramGb} GB VRAM'),
                const SizedBox(width: 8),
                _buildSpecChip(Icons.storage_rounded, '${laptop.storageGb} GB'),
              ],
            ),
            if (useCases.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: useCases
                    .map((useCase) => _buildUseCaseTag(useCase))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSpecChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildUseCaseTag(String useCase) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1D4ED8).withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        useCase,
        style: const TextStyle(color: Colors.white70, fontSize: 11),
      ),
    );
  }
}
