
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:login_firebase/api/api_service.dart';
import 'package:login_firebase/fcm_token_card.dart';
import 'package:login_firebase/models/user_profile.dart';
import 'package:login_firebase/notification_service.dart';
import 'package:login_firebase/screens/inbox_screen.dart';
import 'package:login_firebase/screens/profile_screen.dart';

/// Dashboard setelah login.
class DashboardScreen extends StatefulWidget {
  final User user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<UserProfile> _profileFuture;
  int _unread = 0;
  StreamSubscription? _messageSub;

  @override
  void initState() {
    super.initState();

    _profileFuture = _syncWithBackend();

    // Notifikasi masuk saat aplikasi terbuka.
    _messageSub = NotificationService.onForegroundMessage.listen(
      (_) => _loadUnread(),
    );
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    super.dispose();
  }

  // ============================================================
  // BACKEND: TETAP DIPERTAHANKAN
  // ============================================================

  Future<UserProfile> _syncWithBackend() async {
    final profile = await ApiService.login();

    // Daftarkan device.
    try {
      final token = await NotificationService.getToken();

      if (token != null) {
        await ApiService.registerDevice(token);
      }
    } on ApiException catch (e) {
      debugPrint('[API] Gagal mendaftarkan device: $e');
    }

    _loadUnread();

    return profile;
  }

  Future<void> _loadUnread() async {
    try {
      final page = await ApiService.getNotifications(
        unreadOnly: true,
      );

      if (mounted) {
        setState(() => _unread = page.unreadCount);
      }
    } on ApiException catch (e) {
      debugPrint('[API] Gagal memuat jumlah belum dibaca: $e');
    }
  }

  void _retry() {
    setState(() {
      _profileFuture = _syncWithBackend();
    });
  }

  Future<void> _logout() async {
    // Hapus token dari backend.
    try {
      final token = await NotificationService.getToken();

      if (token != null) {
        await ApiService.unregisterDevice(token);
      }
    } on ApiException catch (e) {
      debugPrint('[API] Gagal menghapus device: $e');
    }

    await FirebaseAuth.instance.signOut();
  }

  Future<void> _openProfile(UserProfile profile) async {
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(profile: profile),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _profileFuture = Future.value(updated);
      });
    }
  }

  Future<void> _openInbox() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const InboxScreen(),
      ),
    );

    _loadUnread();
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,

      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 23,
            letterSpacing: -.5,
          ),
        ),

        actions: [
          // Notifikasi.
          IconButton(
            tooltip: 'Kotak Masuk',
            onPressed: _openInbox,
            icon: Badge(
              isLabelVisible: _unread > 0,
              label: Text(
                _unread > 99 ? '99+' : '$_unread',
              ),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),

          // Logout.
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: FutureBuilder<UserProfile>(
        future: _profileFuture,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          if (!snapshot.hasData) {
            return _buildError('Data profil tidak ditemukan.');
          }

          return _buildProfile(snapshot.data!);
        },
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildError(String error) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 52,
                color: colors.error,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Gagal Memuat Dashboard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE DASHBOARD
  // ============================================================

  Widget _buildProfile(UserProfile p) {
    final photo = p.photoUrl ?? widget.user.photoURL;
    final colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        _retry();
        try {
          await _profileFuture;
        } catch (_) {
          // Error ditampilkan oleh FutureBuilder.
        }
        await _loadUnread();
      },

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),

        children: [
          // HEADER PROFIL
          _buildProfileHeader(p, photo),

          const SizedBox(height: 24),

          // STATUS PROFIL
          _buildSectionTitle(
            'Status Profil',
            'Informasi akun Anda',
          ),

          const SizedBox(height: 12),

          if (!p.isComplete)
            _buildIncompleteProfile(p)
          else
            _buildCompleteProfile(),

          const SizedBox(height: 26),

          // INFORMASI MAHASISWA
          _buildSectionTitle(
            'Informasi Pengguna',
            'Detail akun yang terdaftar',
          ),

          const SizedBox(height: 12),

          _buildInformationCard(p),

          const SizedBox(height: 26),

          // KOTAK MASUK
          _buildSectionTitle(
            'Notifikasi',
            'Informasi dan pemberitahuan terbaru',
          ),

          const SizedBox(height: 12),

          _buildInboxCard(),

          const SizedBox(height: 26),

          // INFORMASI TEKNIS
          _buildSectionTitle(
            'Pengaturan Teknis',
            'Informasi perangkat dan koneksi',
          ),

          const SizedBox(height: 12),

          _buildFcmCard(),

          const SizedBox(height: 24),

          Center(
            child: Text(
              'Login Firebase • Notification System',
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PROFILE HEADER
  // ============================================================

  Widget _buildProfileHeader(UserProfile p, String? photo) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF283593),
            Color(0xFF3949AB),
            Color(0xFF00838F),
          ],
        ),

        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF283593).withValues(alpha: .22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.waving_hand_rounded,
                color: Colors.amber,
                size: 25,
              ),

              const SizedBox(width: 8),

              const Expanded(
                child: Text(
                  'Selamat Datang!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .17),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  p.role.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: .8,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          // FOTO PROFIL.
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: .7),
                width: 2,
              ),
            ),

            child: CircleAvatar(
              radius: 43,
              backgroundColor: Colors.white.withValues(alpha: .2),

              backgroundImage: photo != null && photo.isNotEmpty
                  ? NetworkImage(photo)
                  : null,

              onBackgroundImageError:
                  photo != null && photo.isNotEmpty
                      ? (_, __) {}
                      : null,

              child: photo == null || photo.isEmpty
                  ? Text(
                      p.displayName.isNotEmpty
                          ? p.displayName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            p.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            p.email,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .85),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 20),

          // EDIT PROFIL.
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openProfile(p),

              icon: const Icon(
                Icons.edit_rounded,
                size: 17,
              ),

              label: const Text('Ubah Profil'),

              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(
                  color: Colors.white.withValues(alpha: .6),
                ),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PROFILE STATUS
  // ============================================================

  Widget _buildIncompleteProfile(UserProfile p) {
    return _buildCard(
      child: InkWell(
        onTap: () => _openProfile(p),
        borderRadius: BorderRadius.circular(20),

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.person_search_rounded,
                  color: Colors.orange,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lengkapi Profil Anda',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    SizedBox(height: 5),

                    Text(
                      'NIM dan Program Studi belum diisi.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompleteProfile() {
    return _buildCard(
      child: const Padding(
        padding: EdgeInsets.all(18),

        child: Row(
          children: [
            Icon(
              Icons.verified_rounded,
              color: Colors.green,
              size: 30,
            ),

            SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil Lengkap',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  SizedBox(height: 4),

                  Text(
                    'Informasi akun Anda sudah lengkap.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INFORMATION CARD
  // ============================================================

  Widget _buildInformationCard(UserProfile p) {
    return _buildCard(
      child: Column(
        children: [
          _infoTile(
            Icons.badge_outlined,
            'NIM',
            p.nim,
          ),

          _infoDivider(),

          _infoTile(
            Icons.school_outlined,
            'Program Studi',
            p.prodi,
          ),

          _infoDivider(),

          _infoTile(
            Icons.calendar_month_outlined,
            'Angkatan',
            p.angkatan?.toString(),
          ),

          _infoDivider(),

          _infoTile(
            Icons.phone_outlined,
            'Nomor HP',
            p.phone,
          ),

          _infoDivider(),

          _infoTile(
            Icons.admin_panel_settings_outlined,
            'Role',
            p.role,
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),

            child: SizedBox(
              width: double.infinity,

              child: FilledButton.icon(
                onPressed: () => _openProfile(p),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Informasi Profil'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(
    IconData icon,
    String label,
    String? value,
  ) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 3,
      ),

      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: colors.primary,
          size: 21,
        ),
      ),

      title: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: colors.onSurfaceVariant,
        ),
      ),

      subtitle: Text(
        value == null || value.isEmpty ? '-' : value,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoDivider() {
    return const Divider(
      height: 1,
      indent: 70,
      endIndent: 18,
    );
  }

  // ============================================================
  // INBOX CARD
  // ============================================================

  Widget _buildInboxCard() {
    final colors = Theme.of(context).colorScheme;

    return _buildCard(
      child: InkWell(
        onTap: _openInbox,
        borderRadius: BorderRadius.circular(20),

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Icon(
                  Icons.notifications_active_outlined,
                  size: 28,
                  color: colors.primary,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kotak Masuk',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      _unread > 0
                          ? '$_unread notifikasi belum dibaca'
                          : 'Semua notifikasi sudah dibaca',

                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              if (_unread > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: colors.error,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '$_unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FCM TOKEN CARD
  // ============================================================

  Widget _buildFcmCard() {
    return _buildCard(
      child: const ExpansionTile(
        leading: Icon(Icons.phonelink_setup_rounded),

        title: Text(
          'FCM Token',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),

        subtitle: Text(
          'Informasi teknis perangkat',
          style: TextStyle(fontSize: 12),
        ),

        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: FcmTokenCard(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // REUSABLE CARD
  // ============================================================

  Widget _buildCard({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: .7,
        ),
      ),

      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}