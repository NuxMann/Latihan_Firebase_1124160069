import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:login_firebase/api/api_config.dart';
import 'package:login_firebase/models/app_notification.dart';
import 'package:login_firebase/models/user_profile.dart';

/// Error dari API, berisi pesan yang siap ditampilkan ke user.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// Error per field dari server.
  final Map<String, String> fieldErrors;

  ApiException(this.message, {this.statusCode, this.fieldErrors = const {}});

  @override
  String toString() => message;
}

/// Semua komunikasi aplikasi dengan backend ada di sini.
/// Screen tidak memanggil HTTP secara langsung.
class ApiService {
  ApiService._();

  // ================================================================
  // BAGIAN 1 — REQUEST ENGINE
  // ================================================================

  /// Header untuk request yang membutuhkan autentikasi.
  static Future<Map<String, String>> _headers() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw ApiException('Anda belum login', statusCode: 401);
    }

    final idToken = await user.getIdToken();

    return {
      'Authorization': 'Bearer $idToken',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  /// Mengirim request publik tanpa Firebase ID Token.
  static Future<Map<String, dynamic>> _sendPublic(String path) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$path');

    http.Response response;

    try {
      response = await http
          .get(url, headers: {'Accept': 'application/json'})
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi nanti.');
    } on http.ClientException catch (e) {
      throw ApiException(
        'Tidak bisa terhubung ke server '
        '(${ApiConfig.baseUrl}).\n${e.message}',
      );
    }

    debugPrint('[API PUBLIC] GET $path → ${response.statusCode}');

    Map<String, dynamic> json;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format JSON tidak sesuai');
      }

      json = decoded;
    } on FormatException {
      throw ApiException(
        'Respons server bukan JSON '
        '(status ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        json['success'] != true) {
      throw ApiException(
        json['message']?.toString() ?? 'Gagal mengambil data dari server',
        statusCode: response.statusCode,
      );
    }

    return json;
  }

  /// Mengirim request terautentikasi ke backend.
  static Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$path');
    final headers = await _headers();
    final encoded = body == null ? null : jsonEncode(body);

    http.Response response;

    try {
      final Future<http.Response> request = switch (method) {
        'GET' => http.get(url, headers: headers),
        'POST' => http.post(url, headers: headers, body: encoded),
        'PUT' => http.put(url, headers: headers, body: encoded),
        'PATCH' => http.patch(url, headers: headers, body: encoded),
        'DELETE' => http.delete(url, headers: headers, body: encoded),
        _ => throw ArgumentError('Method tidak dikenal: $method'),
      };

      response = await request.timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi nanti.');
    } on http.ClientException catch (e) {
      throw ApiException(
        'Tidak bisa terhubung ke server '
        '(${ApiConfig.baseUrl}).\n${e.message}',
      );
    }

    debugPrint('[API] $method $path → ${response.statusCode}');

    Map<String, dynamic> json;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format JSON tidak sesuai');
      }

      json = decoded;
    } on FormatException {
      throw ApiException(
        'Respons server bukan JSON '
        '(status ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    if (json['success'] != true) {
      final errors =
          (json['errors'] as Map?)?.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          ) ??
          {};

      throw ApiException(
        json['message']?.toString() ?? 'Terjadi kesalahan',
        statusCode: response.statusCode,
        fieldErrors: errors,
      );
    }

    return json;
  }

  static Future<void>? _googleSignInInitialization;

  /// Login menggunakan akun Google dan sinkronisasi ke MySQL.
  static Future<UserProfile> signInWithGoogle() async {
    try {
      // Inisialisasi Google Sign-In satu kali.
      _googleSignInInitialization ??= GoogleSignIn.instance.initialize();

      await _googleSignInInitialization!;

      // Tampilkan pemilihan akun Google.
      final googleUser = await GoogleSignIn.instance.authenticate();

      // Ambil ID Token Google.
      final googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw ApiException('Token autentikasi Google tidak tersedia.');
      }

      // Buat Firebase credential.
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Login ke Firebase Authentication.
      await FirebaseAuth.instance.signInWithCredential(credential);

      // Sinkronisasi pengguna ke database MySQL melalui Flask.
      return await login();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw ApiException('Login Google dibatalkan');
      }

      throw ApiException('Login Google gagal: ${e.description ?? e.code.name}');
    } on FirebaseAuthException catch (e) {
      throw ApiException(
        e.message ?? 'Autentikasi Firebase dengan Google gagal',
      );
    }
  }

  // ================================================================
  // BAGIAN 2 — AUTHENTICATION & PROFILE
  // ================================================================

  /// POST /api/me/login
  static Future<UserProfile> login() async {
    final json = await _send('POST', '/me/login');

    return UserProfile.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// GET /api/me
  static Future<UserProfile> getProfile() async {
    final json = await _send('GET', '/me');

    return UserProfile.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// PUT /api/me
  static Future<UserProfile> updateProfile({
    required String name,
    required String nim,
    required String prodi,
    int? angkatan,
    String? phone,
  }) async {
    final json = await _send(
      'PUT',
      '/me',
      body: {
        'name': name,
        'nim': nim,
        'prodi': prodi,
        'angkatan': angkatan,
        'phone': phone,
      },
    );

    return UserProfile.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// GET /api/prodi-list
  /// Mengambil daftar program studi tanpa autentikasi.
  static Future<List<String>> getProdiList() async {
    final json = await _sendPublic('/prodi-list');

    final data = json['data'];

    if (data is! List) {
      throw ApiException('Format daftar program studi tidak valid');
    }

    return data.whereType<String>().toList();
  }

  // ================================================================
  // BAGIAN 3 — FCM DEVICE
  // ================================================================

  /// POST /api/me/devices
  static Future<void> registerDevice(String fcmToken) async {
    await _send(
      'POST',
      '/me/devices',
      body: {'fcm_token': fcmToken, 'platform': defaultTargetPlatform.name},
    );
  }

  /// DELETE /api/me/devices/{token}
  static Future<void> unregisterDevice(String fcmToken) async {
    await _send('DELETE', '/me/devices/${Uri.encodeComponent(fcmToken)}');
  }

  // ================================================================
  // BAGIAN 4 — NOTIFICATIONS
  // ================================================================

  /// GET /api/me/notifications
  static Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
  }) async {
    final query = unreadOnly ? '?unread=1' : '';

    final json = await _send('GET', '/me/notifications$query');

    final list = (json['data'] as List)
        .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
        .toList();

    return NotificationPage(
      items: list,
      unreadCount: json['unread_count'] as int,
    );
  }

  /// PATCH /api/me/notifications/{id}/read
  static Future<void> markAsRead(int notificationId) async {
    await _send('PATCH', '/me/notifications/$notificationId/read');
  }

  /// PATCH /api/me/notifications/read-all
  static Future<void> markAllAsRead() async {
    await _send('PATCH', '/me/notifications/read-all');
  }

  /// DELETE /api/me/notifications/{id}
  static Future<void> deleteNotification(int notificationId) async {
    await _send('DELETE', '/me/notifications/$notificationId');
  }

  /// Membuat akun Firebase kemudian mendaftarkan user ke MySQL.
  static Future<UserProfile> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // 1. Buat akun di Firebase Authentication.
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      final user = credential.user;

      if (user == null) {
        throw ApiException('Gagal membuat akun Firebase');
      }

      // 2. Simpan nama pengguna di Firebase.
      await user.updateDisplayName(name.trim());

      // 3. Refresh token agar klaim nama terbaru tersedia.
      await user.getIdToken(true);

      // 4. Daftarkan user ke database melalui Flask.
      return await login();
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'Email sudah terdaftar';
          break;
        case 'invalid-email':
          message = 'Format email tidak valid';
          break;
        case 'weak-password':
          message = 'Password terlalu lemah';
          break;
        case 'network-request-failed':
          message = 'Tidak dapat terhubung ke Firebase';
          break;
        default:
          message = e.message ?? 'Gagal membuat akun';
      }

      throw ApiException(message);
    }
  }
}
