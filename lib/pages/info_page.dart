import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff006FB8);

    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),
      body: Column(
        children: [
          // ===== HEADER =====
          Container(
            height: 160,
            padding: const EdgeInsets.only(top: 40, left: 20),
            width: double.infinity,
            color: primaryBlue,
            child: const Text(
              "Informasi",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // ===== KONTEN =====
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: ListView(
                children: const [
                  _InfoCard(
                    title: "Tentang Aplikasi",
                    content:
                        "Aplikasi ini dibuat untuk membantu proses belajar mengajar secara efektif dan menyenangkan.",
                  ),
                  SizedBox(height: 16),
                  _InfoCard(title: "Versi Aplikasi", content: "v1.0.0"),
                  SizedBox(height: 16),
                  _InfoCard(
                    title: "Kontak",
                    content: "Email: support@contoh.com",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String content;

  const _InfoCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
