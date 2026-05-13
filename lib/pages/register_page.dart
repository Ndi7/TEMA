import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controller untuk mengambil input dari user
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _notelponController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordcheckController = TextEditingController();

  // Membersihkan controller agar tidak terjadi memory leak
  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _notelponController.dispose();
    _passwordController.dispose();
    _passwordcheckController.dispose();
    super.dispose();
  }

  // Fungsi utama untuk proses registrasi
  void _register() async {
    // Validasi: semua field wajib diisi
    if (_usernameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _notelponController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _passwordcheckController.text.isEmpty) {
      // Tampilkan pesan jika ada field kosong
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Harap isi semua kolom')));
      return;
    }

    // Validasi: password dan konfirmasi password harus sama
    if (_passwordController.text != _passwordcheckController.text) {
      // Tampilkan pesan jika tidak cocok
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password tidak cocok')),
      );
      return;
    }

    // Kirim data ke API melalui AuthService
    final success = await AuthService.register(
      _usernameController.text.trim(),
      _emailController.text.trim(),
      _notelponController.text.trim(),
      _passwordController.text.trim(),
    );

    // Pastikan widget masih aktif sebelum lanjut
    if (!mounted) return;

    if (success) {
      // Jika registrasi berhasil
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Register Berhasil')));

      // Kembali ke halaman login
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Register Gagal')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 350),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Judul halaman
                  const Text(
                    "Daftar Akun",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),

                  // Input nama pengguna
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input email
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input nomor telepon
                  TextField(
                    controller: _notelponController,
                    decoration: const InputDecoration(
                      labelText: 'No Telepon',
                      prefixIcon: Icon(Icons.phone),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // input password
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi',
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // input konfirmasi password
                  TextField(
                    controller: _passwordcheckController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Konfirmasi Kata Sandi',
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tombol untuk submit registrasi
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('Daftar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
