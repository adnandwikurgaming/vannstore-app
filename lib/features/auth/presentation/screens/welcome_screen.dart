import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Bagian Gambar Lengkung Atas
            Container(
              height: MediaQuery.of(context).size.height * 0.55,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFD9C8B8), // Coklat muda
                    Color(0xFFE6B4C8), // Pink pastel
                    Color(0xFFB38CD9), // Ungu pastel
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.image_outlined,
                  color: Colors.white,
                  size: 60,
                ),
              ),
            ),

            // Bagian Teks dan Tombol
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Karya tangan,\ndibuat dengan hati.',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      color: AppColors.ink, // Warna dari temanmu
                      fontFamily: 'Fraunces', // Font dari temanmu
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Rajutan, anyaman, kerajinan kayu, perhiasan, dan lukisan langsung dari perajinnya.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.ink2,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Tombol Mulai Sekarang
                  ElevatedButton(
                    onPressed: () {
                      context.push('/register'); // Navigasi pakai GoRouter
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          AppColors.rose, // Warna marun dari temanmu
                      foregroundColor: AppColors.onRose,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Mulai sekarang',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Teks "Sudah punya akun?"
                  Center(
                    child: TextButton(
                      onPressed: () => context.push('/login'),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Sudah punya akun? ',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontFamily: 'PlusJakartaSans',
                          ),
                          children: [
                            TextSpan(
                              text: 'Masuk',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
