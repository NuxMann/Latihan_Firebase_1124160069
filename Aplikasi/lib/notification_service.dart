import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:login_firebase/firebase_options.dart';
import 'package:login_firebase/notification_detail_screen.dart';

/// Kunci global Navigator.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
void notificationActionBackgroundHandler(NotificationResponse response) {
  // Android cancels the notification natively via cancelNotification=true.
  // This callback intentionally performs no navigation or persistence work.
}

/// HANDLER BACKGROUND / TERMINATED
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('[FCM] Pesan BACKGROUND: ${message.messageId}');
  debugPrint('[FCM] Data: ${message.data}');
}

class NotificationService {
  NotificationService._();

  static Future<void>? _initialization;
  static String? _activeDetailKey;
  static String? _profileUid;
  static String? _profileName;
  static String? _profilePhotoUrl;
  static final Map<String, Uint8List> _imageCache = {};

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static void updateUserProfile({
    required String uid,
    required String? name,
    required String? photoUrl,
  }) {
    _profileUid = uid;
    _profileName = name;
    _profilePhotoUrl = photoUrl;
    if (_imageCache.length > 20) _imageCache.clear();
  }

  static void clearUserProfile(String uid) {
    if (_profileUid != uid) return;
    _profileUid = null;
    _profileName = null;
    _profilePhotoUrl = null;
    _imageCache.clear();
  }

  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  /// Channel Android.
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Notifikasi Penting',
    description: 'Channel untuk notifikasi dari Firebase Cloud Messaging',
    importance: Importance.max,
  );

  /// Inisialisasi Notification Service.
  static Future<void> init() => _initialization ??= _initialize();

  static Future<void> _initialize() async {
    // 1. Meminta izin notifikasi.
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('[FCM] Status izin: ${settings.authorizationStatus}');

    // 2. Inisialisasi local notifications.
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    await _localNotif.initialize(
      settings: const InitializationSettings(android: androidInit),
      onDidReceiveNotificationResponse: _handleNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          notificationActionBackgroundHandler,
    );

    await _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // 3. Mengambil FCM Token.
    try {
      final token = await _messaging.getToken();
      debugPrint('[FCM] TOKEN: $token');
    } catch (e) {
      debugPrint('[FCM] Gagal mengambil token: $e');
    }

    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('[FCM] TOKEN BARU: $newToken');
    });

    // 4. Tidak ada subscribe otomatis.
    // Subscribe / Unsubscribe dikendalikan melalui Dashboard.

    // 5. FOREGROUND.
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    // 6. BACKGROUND.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('[FCM] Dibuka dari BACKGROUND');
      _openDetail(_messageToMap(message));
    });

    // 7. TERMINATED.
    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('[FCM] Dibuka dari kondisi MATI');
      _openDetail(_messageToMap(initialMessage));
    }

    // 8. Local notification saat aplikasi mati.
    final launchDetails = await _localNotif.getNotificationAppLaunchDetails();

    final payload = launchDetails?.notificationResponse?.payload;

    if ((launchDetails?.didNotificationLaunchApp ?? false) && payload != null) {
      _openDetail(jsonDecode(payload) as Map<String, dynamic>);
    }
  }

  /// SUBSCRIBE TOPIC KELAS.
  static Future<void> subscribeToKelas() async {
    try {
      await _messaging.subscribeToTopic('kelas');
      debugPrint('[FCM] Berhasil subscribe topic kelas');
    } catch (e) {
      debugPrint('[FCM] Gagal subscribe topic kelas: $e');
      rethrow;
    }
  }

  /// UNSUBSCRIBE TOPIC KELAS.
  static Future<void> unsubscribeFromKelas() async {
    try {
      await _messaging.unsubscribeFromTopic('kelas');
      debugPrint('[FCM] Berhasil unsubscribe topic kelas');
    } catch (e) {
      debugPrint('[FCM] Gagal unsubscribe topic kelas: $e');
      rethrow;
    }
  }

  /// Menampilkan notifikasi FOREGROUND.
  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    debugPrint('[FCM] Pesan FOREGROUND: ${message.notification?.title}');

    final notification = message.notification;
    if (notification == null) return;
    final id = _notificationId(message);
    final accountName =
        _profileUid != null && _profileName?.trim().isNotEmpty == true
        ? _profileName!.trim()
        : 'Pengguna Firebase';
    final profilePhoto = _profileUid != null ? _profilePhotoUrl?.trim() : null;
    final profileBytes = profilePhoto != null && profilePhoto.isNotEmpty
        ? await _cachedImage(profilePhoto)
        : Uint8List(0);
    StyleInformation? style;
    final imageUrl = notification.android?.imageUrl;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final client = HttpClient();
        try {
          final request = await client.getUrl(Uri.parse(imageUrl));
          final response = await request.close();
          if (response.statusCode == HttpStatus.ok) {
            final bytes = await response
                .fold<BytesBuilder>(
                  BytesBuilder(),
                  (builder, chunk) => builder..add(chunk),
                )
                .then((builder) => builder.takeBytes());
            _imageCache[imageUrl] = bytes;
            style = BigPictureStyleInformation(
              ByteArrayAndroidBitmap(bytes),
              contentTitle: notification.title,
              summaryText: notification.body,
              hideExpandedLargeIcon: true,
            );
          }
        } finally {
          client.close(force: true);
        }
      } catch (error) {
        debugPrint('[FCM] Gagal memuat gambar notifikasi: $error');
      }
    }

    await _localNotif.show(
      id: id,
      title: accountName,
      body: notification.title == null
          ? notification.body
          : '${notification.title}\n${notification.body ?? ''}',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          largeIcon: profileBytes.isNotEmpty
              ? ByteArrayAndroidBitmap(profileBytes)
              : const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: style,
          subText: 'Sekarang',
          ticker: notification.title,
          autoCancel: true,
          actions: const [
            AndroidNotificationAction(
              'view_detail',
              'Lihat Detail',
              titleColor: Color(0xFF2563EB),
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              'delete_notification',
              'Hapus Notifikasi',
              titleColor: Color(0xFFDC2626),
              cancelNotification: true,
            ),
          ],
        ),
      ),
      payload: jsonEncode(_messageToMap(message)),
    );
  }

  static Future<Uint8List> _downloadImage(String url) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) return Uint8List(0);
      return await response
          .fold<BytesBuilder>(
            BytesBuilder(),
            (builder, chunk) => builder..add(chunk),
          )
          .then((builder) => builder.takeBytes());
    } catch (_) {
      return Uint8List(0);
    } finally {
      client.close(force: true);
    }
  }

  static Future<Uint8List> _cachedImage(String url) async =>
      _imageCache[url] ??= await _downloadImage(url);

  static Future<void> _handleNotificationResponse(
    NotificationResponse response,
  ) async {
    if (response.actionId == 'delete_notification') {
      if (response.id != null) await _localNotif.cancel(id: response.id!);
      return;
    }
    if (response.actionId != null && response.actionId != 'view_detail') return;
    final payload = response.payload;
    if (payload != null) {
      _openDetail(jsonDecode(payload) as Map<String, dynamic>);
    }
  }

  static int _notificationId(RemoteMessage message) {
    final payloadId = int.tryParse(
      message.data['notification_id']?.toString() ?? '',
    );
    if (payloadId != null) return payloadId;
    final source = message.messageId ?? jsonEncode(_messageToMap(message));
    var hash = 0x811c9dc5;
    for (final unit in source.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  /// Menggabungkan title, body, dan data.
  static Map<String, dynamic> _messageToMap(RemoteMessage message) {
    return {
      'title': message.notification?.title ?? '-',
      'body': message.notification?.body ?? '-',
      if (message.messageId != null) 'message_id': message.messageId!,
      if (message.notification?.android?.imageUrl != null)
        'image_url': message.notification!.android!.imageUrl!,
      ...message.data,
    };
  }

  /// Membuka halaman detail notifikasi.
  static void _openDetail(Map<String, dynamic> data) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openDetail(data));
      return;
    }

    final key =
        (data['notification_id'] ?? data['message_id'] ?? jsonEncode(data))
            .toString();
    if (_activeDetailKey == key) return;
    _activeDetailKey = key;

    navigator
        .push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 320),
            pageBuilder: (_, animation, secondaryAnimation) =>
                NotificationDetailScreen(data: data),
            transitionsBuilder: (_, animation, secondaryAnimation, child) {
              final reduceMotion = WidgetsBinding
                  .instance
                  .platformDispatcher
                  .accessibilityFeatures
                  .disableAnimations;
              if (reduceMotion) return child;
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                  child: child,
                ),
              );
            },
          ),
        )
        .whenComplete(() => _activeDetailKey = null);
  }
}
