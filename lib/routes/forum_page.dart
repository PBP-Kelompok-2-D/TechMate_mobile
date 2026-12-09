import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/forum_models.dart';
import 'package:techmate_mobile/routes/create_review_page.dart';
import 'package:techmate_mobile/routes/create_thread_page.dart';
import 'package:techmate_mobile/routes/forum_detail_page.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';
import 'package:techmate_mobile/services/forum_api.dart';
import 'package:techmate_mobile/widgets/auth_guard.dart';
import 'package:techmate_mobile/widgets/bottom_nav.dart';
import 'package:techmate_mobile/widgets/user_profile_link.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<ForumThread> _threads = [];
  bool _loadingThreads = true;
  String? _threadError;
  final _threadSearchController = TextEditingController();

  List<GadgetReview> _reviews = [];
  bool _loadingReviews = true;
  String? _reviewError;
  final _reviewSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    _fetchThreads();
    _fetchReviews();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _threadSearchController.dispose();
    _reviewSearchController.dispose();
    super.dispose();
  }

  Future<void> _fetchThreads() async {
    setState(() {
      _loadingThreads = true;
      _threadError = null;
    });
    try {
      final token = context.read<AuthState>().token;
      final list = await context.read<ApiClient>().getThreads(
            query: _threadSearchController.text,
            token: token,
          );
      if (!mounted) return;
      setState(() {
        _threads = list;
        _loadingThreads = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _threadError = 'Gagal memuat diskusi: $e';
        _loadingThreads = false;
      });
    }
  }

  Future<void> _fetchReviews() async {
    setState(() {
      _loadingReviews = true;
      _reviewError = null;
    });
    try {
      final token = context.read<AuthState>().token;
      final list = await context.read<ApiClient>().getReviews(
            query: _reviewSearchController.text,
            token: token,
          );
      if (!mounted) return;
      setState(() {
        _reviews = list;
        _loadingReviews = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reviewError = 'Gagal memuat review: $e';
        _loadingReviews = false;
      });
    }
  }

  Future<void> _handleUpvoteThread(int index) async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final thread = _threads[index];
    final token = context.read<AuthState>().token!;
    try {
      final res = await context
          .read<ApiClient>()
          .toggleUpvote(slug: thread.slug, token: token);
      if (!mounted) return;
      setState(() {
        _threads[index] = thread.copyWith(
          isUpvoted: res.upvoted,
          upvotesCount: res.upvotesCount,
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses upvote: $e')),
      );
    }
  }

  Future<void> _onFabPressed() async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    if (_tabController.index == 0) {
      final created = await Navigator.push<ForumThread>(
        context,
        MaterialPageRoute(builder: (_) => const CreateThreadPage()),
      );
      if (created != null && mounted) {
        await _fetchThreads();
      }
    } else {
      final created = await Navigator.push<GadgetReview>(
        context,
        MaterialPageRoute(builder: (_) => const CreateReviewPage()),
      );
      if (created != null && mounted) {
        await _fetchReviews();
      }
    }
  }

  Future<void> _deleteReview(GadgetReview review) async {
    final token = context.read<AuthState>().token;
    if (token == null) return;
    try {
      await context
          .read<ApiClient>()
          .deleteReview(reviewId: review.id, token: token);
      if (!mounted) return;
      await _fetchReviews();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus review: $e')),
      );
    }
  }

  Widget _buildSearchBar({
    required TextEditingController controller,
    required String hint,
    required VoidCallback onSearch,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        onSubmitted: (_) => onSearch(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color(0xFF0B1C2D),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white70),
            onPressed: onSearch,
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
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

  Widget _buildThreadsTab() {
    return Column(
      children: [
        _buildSearchBar(
          controller: _threadSearchController,
          hint: 'Cari topik diskusi...',
          onSearch: _fetchThreads,
        ),
        Expanded(
          child: _loadingThreads
              ? const Center(child: CircularProgressIndicator())
              : _threadError != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _threadError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _fetchThreads,
                            child: const Text('Muat Ulang'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchThreads,
                      child: _threads.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 100),
                                Center(
                                  child: Text(
                                    'Belum ada thread diskusi.',
                                    style: TextStyle(color: Colors.white60),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                              itemCount: _threads.length,
                              itemBuilder: (context, index) {
                                final thread = _threads[index];
                                return Card(
                                  color: const Color(0xFF0B1C2D),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: const BorderSide(color: Colors.white12),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ForumDetailPage(slug: thread.slug),
                                        ),
                                      );
                                      if (mounted) _fetchThreads();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          InkWell(
                                            onTap: () =>
                                                openUserProfileByUsername(
                                              context,
                                              thread.author,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.account_circle_rounded,
                                                  color: Colors.lightBlueAccent,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  thread.author,
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            thread.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            (thread.description != null &&
                                                    thread.description!.isNotEmpty)
                                                ? thread.description!
                                                : thread.content,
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
                                              InkWell(
                                                onTap: () =>
                                                    _handleUpvoteThread(index),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: thread.isUpvoted
                                                        ? const Color(0xFF0369A1)
                                                        : const Color(0xFF1F3B56),
                                                    borderRadius:
                                                        BorderRadius.circular(20),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        thread.isUpvoted
                                                            ? Icons
                                                                .thumb_up_alt_rounded
                                                            : Icons
                                                                .thumb_up_off_alt_rounded,
                                                        size: 15,
                                                        color: Colors.white,
                                                      ),
                                                      const SizedBox(width: 5),
                                                      Text(
                                                        '${thread.upvotesCount}',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .chat_bubble_outline_rounded,
                                                    size: 16,
                                                    color: Colors.white60,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    '${thread.commentsCount} Komentar',
                                                    style: const TextStyle(
                                                      color: Colors.white60,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
        ),
      ],
    );
  }

  Widget _buildReviewsTab() {
    return Column(
      children: [
        _buildSearchBar(
          controller: _reviewSearchController,
          hint: 'Cari nama gadget (mis. MacBook, Xiaomi)...',
          onSearch: _fetchReviews,
        ),
        Expanded(
          child: _loadingReviews
              ? const Center(child: CircularProgressIndicator())
              : _reviewError != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _reviewError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _fetchReviews,
                            child: const Text('Muat Ulang'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchReviews,
                      child: _reviews.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 100),
                                Center(
                                  child: Text(
                                    'Belum ada review gadget.',
                                    style: TextStyle(color: Colors.white60),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                              itemCount: _reviews.length,
                              itemBuilder: (context, index) {
                                final review = _reviews[index];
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                review.deviceName,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            if (review.isAuthor)
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  color: Colors.redAccent,
                                                  size: 20,
                                                ),
                                                onPressed: () =>
                                                    _deleteReview(review),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            ...List.generate(
                                              5,
                                              (i) => Icon(
                                                i < review.rating
                                                    ? Icons.star_rounded
                                                    : Icons.star_border_rounded,
                                                color: Colors.amber,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            InkWell(
                                              onTap: () =>
                                                  openUserProfileByUsername(
                                                context,
                                                review.author,
                                              ),
                                              child: Text(
                                                'oleh ${review.author}',
                                                style: const TextStyle(
                                                  color: Colors.white60,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: review.isDurable
                                                ? const Color(0xFF065F46)
                                                : const Color(0xFF991B1B),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            review.isDurable
                                                ? 'Awet dipakai > 2 tahun'
                                                : 'Kurang awet (< 2 tahun)',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          review.reviewText,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tech Forum',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0B1C2D),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.lightBlueAccent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.forum_rounded), text: 'Diskusi'),
            Tab(icon: Icon(Icons.rate_review_rounded), text: 'Review Gadget'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildThreadsTab(),
          _buildReviewsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onFabPressed,
        backgroundColor: const Color(0xFF0369A1),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _tabController.index == 0 ? 'Buat Thread' : 'Tulis Review',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 2),
    );
  }
}