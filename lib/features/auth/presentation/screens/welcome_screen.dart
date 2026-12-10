import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/blob_background.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero (Figma 01 · Welcome): kartu 342 × 488 dengan background
            // blob yang diputar 90°, chip di kiri bawah.
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.52,
                  width: double.infinity,
                  child: BlobBackground(
                    quarterTurns: 1,
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(
                            Icons.image_outlined,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                        Positioned(
                          left: 20,
                          bottom: 18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: AppColors.rose,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '100% buatan tangan perajin lokal',
                                  style: AppText.caption.copyWith(
                                    color: AppColors.ink,
                                    fontWeight: FontWeight.w600,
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
              ),
            ),

            // Bagian Teks dan Tombol
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Karya tangan,\ndibuat dengan hati.',
                    style: AppText.display,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Rajutan, anyaman, kerajinan kayu, perhiasan, dan lukisan langsung dari perajinnya.',
                    style: TextStyle(
                      fontSize: AppText.sizeBody,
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
                        fontSize: AppText.sizeHeading,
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
                        text: TextSpan(
                      text: 'Sudah punya akun? ',
                      style: AppText.body.copyWith(color: AppColors.muted),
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
