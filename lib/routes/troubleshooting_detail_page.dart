import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/forum_models.dart';
import 'package:techmate_mobile/models/troubleshooting_models.dart';
import 'package:techmate_mobile/routes/forum_detail_page.dart';
import 'package:techmate_mobile/routes/forum_page.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';
import 'package:techmate_mobile/services/forum_api.dart';
import 'package:techmate_mobile/services/troubleshooting_api.dart';
import 'package:techmate_mobile/widgets/auth_guard.dart';
import 'package:techmate_mobile/widgets/troubleshooting_badges.dart';

class TroubleshootingDetailPage extends StatefulWidget {
  final String slug;

  const TroubleshootingDetailPage({super.key, required this.slug});

  @override
  State<TroubleshootingDetailPage> createState() =>
      _TroubleshootingDetailPageState();
}

class _TroubleshootingDetailPageState extends State<TroubleshootingDetailPage> {
  static const _accent = Color(0xFFEA580C);
  static const _cardColor = Color(0xFF0B1C2D);

  TroubleshootingArticle? _article;
  bool _isLoading = true;
  String? _errorMessage;

  List<ForumThread> _relatedThreads = [];
  bool _loadingThreads = false;

  bool _markedHelpful = false;

  // Form catatan pengalaman servis
  final _commentController = TextEditingController();
  final _costController = TextEditingController();
  bool _isSolved = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final token = context.read<AuthState>().token;
      final data = await context.read<ApiClient>().getTroubleshootingDetail(
        widget.slug,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _article = data;
        _isLoading = false;
        _fillFormFromUserFeedback(data.userFeedback);
      });
      _loadRelatedThreads(data.relatedForumKeyword);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat panduan: $e';
        _isLoading = false;
      });
    }
  }

  void _fillFormFromUserFeedback(ArticleFeedback? feedback) {
    if (feedback == null) {
      _isSolved = true;
      _commentController.clear();
      _costController.clear();
      return;
    }
    _isSolved = feedback.isSolved;
    _commentController.text = feedback.comment;
    _costController.text = feedback.actualRepairCost?.toString() ?? '';
  }

  /// Tautan cerdas ke forum: cari thread dengan kata kunci artikel.
  /// Jika frasa lengkap tidak menemukan apa pun, coba kata pertamanya.
  Future<void> _loadRelatedThreads(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;
    setState(() => _loadingThreads = true);
    try {
      final api = context.read<ApiClient>();
      var threads = await api.getThreads(query: trimmed);
      final firstWord = trimmed.split(RegExp(r'\s+')).first;
      if (threads.isEmpty && firstWord != trimmed) {
        threads = await api.getThreads(query: firstWord);
      }
      if (!mounted) return;
      setState(() {
        _relatedThreads = threads.take(3).toList();
        _loadingThreads = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingThreads = false);
    }
  }

  Future<void> _toggleBookmark() async {
    final article = _article;
    if (article == null) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final token = context.read<AuthState>().token!;
    try {
      final isBookmarked = await context
          .read<ApiClient>()
          .toggleTroubleshootingBookmark(slug: article.slug, token: token);
      if (!mounted) return;
      setState(() => _article = article.copyWith(isBookmarked: isBookmarked));
      _showSnack(
        isBookmarked ? 'Disimpan ke Bookmark' : 'Dihapus dari Bookmark',
      );
    } catch (e) {
      _showSnack('Gagal memproses bookmark: $e');
    }
  }

  Future<void> _markHelpful() async {
    final article = _article;
    if (article == null || _markedHelpful) return;
    try {
      final count = await context.read<ApiClient>().markTroubleshootingHelpful(
        article.slug,
      );
      if (!mounted) return;
      setState(() {
        _markedHelpful = true;
        _article = article.copyWith(helpfulCount: count);
      });
      _showSnack('Terima kasih atas masukanmu!');
    } catch (e) {
      _showSnack('Gagal mengirim: $e');
    }
  }

  Future<void> _submitFeedback() async {
    final article = _article;
    if (article == null) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      _showSnack('Tuliskan dulu pengalaman servismu.');
      return;
    }
    final costText = _costController.text.trim();
    final cost = costText.isEmpty ? null : int.tryParse(costText);

    setState(() => _isSubmitting = true);
    try {
      final token = context.read<AuthState>().token!;
      await context.read<ApiClient>().submitTroubleshootingFeedback(
        slug: article.slug,
        isSolved: _isSolved,
        actualRepairCost: cost,
        comment: comment,
        token: token,
      );
      if (!mounted) return;
      _showSnack('Catatan pengalaman servis berhasil disimpan!');
      await _loadDetail();
    } catch (e) {
      _showSnack('Gagal menyimpan catatan: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteFeedback() async {
    final article = _article;
    final token = context.read<AuthState>().token;
    if (article == null || token == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: const Text('Catatan pengalaman servismu akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<ApiClient>().deleteTroubleshootingFeedback(
        slug: article.slug,
        token: token,
      );
      if (!mounted) return;
      _showSnack('Catatan berhasil dihapus.');
      await _loadDetail();
    } catch (e) {
      _showSnack('Gagal menghapus catatan: $e');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------- UI

  Widget _section({
    required IconData icon,
    required String title,
    required Widget child,
    Color iconColor = _accent,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _bodyText(String text) {
    return Text(
      text.isEmpty ? '-' : text,
      style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
    );
  }

  Widget _buildHeader(TroubleshootingArticle a) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            InfoChip(
              icon: Icons.devices_other_rounded,
              label: a.deviceTypeLabel,
            ),
            InfoChip(icon: Icons.category_rounded, label: a.categoryLabel),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          a.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDecisionCard(TroubleshootingArticle a) {
    return _section(
      icon: Icons.balance_rounded,
      title: 'Servis atau Ganti Perangkat?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RecommendationBadge(
            code: a.recommendation,
            label: a.recommendationLabel,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniStat(
                  'Tingkat kesulitan',
                  DifficultyBadge(code: a.difficulty, label: a.difficultyLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _miniStat(
                  'Estimasi biaya',
                  Text(
                    a.costRangeLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Kapan sebaiknya tukar tambah?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          _bodyText(a.whenToReplace),
        ],
      ),
    );
  }

  Widget _miniStat(String label, Widget value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF001920),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 6),
          value,
        ],
      ),
    );
  }

  Widget _buildCommunityStats(TroubleshootingArticle a) {
    final s = a.stats;
    return _section(
      icon: Icons.groups_rounded,
      title: 'Pengalaman Komunitas',
      child: s.totalReviews == 0
          ? const Text(
              'Belum ada yang berbagi pengalaman. Jadilah yang pertama!',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            )
          : Row(
              children: [
                Expanded(
                  child: _miniStat(
                    'Berhasil diatasi',
                    Text(
                      '${s.successRate}% (${s.solvedCount}/${s.totalReviews})',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _miniStat(
                    'Rata-rata biaya nyata',
                    Text(
                      s.avgActualCost != null
                          ? formatRupiah(s.avgActualCost!)
                          : '-',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRelatedForum(TroubleshootingArticle a) {
    if (a.relatedForumKeyword.trim().isEmpty) return const SizedBox.shrink();
    Widget content;
    if (_loadingThreads) {
      content = const Padding(
        padding: EdgeInsets.all(8),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    } else if (_relatedThreads.isEmpty) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Belum ada diskusi tentang "${a.relatedForumKeyword}". '
            'Tanyakan masalahmu di forum!',
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ForumPage()),
            ),
            icon: const Icon(Icons.forum_rounded, size: 18),
            label: const Text('Buka Tech Forum'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.lightBlueAccent,
              side: const BorderSide(color: Colors.lightBlueAccent),
            ),
          ),
        ],
      );
    } else {
      content = Column(
        children: _relatedThreads
            .map(
              (t) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Colors.lightBlueAccent,
                ),
                title: Text(
                  t.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                subtitle: Text(
                  '${t.commentsCount} komentar · ${t.upvotesCount} upvote',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white54,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ForumDetailPage(slug: t.slug),
                  ),
                ),
              ),
            )
            .toList(),
      );
    }
    return _section(
      icon: Icons.forum_rounded,
      iconColor: Colors.lightBlueAccent,
      title: 'Diskusi Terkait di Forum',
      child: content,
    );
  }

  Widget _buildFeedbackForm(TroubleshootingArticle a) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final hasFeedback = a.userFeedback != null;

    if (!isLoggedIn) {
      return _section(
        icon: Icons.edit_note_rounded,
        title: 'Bagikan Pengalaman Servismu',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masuk untuk berbagi apakah panduan ini berhasil dan berapa biaya servismu.',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                if (await ensureLoggedIn(context)) _loadDetail();
              },
              child: const Text('Masuk'),
            ),
          ],
        ),
      );
    }

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: const Color(0xFF001920),
      hintStyle: const TextStyle(color: Colors.white38),
      labelStyle: const TextStyle(color: Colors.white60),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white12),
      ),
    );

    return _section(
      icon: Icons.edit_note_rounded,
      title: hasFeedback ? 'Perbarui Catatanmu' : 'Bagikan Pengalaman Servismu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Apakah panduan ini berhasil mengatasi masalahmu?',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.check_circle_outline_rounded),
                label: Text('Berhasil'),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.cancel_outlined),
                label: Text('Belum'),
              ),
            ],
            selected: {_isSolved},
            onSelectionChanged: (value) =>
                setState(() => _isSolved = value.first),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? Colors.white
                    : Colors.white70,
              ),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? (_isSolved
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB91C1C))
                    : Colors.transparent,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _costController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(color: Colors.white),
            decoration: inputDecoration.copyWith(
              labelText: 'Biaya servis (Rp, opsional)',
              hintText: 'Contoh: 150000. Kosongkan jika gratis/DIY',
              prefixIcon: const Icon(
                Icons.payments_outlined,
                color: Colors.white54,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commentController,
            maxLines: 3,
            maxLength: 500,
            style: const TextStyle(color: Colors.white),
            decoration: inputDecoration.copyWith(
              labelText: 'Catatan pengalaman',
              hintText: 'Bagikan tips, lokasi servis, atau pengalamanmu...',
              counterStyle: const TextStyle(color: Colors.white38),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (hasFeedback)
                TextButton.icon(
                  onPressed: _isSubmitting ? null : _deleteFeedback,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  label: const Text(
                    'Hapus',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(hasFeedback ? 'Perbarui' : 'Kirim'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackList(TroubleshootingArticle a) {
    if (a.feedbacks.isEmpty) return const SizedBox.shrink();
    return _section(
      icon: Icons.reviews_rounded,
      title: 'Catatan Pengguna (${a.feedbacks.length})',
      child: Column(
        children: a.feedbacks.map((f) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF001920),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_circle_rounded,
                      size: 18,
                      color: Colors.lightBlueAccent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        f.isAuthor ? '${f.username} (kamu)' : f.username,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      f.isSolved
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 16,
                      color: f.isSolved ? Colors.greenAccent : Colors.redAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      f.isSolved ? 'Berhasil' : 'Belum berhasil',
                      style: TextStyle(
                        color: f.isSolved
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  f.comment,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                if (f.actualRepairCost != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Biaya: ${formatRupiah(f.actualRepairCost!)}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent(TroubleshootingArticle a) {
    return RefreshIndicator(
      onRefresh: _loadDetail,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _buildHeader(a),
          _section(
            icon: Icons.report_problem_rounded,
            title: 'Gejala',
            child: _bodyText(a.symptoms),
          ),
          _section(
            icon: Icons.manage_search_rounded,
            title: 'Penyebab',
            child: _bodyText(a.causes),
          ),
          _section(
            icon: Icons.build_rounded,
            title: 'Langkah Penanganan',
            child: _bodyText(a.stepByStepSolution),
          ),
          _buildDecisionCard(a),
          Center(
            child: OutlinedButton.icon(
              onPressed: _markedHelpful ? null : _markHelpful,
              icon: Icon(
                _markedHelpful
                    ? Icons.thumb_up_alt_rounded
                    : Icons.thumb_up_off_alt_rounded,
                size: 18,
              ),
              label: Text('Panduan ini membantu (${a.helpfulCount})'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildRelatedForum(a),
          _buildCommunityStats(a),
          _buildFeedbackForm(a),
          _buildFeedbackList(a),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = _article;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Panduan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _cardColor,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (article != null)
            IconButton(
              tooltip: article.isBookmarked
                  ? 'Hapus dari Bookmark'
                  : 'Simpan ke Bookmark',
              icon: Icon(
                article.isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: article.isBookmarked ? Colors.amber : Colors.white,
              ),
              onPressed: _toggleBookmark,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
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
                      onPressed: _loadDetail,
                      child: const Text('Muat Ulang'),
                    ),
                  ],
                ),
              ),
            )
          : _buildContent(article!),
    );
  }
}
