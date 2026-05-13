import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:flutter/gestures.dart';
import 'register_page.dart';
import 'main_page.dart';
import '../main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controller untuk mengambil input dari user
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // Hapus controller dari memori biar tidak terjadi memory leak
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Fungsi utama untuk proses login
  void _login() async {
    // Ambil input user dan hilangkan spasi
    final email = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    // Validasi input tidak boleh kosong
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Harap isi semua kolom')));
      return;
    }

    // Kirim data login ke API melalui AuthService
    final user = await AuthService.login(email, password);

    if (!mounted) return;

    if (user != null) {
      // Ambil instance SharedPreferences
      final prefs = await SharedPreferences.getInstance();

      // Simpan data user ke local storage
      await prefs.setInt("user_id", user.id);
      await prefs.setString("phone", user.phone ?? "");
      await prefs.setString("address", user.address ?? "");

      // Tampilkan notifikasi login berhasil
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Login Berhasil')));

      // Pindah ke halaman utama
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainPage(
            userId: user.id,
            userName: user.name,
            email: user.email,
            phone: user.phone,
            address: user.address,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Login Gagal')));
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
                  // Logo aplikasi
                  Image.asset('assets/logo.png', height: 180),
                  const SizedBox(height: 30),

                  // Input email
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input password
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi',
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tombol login
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('Masuk'),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Navigasi ke halaman register
                  RichText(
                    text: TextSpan(
                      text: 'Belum punya akun? ',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                      children: [
                        TextSpan(
                          text: 'Daftar',
                          style: const TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterPage(),
                                ),
                              );
                            },
                        ),
                      ],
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
