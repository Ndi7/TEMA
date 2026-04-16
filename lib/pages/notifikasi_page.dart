import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List notifList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getNotifikasi();
  }

  // 🔥 AMBIL DATA NOTIF DARI DATABASE
  Future<void> getNotifikasi() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("user_id");

    final response = await http.post(
      Uri.parse("https://tevacentre.site/api/notifikasi/user"),
      body: {"user_id": userId.toString()},
    );

    final data = json.decode(response.body);

    setState(() {
      notifList = data['data'];
      isLoading = false;
    });
  }

  // 🔥 MARK AS READ KE DATABASE
  Future<void> markAsRead(int id) async {
    await http.post(
      Uri.parse("https://tevacentre.site/api/notifikasi/read"),
      body: {"id": id.toString()},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),

      appBar: AppBar(
        title: const Text("Notifikasi"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifList.length,
              itemBuilder: (context, index) {
                final notif = notifList[index];

                bool isRead = notif["is_read"] == 1;

                return GestureDetector(
                  onTap: () async {
                    // 🔥 UPDATE UI LANGSUNG
                    setState(() {
                      notif["is_read"] = 1;
                    });

                    // 🔥 UPDATE KE DATABASE
                    await markAsRead(notif["id"]);

                    print("Klik notif: ${notif['judul']}");
                  },

                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),

                      /// 🔥 BORDER DINAMIS
                      border: Border.all(
                        color: isRead
                            ? Colors.grey.shade300
                            : const Color(0xff006FB8),
                        width: isRead ? 1 : 1.5,
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notif['judul'] ?? "-",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notif['pesan'] ?? "-",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
