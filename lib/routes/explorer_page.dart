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

  // Filter aktif — meniru form filter di halaman /explorer versi web.
  int? _minRam;
  int? _minStorage;
  int? _minVram;
  String _useCase = '';

  bool get _hasActiveFilters =>
      _minRam != null ||
      _minStorage != null ||
      _minVram != null ||
      _useCase.isNotEmpty;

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
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list_rounded,
              color: _hasActiveFilters
                  ? Colors.lightBlueAccent
                  : Colors.white70,
            ),
            tooltip: 'Filter',
            onPressed: _showFilterSheet,
          ),
        ],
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
              : _buildResults(),
      bottomNavigationBar: const BottomNav(currentIndex: 1),
    );
  }

  Widget _buildResults() {
    final laptops = filterLaptops(
      _laptops,
      minRamGb: _minRam,
      minStorageGb: _minStorage,
      minVramGb: _minVram,
      useCase: _useCase,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            '${laptops.length} laptop ditemukan.',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _fetchLaptops,
            child: laptops.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 100),
                      Center(
                        child: Text(
                          _laptops.isEmpty
                              ? 'Tidak ada laptop ditemukan.'
                              : 'Tidak ada laptop yang cocok dengan filter.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: laptops.length,
                    itemBuilder: (context, index) {
                      return _buildLaptopCard(laptops[index]);
                    },
                  ),
          ),
        ),
      ],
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

  /// Bottom sheet filter — padanan mobile dari form filter /explorer di web.
  void _showFilterSheet() {
    int? minRam = _minRam;
    int? minStorage = _minStorage;
    int? minVram = _minVram;
    String useCase = _useCase;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0B1C2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filter Laptop',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildFilterDropdown<int>(
                      label: 'RAM',
                      value: minRam,
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Any'),
                        ),
                        ...[4, 8, 16, 32, 64].map(
                          (v) => DropdownMenuItem<int>(
                            value: v,
                            child: Text('$v GB'),
                          ),
                        ),
                      ],
                      onChanged: (v) => setSheetState(() => minRam = v),
                    ),
                    const SizedBox(height: 10),
                    _buildFilterDropdown<int>(
                      label: 'Storage',
                      value: minStorage,
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Any'),
                        ),
                        ...[256, 512, 1024, 2048].map(
                          (v) => DropdownMenuItem<int>(
                            value: v,
                            child: Text(
                              v == 1024 ? '1 TB' : v == 2048 ? '2 TB' : '$v GB',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setSheetState(() => minStorage = v),
                    ),
                    const SizedBox(height: 10),
                    _buildFilterDropdown<int>(
                      label: 'VRAM',
                      value: minVram,
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Any'),
                        ),
                        ...[0, 2, 4, 6, 8, 16].map(
                          (v) => DropdownMenuItem<int>(
                            value: v,
                            child: Text(
                              v == 0 ? 'No dedicated GPU' : '$v GB',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setSheetState(() => minVram = v),
                    ),
                    const SizedBox(height: 10),
                    _buildFilterDropdown<String>(
                      label: 'Intended Use',
                      value: useCase,
                      items: [
                        const DropdownMenuItem<String>(
                          value: '',
                          child: Text('Any'),
                        ),
                        ...[
                          'Gaming',
                          'Video Editing',
                          'Graphic Design',
                          'Programming',
                          'Office',
                          'Student',
                        ].map(
                          (v) => DropdownMenuItem<String>(
                            value: v,
                            child: Text(v),
                          ),
                        ),
                      ],
                      onChanged: (v) => setSheetState(() => useCase = v ?? ''),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => setSheetState(() {
                            minRam = null;
                            minStorage = null;
                            minVram = null;
                            useCase = '';
                          }),
                          child: const Text('Reset'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _minRam = minRam;
                              _minStorage = minStorage;
                              _minVram = minVram;
                              _useCase = useCase;
                            });
                            Navigator.pop(sheetContext);
                          },
                          child: const Text('Terapkan'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      dropdownColor: const Color(0xFF0B1C2D),
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF001920),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }
}
