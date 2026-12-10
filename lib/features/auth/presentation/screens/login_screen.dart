import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/blob_background.dart';
import '../../data/auth_repository.dart'; // Tambahkan ini untuk CurrentUser

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Email dan password wajib diisi');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final api = context.read<ApiClient>();
      final tokenStorage = context.read<TokenStorage>();

      final response = await api.post(
        '/login',
        data: {
          'email': _emailController.text,
          'password': _passwordController.text,
        },
      );

      if (response != null &&
          response['data'] != null &&
          response['data']['token'] != null) {
        final token = response['data']['token'];

        await tokenStorage.write(token);

        if (!mounted) return;

        // --- PERUBAHAN DI SINI ---
        // Gunakan CurrentUser untuk menentukan rute
        final currentUser = CurrentUser.fromJson(
          Map<String, dynamic>.from(response['data']['user'] as Map),
        );
        context.go(currentUser.homeRoute);
        // -------------------------
      } else {
        setState(() => _errorMessage = 'Respons tidak valid dari server');
      }
    } catch (e) {
      setState(
        () => _errorMessage = e.toString().replaceAll('ApiException: ', ''),
      );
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
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero (Figma 04 · Masuk): kartu 342 × 302, background blob,
              // judul di kiri atas, cincin emas terpotong di bawah.
              SizedBox(
                height: 260,
                width: double.infinity,
                child: BlobBackground(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 25,
                        top: 27,
                        right: 100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Login and Discover', style: AppText.title),
                            const SizedBox(height: 6),
                            Text(
                              'make yourself sparkle just like the golden rings below.',
                              style: AppText.bodyMuted.copyWith(
                                color: AppColors.ink,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: -70,
                        child: Center(child: _GoldRings(size: 200)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Selamat datang',
                style: AppText.display,
              ),
              const SizedBox(height: 8),
              const Text(
                'Masuk untuk belanja atau mengelola tokomu.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 32),
              const Text(
                'Email',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'nama@email.com',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Password',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _isObscure,
                decoration: InputDecoration(
                  hintText: 'Masukkan password',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: AppColors.muted,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isObscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                    ),
                    onPressed: () {
                      setState(() => _isObscure = !_isObscure);
                    },
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: AppText.sizeBody,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.rose,
                  foregroundColor: AppColors.onRose,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: AppText.sizeHeading,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.push('/register'),
                  child: RichText(
                    text: TextSpan(
                      text: 'Belum punya akun? ',
                      style: AppText.body.copyWith(color: AppColors.muted),
                      children: [
                        TextSpan(
                          text: 'Daftar',
                          style: TextStyle(
                            color: AppColors.rose,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dua cincin emas yang saling mengait, pengganti sementara ilustrasi
/// "cincenpeace" di Figma (vektornya belum diekspor).
class _GoldRings extends StatelessWidget {
  const _GoldRings({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size * 1.5, size), painter: _GoldRingsPainter());
}

class _GoldRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.42;
    final stroke = r * 0.16;
    final centers = [
      Offset(size.width / 2 - r * 0.55, size.height / 2),
      Offset(size.width / 2 + r * 0.55, size.height / 2),
    ];
    for (final c in centers) {
      final rect = Rect.fromCircle(center: c, radius: r);
      // bayangan lembut
      canvas.drawCircle(
        c.translate(0, stroke * 0.6),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = const Color(0x33000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF1C9), Color(0xFFD9A441), Color(0xFF9C6B1E), Color(0xFFF2D27A)],
            stops: [0, 0.4, 0.7, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_GoldRingsPainter old) => false;
}
