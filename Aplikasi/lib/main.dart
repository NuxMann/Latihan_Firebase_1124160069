import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:login_firebase/screens/register_screen.dart';

import 'package:login_firebase/firebase_options.dart';
import 'package:login_firebase/notification_service.dart';
import 'package:login_firebase/screens/dashboard_screen.dart';

import 'package:login_firebase/api/api_service.dart';
import 'package:flutter/services.dart';



Future<void> printFirebaseIdToken() async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('[FIREBASE] User belum login');
      return;
    }

    final idToken = await user.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      debugPrint('[FIREBASE] ID Token tidak tersedia');
      return;
    }

    final parts = idToken.split('.');

    if (parts.length != 3) {
      debugPrint('[FIREBASE] Format JWT tidak valid');
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: idToken),
    );

    debugPrint('[FIREBASE] ID Token berhasil disalin ke clipboard');
    debugPrint('[FIREBASE] Jumlah segmen: ${parts.length}');
    debugPrint('[FIREBASE] UID: ${user.uid}');
  } catch (e) {
    debugPrint('[FIREBASE] Gagal mengambil ID Token: $e');
  }
}



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background message handler
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // Initialize notification service
  await NotificationService.init();

  // Run application after initialization completes
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Auth Simple',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const AuthWrapper(),
    );
  }
}

/// Widget penyaring untuk menentukan halaman mana yang dirender
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Menampilkan loading saat mengecek status
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // Jika terdapat data user (sudah login), tampilkan halaman info
        if (snapshot.hasData) {
          // [Materi 9] Dashboard baru yang terhubung ke backend API
          return DashboardScreen(
            key: ValueKey(snapshot.data!.uid), // ganti akun → layar baru
            user: snapshot.data!,
          );
        }


        // Jika tidak ada data user, tampilkan halaman login
        return const LoginScreen();
      },
    );
  }
}

/// Halaman Login
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _rememberLogin = true;
  String? _errorMessage;

  Future<void> _login() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  try {
    final credential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    // Firebase Auth menyimpan sesi secara persisten secara default.
    if (!_rememberLogin && credential.user != null) {
      await FirebaseAuth.instance.signOut();
      return;
    }

    // Ambil Firebase ID Token setelah login berhasil.
    // await printFirebaseIdToken();

    // AuthWrapper otomatis mendeteksi perubahan status login.
  } on FirebaseAuthException catch (e) {
    if (mounted) {
      setState(() {
        _errorMessage = e.message ?? 'Terjadi kesalahan saat login.';
      });
    }
  } catch (e) {
    debugPrint('[LOGIN] Error: $e');

    if (mounted) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan saat login.';
      });
    }
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ApiService.signInWithGoogle();
    } on ApiException catch (e) {
      if (!mounted || e.message == 'Login Google dibatalkan') return;

      setState(() => _errorMessage = e.message);
    } catch (e) {
      if (!mounted) return;

      setState(() => _errorMessage = 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: Stack(
        children: [
          const Positioned.fill(child: _LoginIllustration()),
          SafeArea(
            child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F0FF),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.lock_person_rounded, size: 38, color: Color(0xFF356AE6)),
                  ),
                  const SizedBox(height: 32),
                  const Text('Selamat datang', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF17233C))),
                  const SizedBox(height: 8),
                  Text('Masuk untuk melanjutkan ke akun Anda.', style: TextStyle(fontSize: 15, color: Colors.blueGrey.shade600)),
                  const SizedBox(height: 30),
                  Card(
                    elevation: 8,
                    shadowColor: const Color(0x1A17233C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                              child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade700), textAlign: TextAlign.center),
                            ),
                            const SizedBox(height: 18),
                          ],
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: const Icon(Icons.email_outlined),
                              filled: true,
                              fillColor: const Color(0xFFF7F9FC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            onSubmitted: (_) => _isLoading ? null : _login(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              filled: true,
                              fillColor: const Color(0xFFF7F9FC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 6),
                          CheckboxListTile(
                            value: _rememberLogin,
                            onChanged: _isLoading
                                ? null
                                : (value) => setState(() => _rememberLogin = value ?? false),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const Text('Ingat saya', style: TextStyle(fontSize: 14)),
                            subtitle: const Text('Tetap masuk di perangkat ini', style: TextStyle(fontSize: 12)),
                            activeColor: const Color(0xFF356AE6),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF356AE6),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                          ),

                          const SizedBox(height: 16),

                          OutlinedButton(
                            onPressed: _isLoading ? null : _signInWithGoogle,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 54),
                              foregroundColor: const Color(0xFF17233C),
                              side: const BorderSide(color: Color(0xFFD8DFEA)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.network(
                                        'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                                        width: 22,
                                        height: 22,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(Icons.g_mobiledata, size: 28);
                                        },
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        'Masuk dengan Google',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),

                          const SizedBox(height: 8),

                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                    child: const Text(
                      'Belum punya akun? Daftar sekarang',
                      style: TextStyle(
                        color: Color(0xFF356AE6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // const SizedBox(height: 24),
                  Text('Aman dan mudah dengan Firebase', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 13)),
                ],
              ),
            ),
          ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginIllustration extends StatefulWidget {
  const _LoginIllustration();

  @override
  State<_LoginIllustration> createState() => _LoginIllustrationState();
}

class _LoginIllustrationState extends State<_LoginIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final lift = math.sin(_controller.value * math.pi) * 14;
        return Stack(
          children: [
            Positioned(
              top: -110 + lift,
              right: -95,
              child: _blob(300, const Color(0xFFDCE8FF)),
            ),
            Positioned(
              bottom: -150 - lift,
              left: -100,
              child: _blob(340, const Color(0xFFE4F3F4)),
            ),
            Positioned(
              top: 105 + lift,
              right: 38,
              child: Icon(Icons.auto_awesome, size: 28, color: Colors.blue.shade200),
            ),
            Positioned(
              bottom: 110 + lift,
              right: 58,
              child: Icon(Icons.circle, size: 12, color: Colors.teal.shade200),
            ),
          ],
        );
      },
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _LedNameDisplay extends StatefulWidget {
  final String name;

  const _LedNameDisplay({required this.name});

  @override
  State<_LedNameDisplay> createState() => _LedNameDisplayState();
}

class _LedNameDisplayState extends State<_LedNameDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (widget.name.length * 180).clamp(2200, 9000)),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const ledColors = [
      Color(0xFFFF4D6D), // merah
      Color(0xFFFFB84D), // jingga
      Color(0xFFFFFF5C), // kuning
      Color(0xFF62FF8E), // hijau
      Color(0xFF55E7FF), // biru muda
      Color(0xFF6790FF), // biru
      Color(0xFFD66BFF), // ungu
    ];

    return Container(
      height: 54,
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: const Color(0xFF080D0A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF26352B)),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _LedGridPainter()),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => LayoutBuilder(
              builder: (context, constraints) {
                // Tambahkan ruang untuk huruf lebar dan letter spacing agar
                // karakter terakhir tidak terpotong pada nama yang panjang.
                final textWidth = (widget.name.length * 16.0 + 36).clamp(190.0, 700.0);
                final x = constraints.maxWidth -
                    _controller.value * (constraints.maxWidth + textWidth);
                return Transform.translate(
                  offset: Offset(x, 0),
                  child: SizedBox(
                    width: textWidth,
                    height: constraints.maxHeight,
                    child: Center(
                      child: Text(
                        widget.name.toUpperCase(),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          foreground: Paint()
                            ..shader = const LinearGradient(
                              colors: ledColors,
                            ).createShader(const Rect.fromLTWH(0, 0, 700, 54)),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          fontFamily: 'monospace',
                          shadows: const [
                            Shadow(color: Color(0xFF62FF8E), blurRadius: 8),
                            Shadow(color: Color(0xFF55E7FF), blurRadius: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LedGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x1F68FF8A);
    const spacing = 7.0;
    for (double y = 4; y < size.height; y += spacing) {
      for (double x = 4; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.blue, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
