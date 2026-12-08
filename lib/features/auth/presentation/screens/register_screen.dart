import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String _selectedRole = 'Pembeli'; // Default pilihan

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(), // Kembali pakai GoRouter
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Buat akun',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Fraunces', // Font dari temanmu
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Daftar sebagai pembeli atau buka tokomu sendiri.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),

              // Pilihan Role (Pembeli / Penjual)
              Row(
                children: [
                  Expanded(
                    child: _buildRoleCard(
                      title: 'Pembeli',
                      subtitle: 'Belanja kerajinan',
                      icon: Icons.shopping_bag_outlined,
                      isSelected: _selectedRole == 'Pembeli',
                      onTap: () => setState(() => _selectedRole = 'Pembeli'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildRoleCard(
                      title: 'Penjual',
                      subtitle: 'Jual karyamu',
                      icon: Icons.storefront_outlined,
                      isSelected: _selectedRole == 'Penjual',
                      onTap: () => setState(() => _selectedRole = 'Penjual'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form Input
              const Text(
                'Nama lengkap',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Andi Saputra',
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Email',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const TextField(
                decoration: InputDecoration(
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
              const TextField(
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Minimal 8 karakter',
                  prefixIcon: Icon(Icons.lock_outline, color: AppColors.muted),
                  suffixIcon: Icon(
                    Icons.visibility_off_outlined,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Syarat & Ketentuan
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: true,
                    onChanged: (value) {},
                    activeColor: AppColors.rose, // Warna marun dari temanmu
                  ),
                  const Expanded(
                    child: Text(
                      'Saya setuju dengan Syarat Layanan dan Kebijakan Privasi VannStore.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tombol Daftar
              ElevatedButton(
                onPressed: () {
                  // Nanti kita sambungkan ke API di sini
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.rose,
                  foregroundColor: AppColors.onRose,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Daftar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 16),

              // Teks "Sudah punya akun?"
              Center(
                child: TextButton(
                  onPressed: () {
                    context.pop(); // Kembali ke Welcome
                  },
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
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Widget custom untuk kartu pilihan role
  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.roseTint : AppColors.surface,
          border: Border.all(
            color: isSelected ? AppColors.rose : AppColors.line,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: isSelected ? AppColors.rose : AppColors.ink2),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.rose,
                    size: 20,
                  )
                else
                  const Icon(
                    Icons.circle_outlined,
                    color: AppColors.line,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.ink,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
