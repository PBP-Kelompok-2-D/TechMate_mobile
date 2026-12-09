import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/forum_models.dart';
import 'package:techmate_mobile/routes/create_thread_page.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';
import 'package:techmate_mobile/services/forum_api.dart';
import 'package:techmate_mobile/widgets/auth_guard.dart';
import 'package:techmate_mobile/widgets/user_profile_link.dart';

class ForumDetailPage extends StatefulWidget {
  final String slug;

  const ForumDetailPage({super.key, required this.slug});

  @override
  State<ForumDetailPage> createState() => _ForumDetailPageState();
}

class _ForumDetailPageState extends State<ForumDetailPage> {
  late String _currentSlug;
  ForumThread? _thread;
  bool _isLoading = true;
  String? _errorMessage;

  final _commentController = TextEditingController();
  ForumComment? _replyingTo;
  bool _isSendingComment = false;

  @override
  void initState() {
    super.initState();
    _currentSlug = widget.slug;
    _loadDetail();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final token = context.read<AuthState>().token;
      final data = await context
          .read<ApiClient>()
          .getThreadDetail(_currentSlug, token: token);
      if (!mounted) return;
      setState(() {
        _thread = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat detail thread: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleUpvote() async {
    if (_thread == null) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final token = context.read<AuthState>().token!;
    try {
      final res = await context
          .read<ApiClient>()
          .toggleUpvote(slug: _currentSlug, token: token);
      if (!mounted) return;
      setState(() {
        _thread = _thread!.copyWith(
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

  Future<void> _handleEdit() async {
    if (_thread == null) return;
    final updated = await Navigator.push<ForumThread>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateThreadPage(existingThread: _thread),
      ),
    );
    if (updated != null && mounted) {
      _currentSlug = updated.slug;
      await _loadDetail();
    }
  }

  Future<void> _handleDelete() async {
    if (_thread == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0B1C2D),
        title: const Text('Hapus Thread?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Thread dan seluruh komentarnya akan dihapus permanen.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    try {
      await context
          .read<ApiClient>()
          .deleteThread(slug: _currentSlug, token: token);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus thread: $e')),
      );
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _thread == null) return;

    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final token = context.read<AuthState>().token!;
    setState(() => _isSendingComment = true);
    try {
      await context.read<ApiClient>().addComment(
            slug: _currentSlug,
            content: text,
            parentId: _replyingTo?.id,
            token: token,
          );
      if (!mounted) return;
      _commentController.clear();
      setState(() => _replyingTo = null);
      await _loadDetail();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim komentar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSendingComment = false);
    }
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$min';
  }

  Widget _buildCommentTile(ForumComment comment, {bool isReply = false}) {
    return Container(
      margin: EdgeInsets.only(
        left: isReply ? 24 : 0,
        bottom: 10,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isReply ? const Color(0xFF132A42) : const Color(0xFF0B1C2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => openUserProfileByUsername(context, comment.author),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_circle,
                      color: Colors.white70,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      comment.author,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                _formatDate(comment.datePosted),
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            comment.content,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          if (!isReply) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  setState(() => _replyingTo = comment);
                },
                icon: const Icon(Icons.reply_rounded, size: 16),
                label: const Text('Balas', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.lightBlueAccent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  minimumSize: const Size(0, 28),
                ),
              ),
            ),
          ],
          if (comment.replies.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...comment.replies.map((r) => _buildCommentTile(r, isReply: true)),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Diskusi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0B1C2D),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_thread != null && _thread!.isAuthor) ...[
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: 'Edit Thread',
              onPressed: _handleEdit,
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.redAccent,
              ),
              tooltip: 'Hapus Thread',
              onPressed: _handleDelete,
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadDetail,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadDetail,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B1C2D),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _thread!.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () => openUserProfileByUsername(
                                          context,
                                          _thread!.author,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.person_outline,
                                              size: 16,
                                              color: Colors.white54,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _thread!.author,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        _formatDate(_thread!.publishedDateTime),
                                        style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_thread!.description != null &&
                                      _thread!.description!.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      _thread!.description!,
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontStyle: FontStyle.italic,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                  const Divider(
                                    color: Colors.white24,
                                    height: 24,
                                  ),
                                  Text(
                                    _thread!.content,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: _handleUpvote,
                                        borderRadius: BorderRadius.circular(20),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _thread!.isUpvoted
                                                ? const Color(0xFF0369A1)
                                                : const Color(0xFF1F3B56),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _thread!.isUpvoted
                                                    ? Icons.thumb_up_alt_rounded
                                                    : Icons
                                                        .thumb_up_off_alt_rounded,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '${_thread!.upvotesCount} Upvote',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Komentar (${_thread!.comments.length})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (_thread!.comments.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: Text(
                                    'Belum ada komentar. Jadilah yang pertama berkomentar!',
                                    style: TextStyle(color: Colors.white54),
                                  ),
                                ),
                              )
                            else
                              ..._thread!.comments
                                  .map((c) => _buildCommentTile(c)),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFF0B1C2D),
                        border: Border(top: BorderSide(color: Colors.white12)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_replyingTo != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1F3B56),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Membalas @${_replyingTo!.author}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => _replyingTo = null),
                                      child: const Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentController,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      hintText: _replyingTo != null
                                          ? 'Tulis balasan...'
                                          : 'Tulis komentar...',
                                      hintStyle: const TextStyle(
                                        color: Colors.white54,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFF001920),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed:
                                      _isSendingComment ? null : _submitComment,
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFF0369A1),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: _isSendingComment
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.send_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}