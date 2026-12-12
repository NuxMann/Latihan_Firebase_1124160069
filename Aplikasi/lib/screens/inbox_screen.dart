
import 'package:flutter/material.dart';
import 'package:login_firebase/api/api_service.dart';
import 'package:login_firebase/models/app_notification.dart';
import 'package:login_firebase/notification_detail_screen.dart';

/// Kotak Masuk → GET /api/me/notifications
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late Future<NotificationPage> _future;
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    _future = ApiService.getNotifications();
  }

  Future<void> _reload() async {
    final future = ApiService.getNotifications(
      unreadOnly: _unreadOnly,
    );

    setState(() => _future = future);
    await future;
  }

  Future<void> _markAllRead() async {
    try {
      await ApiService.markAllAsRead();
      await _reload();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua notifikasi ditandai sudah dibaca'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _open(AppNotification n) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationDetailScreen(
          data: n.toDetailMap(),
        ),
      ),
    );

    if (mounted) {
      await _reload();
    }
  }

  String _formatTime(DateTime t) {
    final diff = DateTime.now().difference(t);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';

    return '${t.day}/${t.month}/${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,

      appBar: AppBar(
        title: const Text(
          'Kotak Masuk',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        backgroundColor: colors.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: 'Tandai semua dibaca',
            onPressed: _markAllRead,
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [
          // FILTER NOTIFIKASI
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                _filterChip(
                  label: 'Semua',
                  selected: !_unreadOnly,
                  onSelected: () {
                    if (_unreadOnly) {
                      setState(() => _unreadOnly = false);
                      _reload();
                    }
                  },
                ),

                const SizedBox(width: 10),

                _filterChip(
                  label: 'Belum dibaca',
                  selected: _unreadOnly,
                  onSelected: () {
                    if (!_unreadOnly) {
                      setState(() => _unreadOnly = true);
                      _reload();
                    }
                  },
                ),
              ],
            ),
          ),

          // LIST NOTIFIKASI
          Expanded(
            child: FutureBuilder<NotificationPage>(
              future: _future,

              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return _ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                }

                final items = snapshot.data?.items ?? [];

                return RefreshIndicator(
                  onRefresh: _reload,

                  child: items.isEmpty
                      ? _buildEmpty()
                      : ListView.separated(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            20, 4, 20, 28,
                          ),
                          itemCount: items.length,

                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),

                          itemBuilder: (context, i) {
                            final n = items[i];

                            return _notificationCard(n);
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTER CHIP
  // ============================================================

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return Material(
      color: selected
          ? const Color(0xFF283593)
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(30),

      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(30),

        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 11,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NOTIFICATION CARD
  // ============================================================

  Widget _notificationCard(AppNotification n) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: .6),
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: () => _open(n),

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // THUMBNAIL GAMBAR
              _buildThumbnail(n),

              const SizedBox(width: 14),

              // JUDUL DAN BODY
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: n.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w800,
                            ),
                          ),
                        ),

                        if (!n.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF3949AB),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      n.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Text(
                      _formatTime(n.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // IMAGE THUMBNAIL
  // ============================================================

  Widget _buildThumbnail(AppNotification n) {
    final imageUrl = n.imageUrl?.trim();

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),

        child: Image.network(
          imageUrl,
          width: 58,
          height: 58,
          fit: BoxFit.cover,

          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;

            return _fallbackIcon(n);
          },

          errorBuilder: (context, error, stackTrace) {
            return _fallbackIcon(n);
          },
        ),
      );
    }

    return _fallbackIcon(n);
  }

  Widget _fallbackIcon(AppNotification n) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: n.isRead
            ? Colors.grey.shade200
            : const Color(0xFFE8EAF6),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Icon(
        n.isRead
            ? Icons.drafts_rounded
            : Icons.notifications_active_rounded,
        color: n.isRead
            ? Colors.grey
            : const Color(0xFF3949AB),
        size: 26,
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmpty() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),

        Icon(
          Icons.notifications_off_outlined,
          size: 76,
          color: Colors.grey.shade400,
        ),

        const SizedBox(height: 18),

        const Center(
          child: Text(
            'Belum Ada Notifikasi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 8),

        Center(
          child: Text(
            _unreadOnly
                ? 'Tidak ada notifikasi yang belum dibaca.'
                : 'Notifikasi terbaru akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// ERROR VIEW
// ============================================================

class _ErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 64,
              color: Colors.grey,
            ),

            const SizedBox(height: 16),

            const Text(
              'Gagal Memuat Notifikasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 18),

            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
