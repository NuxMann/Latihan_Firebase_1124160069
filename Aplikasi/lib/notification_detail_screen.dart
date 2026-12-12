
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:login_firebase/api/api_service.dart';

/// Halaman yang dibuka ketika notifikasi di-klik
/// (dari notifikasi push maupun dari Kotak Masuk).
class NotificationDetailScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const NotificationDetailScreen({super.key, required this.data});

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState
    extends State<NotificationDetailScreen> {

  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  /// Backend mengirim "notification_id" di data payload.
  /// Jika ada, beri tahu backend bahwa notifikasi ini sudah dibaca.
  Future<void> _markAsRead() async {
    final id = int.tryParse(
      widget.data['notification_id']?.toString() ?? '',
    );

    if (id == null) return;

    // Jika app dibuka dari kondisi MATI, sesi login Firebase
    // mungkin belum dipulihkan. Tunggu maksimal 5 detik.
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance
          .authStateChanges()
          .firstWhere((user) => user != null)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => null,
          );
    }

    try {
      await ApiService.markAsRead(id);
    } on ApiException catch (e) {
      debugPrint('[API] Gagal menandai dibaca: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final data = widget.data;

    final imageUrl = data['image_url']?.toString().trim();
    final category = data['kategori']?.toString().trim();
    final title = data['title']?.toString().trim();
    final body = data['body']?.toString().trim();

    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final isPromo = category?.toLowerCase() == 'promo';

    // Pisahkan data utama dan notification_id dari data tambahan.
    final extraData = Map<String, dynamic>.from(data)
      ..remove('title')
      ..remove('body')
      ..remove('image_url')
      ..remove('kategori')
      ..remove('notification_id');

    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        title: const Text('Detail Notifikasi'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF283593),
              Color(0xFF3949AB),
              Color(0xFF00838F),
            ],
          ),
        ),

        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 72, 20, 28),
            children: [

              // Kategori notifikasi dan ikon.
              _appear(
                reduceMotion,
                0,
                Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.white.withValues(alpha: .18),
                      foregroundColor: Colors.white,
                      child: Icon(
                        isPromo
                            ? Icons.shopping_bag_outlined
                            : Icons.notifications_active_outlined,
                      ),
                    ),

                    const SizedBox(width: 12),

                    if (category != null && category.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .28),
                          ),
                        ),
                        child: Text(
                          category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Kartu detail notifikasi.
              _appear(
                reduceMotion,
                1,
                Card(
                  elevation: 12,
                  shadowColor: Colors.black.withValues(alpha: .2),
                  color: colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  clipBehavior: Clip.antiAlias,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      // Gambar notifikasi jika tersedia.
                      if (hasImage)
                        _NotificationImage(url: imageUrl!),

                      Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Judul notifikasi.
                            Text(
                              title == null || title.isEmpty
                                  ? '-'
                                  : title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Isi notifikasi.
                            Text(
                              body == null || body.isEmpty
                                  ? '-'
                                  : body,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.6,
                              ),
                            ),

                            // Informasi tambahan.
                            if (extraData.isNotEmpty) ...[
                              const SizedBox(height: 24),

                              Divider(
                                color: colors.outlineVariant,
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Informasi tambahan',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 8),

                              ...extraData.entries.map(
                                (entry) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.info_outline,
                                    color: colors.primary,
                                  ),
                                  title: Text(entry.key),
                                  subtitle: Text(entry.value.toString()),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Animasi fade dan slide.
  Widget _appear(bool reduceMotion, int index, Widget child) {
    if (reduceMotion) return child;

    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + index * 100),
      curve: Curves.easeOutCubic,

      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: child,
        ),
      ),

      child: child,
    );
  }
}

/// Widget untuk menampilkan gambar notifikasi.
class _NotificationImage extends StatelessWidget {
  final String url;

  const _NotificationImage({required this.url});

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,

    child: Image.network(
      url,
      fit: BoxFit.contain,

      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;

        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 280),
          child: child,
        );
      },

      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return const Center(
          child: CircularProgressIndicator(),
        );
      },

      errorBuilder: (context, error, stackTrace) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,

        child: Icon(
          Icons.image_not_supported_outlined,
          size: 42,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
