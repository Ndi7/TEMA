import 'package:flutter/material.dart';
import '../widgets/status_card.dart';
import 'daftar_siswa_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../pages/notifikasi_page.dart';
import 'dart:io';
import '../services/auth_service.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final String? userPhoto;

  const HomePage({super.key, required this.userName, this.userPhoto});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List pendaftar = [];
  List notifList = []; // 🔥 TAMBAHAN
  bool isLoading = true;
  String? errorMessage;
  String? userPhoto;

  Future<void> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("user_id");

    if (userId != null) {
      final user = await AuthService.getUser(userId);

      if (user != null) {
        setState(() {
          userPhoto = user.photo;
        });
      }
    }
  }

  Future<void> getPendaftar() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("user_id");

      final response = await http.post(
        Uri.parse("https://tevacentre.site/api/pendaftaran/user"),
        body: {"user_id": (userId ?? 0).toString()},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          pendaftar = data['data'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Server error (${response.statusCode})";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Tidak bisa terhubung ke server";
        isLoading = false;
      });
    }
  }

  // 🔥 TAMBAHAN: AMBIL NOTIF DARI DATABASE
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
    });
  }

  String formatTanggal(String? tanggal) {
    if (tanggal == null || tanggal.isEmpty) return "-";

    try {
      DateTime utcTime = DateTime.parse(tanggal);
      DateTime wibTime = utcTime.add(const Duration(hours: 7));

      return DateFormat("dd MMMM yyyy, HH.mm", "id_ID").format(wibTime) +
          " WIB";
    } catch (e) {
      return tanggal;
    }
  }

  @override
  void initState() {
    super.initState();
    getUserData();
    getPendaftar();
    getNotifikasi(); // 🔥 TAMBAHAN
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    getUserData(); // 🔥 AUTO REFRESH FOTO
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff006FB8);

    return Container(
      color: const Color(0xffF2F4F7),
      child: Stack(
        children: [
          Column(
            children: [
              Container(
                height: 160,
                padding: const EdgeInsets.only(top: 30, left: 10, right: 20),
                color: primaryBlue,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              (userPhoto != null && userPhoto!.isNotEmpty)
                              ? (userPhoto!.startsWith('/'))
                                    ? FileImage(File(userPhoto!))
                                          as ImageProvider
                                    : NetworkImage(
                                        "https://tevacentre.site/uploads/$userPhoto",
                                      )
                              : null,
                          child: (userPhoto == null || userPhoto!.isEmpty)
                              ? Icon(Icons.person, color: primaryBlue)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Hi. ${widget.userName}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // 🔔 NOTIF
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          PageRouteBuilder(
                            transitionDuration: const Duration(
                              milliseconds: 400,
                            ),
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    const NotifikasiPage(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  return SlideTransition(
                                    position: Tween(
                                      begin: const Offset(1, 0), // dari kanan
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                          ),
                        );

                        // 🔥 REFRESH NOTIF SETELAH KEMBALI
                        getNotifikasi();
                      },
                      child: Stack(
                        children: [
                          const Icon(
                            Icons.notifications,
                            color: Colors.white,
                            size: 24,
                          ),

                          if (getJumlahNotif() > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '${getJumlahNotif()}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Expanded(child: Container(color: const Color(0xffF2F4F7))),
            ],
          ),

          Positioned(
            top: 130,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: RefreshIndicator(
                onRefresh: () async {
                  await getPendaftar();
                  await getNotifikasi(); // 🔥 biar sinkron
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  children: [
                    const _WelcomeCard(),
                    const SizedBox(height: 16),

                    const Text(
                      "Status siswa",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(child: CircularProgressIndicator()),
                      ),

                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ),

                    if (!isLoading && errorMessage == null)
                      ...pendaftar.map((siswa) {
                        Color statusColor = Colors.orange;

                        if (siswa['status'] == "DITERIMA") {
                          statusColor = Colors.green;
                        } else if (siswa['status'] == "DITOLAK") {
                          statusColor = Colors.red;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: StatusCard(
                            id: siswa['id'] ?? 0,
                            nama: siswa['nama'] ?? "-",
                            kelas: siswa['kelas'] ?? "-",
                            tanggal: formatTanggal(siswa['created_at']),
                            status: siswa['status'] ?? "MENUNGGU",
                            statusColor: statusColor,
                            foto: siswa['foto'],
                            mapelWajib: siswa['mapel_wajib'],
                            mapelReguler: siswa['mapel_reguler'],
                            mapelEkskul: siswa['mapel_ekskul'],
                            biaya: siswa['total_harga'] ?? 0,
                            paymentStatus: siswa['payment']?['status'],
                          ),
                        );
                      }).toList(),

                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 30,
            right: 25,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryBlue,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: IconButton(
                icon: const Icon(Icons.person_add, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 400),
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const DaftarSiswaPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            return SlideTransition(
                              position:
                                  Tween(
                                    begin: const Offset(
                                      0,
                                      1,
                                    ), // 🔥 dari bawah (beda dari notif)
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOut,
                                    ),
                                  ),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                    ),
                  ).then((_) {
                    getPendaftar();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 FIX: sekarang dari database notif
  int getJumlahNotif() {
    return notifList.where((n) => n['is_read'] == 0).length;
  }
}

// ===== WELCOME CARD =====
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat datang!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff006FB8),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Majukan generasi muda.",
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
          ClipOval(
            child: Image.asset(
              'assets/edu_icon.png',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
