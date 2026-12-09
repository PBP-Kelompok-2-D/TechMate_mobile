import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/troubleshooting_models.dart';
import 'package:techmate_mobile/routes/troubleshooting_detail_page.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';
import 'package:techmate_mobile/services/troubleshooting_api.dart';
import 'package:techmate_mobile/widgets/auth_guard.dart';
import 'package:techmate_mobile/widgets/bottom_nav.dart';
import 'package:techmate_mobile/widgets/troubleshooting_badges.dart';

class TroubleshootingPage extends StatefulWidget {
  const TroubleshootingPage({super.key});

  @override
  State<TroubleshootingPage> createState() => _TroubleshootingPageState();
}

class _TroubleshootingPageState extends State<TroubleshootingPage> {
  static const _accent = Color(0xFFEA580C);
  static const _cardColor = Color(0xFF0B1C2D);

  final _searchController = TextEditingController();
  List<TroubleshootingArticle> _articles = [];
  bool _isLoading = true;
  String? _errorMessage;

  String? _selectedDevice;
  String? _selectedCategory;
  bool _bookmarkedOnly = false;

  @override
  void initState() {
    super.initState();
    _fetchArticles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchArticles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final token = context.read<AuthState>().token;
      final list = await context.read<ApiClient>().getTroubleshootingArticles(
        query: _searchController.text,
        device: _selectedDevice,
        category: _selectedCategory,
        bookmarkedOnly: _bookmarkedOnly,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _articles = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat panduan: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleBookmarkFilter() async {
    if (!_bookmarkedOnly) {
      if (!await ensureLoggedIn(context)) return;
      if (!mounted) return;
    }
    setState(() => _bookmarkedOnly = !_bookmarkedOnly);
    await _fetchArticles();
  }

  Future<void> _toggleBookmark(int index) async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final article = _articles[index];
    final token = context.read<AuthState>().token!;
    try {
      final isBookmarked = await context
          .read<ApiClient>()
          .toggleTroubleshootingBookmark(slug: article.slug, token: token);
      if (!mounted) return;
      setState(() {
        if (_bookmarkedOnly && !isBookmarked) {
          _articles.removeAt(index);
        } else {
          _articles[index] = article.copyWith(isBookmarked: isBookmarked);
        }
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isBookmarked ? 'Disimpan ke Bookmark' : 'Dihapus dari Bookmark',
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memproses bookmark: $e')));
    }
  }

  Future<void> _openDetail(TroubleshootingArticle article) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TroubleshootingDetailPage(slug: article.slug),
      ),
    );
    if (mounted) _fetchArticles();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _fetchArticles(),
        decoration: InputDecoration(
          hintText: 'Cari gejala, mis. baterai boros, layar bergaris...',
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: _cardColor,
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white70,
            ),
            onPressed: _fetchArticles,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white12),
          ),
        ),
      ),
    );
  }

  Widget _buildChipRow({
    required Map<String, String> options,
    required String? selected,
    required ValueChanged<String?> onSelected,
  }) {
    final entries = <MapEntry<String?, String>>[
      const MapEntry(null, 'Semua'),
      ...options.entries,
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final entry = entries[index];
          final isSelected = entry.key == selected;
          return ChoiceChip(
            label: Text(entry.value),
            selected: isSelected,
            showCheckmark: false,
            selectedColor: _accent,
            backgroundColor: _cardColor,
            side: BorderSide(color: isSelected ? _accent : Colors.white24),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            onSelected: (_) => onSelected(entry.key),
          );
        },
      ),
    );
  }

  Widget _buildArticleCard(int index) {
    final article = _articles[index];
    return Card(
      color: _cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDetail(article),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        InfoChip(
                          icon: Icons.devices_other_rounded,
                          label: article.deviceTypeLabel,
                        ),
                        InfoChip(
                          icon: Icons.category_rounded,
                          label: article.categoryLabel,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: article.isBookmarked
                        ? 'Hapus dari Bookmark'
                        : 'Simpan ke Bookmark',
                    icon: Icon(
                      article.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: article.isBookmarked
                          ? Colors.amber
                          : Colors.white54,
                    ),
                    onPressed: () => _toggleBookmark(index),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.symptomsPreview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        RecommendationBadge(
                          code: article.recommendation,
                          label: article.recommendationLabel,
                          compact: true,
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.payments_outlined,
                          size: 15,
                          color: Colors.white54,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          article.costRangeLabel,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _fetchArticles,
                child: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchArticles,
      child: _articles.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 80),
                const Icon(
                  Icons.search_off_rounded,
                  size: 48,
                  color: Colors.white38,
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    _bookmarkedOnly
                        ? 'Belum ada panduan yang kamu bookmark.'
                        : 'Tidak ada panduan yang cocok dengan filter.',
                    style: const TextStyle(color: Colors.white60),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: _articles.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${_articles.length} panduan ditemukan',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  );
                }
                return _buildArticleCard(index - 1);
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Troubleshooting',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _cardColor,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: _bookmarkedOnly
                ? 'Tampilkan semua panduan'
                : 'Tampilkan bookmark saja',
            icon: Icon(
              _bookmarkedOnly
                  ? Icons.bookmarks_rounded
                  : Icons.bookmarks_outlined,
              color: _bookmarkedOnly ? Colors.amber : Colors.white,
            ),
            onPressed: _toggleBookmarkFilter,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildChipRow(
            options: TroubleshootingChoices.devices,
            selected: _selectedDevice,
            onSelected: (value) {
              setState(() => _selectedDevice = value);
              _fetchArticles();
            },
          ),
          _buildChipRow(
            options: TroubleshootingChoices.categories,
            selected: _selectedCategory,
            onSelected: (value) {
              setState(() => _selectedCategory = value);
              _fetchArticles();
            },
          ),
          const SizedBox(height: 4),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 4),
    );
  }
}
