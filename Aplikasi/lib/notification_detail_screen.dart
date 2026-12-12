
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:login_firebase/api/api_service.dart';

/// Halaman detail notifikasi dari FCM maupun Kotak Masuk.
class NotificationDetailScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const NotificationDetailScreen({
    super.key,
    required this.data,
  });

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

  /// Menandai notifikasi sudah dibaca melalui backend.
  Future<void> _markAsRead() async {
    final id = int.tryParse(
      widget.data['notification_id']?.toString() ?? '',
    );

    if (id == null) return;

    if (FirebaseAuth.instance.currentUser == null) {
      try {
        await FirebaseAuth.instance
            .authStateChanges()
            .firstWhere((user) => user != null)
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        debugPrint('[AUTH] Sesi login belum tersedia.');
        return;
      }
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
    final hasCategory = category != null && category.isNotEmpty;
    final isPromo = category?.toLowerCase() == 'promo';

    final extraData = Map<String, dynamic>.from(data)
      ..remove('title')
      ..remove('body')
      ..remove('image_url')
      ..remove('image')
      ..remove('kategori')
      ..remove('notification_id');

    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: colors.surface,

      extendBodyBehindAppBar: true,

      appBar: AppBar(
        title: const Text(
          'Detail Notifikasi',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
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
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),

            children: [
              // HEADER
              _appear(
                reduceMotion,
                0,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .16),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .25),
                            ),
                          ),
                          child: Icon(
                            isPromo
                                ? Icons.shopping_bag_outlined
                                : Icons.notifications_active_outlined,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pemberitahuan',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasCategory ? category : 'Notifikasi',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (hasCategory)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              category!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Informasi untuk Anda',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Berikut detail lengkap notifikasi yang Anda terima.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // DETAIL CARD
              _appear(
                reduceMotion,
                1,
                Card(
                  margin: EdgeInsets.zero,
                  elevation: 12,
                  shadowColor: Colors.black.withValues(alpha: .2),
                  color: colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  clipBehavior: Clip.antiAlias,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hasImage)
                        _NotificationImage(url: imageUrl!),

                      Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // CATEGORY LABEL
                            if (hasCategory)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  category!,
                                  style: TextStyle(
                                    color: colors.onPrimaryContainer,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),

                            if (hasCategory)
                              const SizedBox(height: 14),

                            // TITLE
                            Text(
                              title == null || title.isEmpty ? '-' : title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                                letterSpacing: -.4,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // BODY
                            Text(
                              body == null || body.isEmpty ? '-' : body,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.7,
                              ),
                            ),

                            // EXTRA DATA
                            if (extraData.isNotEmpty) ...[
                              const SizedBox(height: 26),

                              Divider(color: colors.outlineVariant),

                              const SizedBox(height: 16),

                              Text(
                                'Informasi Tambahan',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),

                              const SizedBox(height: 12),

                              ...extraData.entries.map(
                                (entry) => _ExtraInfoTile(
                                  title: entry.key,
                                  value: entry.value.toString(),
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

              const SizedBox(height: 20),

              // FOOTER
              _appear(
                reduceMotion,
                2,
                const Center(
                  child: Text(
                    'Terima kasih telah menggunakan aplikasi kami.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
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
      duration: Duration(milliseconds: 350 + index * 100),
      curve: Curves.easeOutCubic,

      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },

      child: child,
    );
  }
}

/// Informasi tambahan notifikasi.
class _ExtraInfoTile extends StatelessWidget {
  final String title;
  final String value;

  const _ExtraInfoTile({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: colors.primary,
            size: 21,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gambar notifikasi.
class _NotificationImage extends StatelessWidget {
  final String url;

  const _NotificationImage({required this.url});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 16 / 9,

      child: Image.network(
        url,
        width: double.infinity,
        fit: BoxFit.cover,

        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          final expected = progress.expectedTotalBytes;
          final value = expected != null && expected > 0
              ? progress.cumulativeBytesLoaded / expected
              : null;

          return Container(
            color: colors.surfaceContainerHighest,
            alignment: Alignment.center,

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    value: value,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Memuat gambar...',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },

        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: colors.surfaceContainerHighest,
            alignment: Alignment.center,

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  size: 42,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Gambar tidak dapat dimuat',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
