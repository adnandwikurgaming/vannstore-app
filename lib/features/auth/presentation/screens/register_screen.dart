import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _storeNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _selectedRole = 'pembeli'; // Default awal pembeli
  bool _isObscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _storeNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi semua data')),
      );
      return;
    }

    if (_passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 8 karakter')),
      );
      return;
    }

    if (_passwordController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password tidak sama')),
      );
      return;
    }

    if (_selectedRole == 'penjual' && _storeNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama toko wajib diisi untuk penjual')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiClient>();

      final payload = {
        'name': _nameController.text,
        'email': _emailController.text,
        'password': _passwordController.text,
        // Backend memakai aturan "confirmed": wajib ada password_confirmation.
        'password_confirmation': _confirmController.text,
        'role': _selectedRole,
      };

      if (_selectedRole == 'penjual') {
        payload['store_name'] = _storeNameController.text;
      }

      await api.post('/register', data: payload);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran berhasil! Silakan login.')),
      );

      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Cek apakah user sedang memilih penjual
    final isPenjual = _selectedRole == 'penjual';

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
              // Teks Judul Dinamis
              Text(
                isPenjual ? 'Buka toko' : 'Buat akun',
                style: AppText.display,
              ),
              const SizedBox(height: 8),
              Text(
                isPenjual
                    ? 'Lengkapi data toko supaya pembeli mengenalmu.'
                    : 'Daftar sebagai pembeli atau buka tokomu sendiri.',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),

              // Pilihan Role
              Row(
                children: [
                  Expanded(
                    child: _buildRoleCard(
                      title: 'Pembeli',
                      subtitle: 'Belanja kerajinan',
                      icon: Icons.shopping_bag_outlined,
                      isSelected: _selectedRole == 'pembeli',
                      onTap: () => setState(() => _selectedRole = 'pembeli'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildRoleCard(
                      title: 'Penjual',
                      subtitle: 'Jual karyamu',
                      icon: Icons.storefront_outlined,
                      isSelected: _selectedRole == 'penjual',
                      onTap: () => setState(() => _selectedRole = 'penjual'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form Nama Lengkap
              const Text(
                'Nama lengkap',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Rina Rahayu',
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Form Nama Toko (Hanya muncul jika Penjual)
              if (isPenjual) ...[
                const Text(
                  'Nama toko',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _storeNameController,
                  decoration: InputDecoration(
                    hintText: 'Rajut Rina',
                    prefixIcon: const Icon(
                      Icons.store_outlined,
                      color: AppColors.rose,
                    ), // Ikon marun
                    // Memberikan border marun saat aktif
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.rose,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tampil di setiap produk & pesananmu.',
                  style: TextStyle(fontSize: AppText.sizeCaption, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
              ],

              // Form Email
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

              // Form Password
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
                  hintText: 'Minimal 8 karakter',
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
              const SizedBox(height: 16),

              // Form Konfirmasi Password
              const Text(
                'Konfirmasi password',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmController,
                obscureText: _isObscure,
                decoration: const InputDecoration(
                  hintText: 'Ulangi password',
                  prefixIcon: Icon(
                    Icons.lock_outline,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Daftar Dinamis
              ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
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
                    : Text(
                        isPenjual ? 'Daftar sebagai penjual' : 'Daftar',
                        style: const TextStyle(
                          fontSize: AppText.sizeHeading,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              Center(
                child: TextButton(
                  onPressed: () => context.pop(),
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
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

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
                fontSize: AppText.sizeHeading,
                color: AppColors.ink,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: AppText.sizeCaption, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
