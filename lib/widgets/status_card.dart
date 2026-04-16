import 'package:flutter/material.dart';
import 'dart:convert';
import '../pages/pembayaran_page.dart';

class StatusCard extends StatelessWidget {
  final int id;
  final String nama;
  final String kelas;
  final String tanggal;
  final String status;
  final Color statusColor;
  final String? foto;

  final String? mapelWajib;
  final String? mapelReguler;
  final String? mapelEkskul;
  final int biaya;
  final String? paymentStatus;

  const StatusCard({
    super.key,
    required this.id,
    required this.nama,
    required this.kelas,
    required this.tanggal,
    required this.status,
    required this.statusColor,
    this.foto,
    this.mapelWajib,
    this.mapelReguler,
    this.mapelEkskul,
    required this.biaya,
    this.paymentStatus,
  });

  String getMapel() {
    List<String> semua = [];

    void parseMapel(String? data) {
      if (data == null || data.isEmpty || data == "[]") return;

      try {
        final decoded = jsonDecode(data);

        if (decoded is List) {
          for (var item in decoded) {
            if (item is Map && item.containsKey("nama")) {
              semua.add(item["nama"].toString());
            }
          }
        }
      } catch (e) {}
    }

    parseMapel(mapelWajib);
    parseMapel(mapelReguler);
    parseMapel(mapelEkskul);

    if (semua.isEmpty) return "-";

    return semua.map((e) => "• $e").join("\n");
  }

  // ✅ TAMBAHAN: STATUS TEXT ATAS
  String getDisplayStatus() {
    if (paymentStatus == "ditolak") return "DITOLAK";
    if (paymentStatus == "menunggu") return "MENUNGGU";
    if (paymentStatus == "diterima") return "DITERIMA";
    return status;
  }

  // ✅ TAMBAHAN: WARNA STATUS
  Color getStatusColor() {
    if (paymentStatus == "ditolak") return Colors.red;
    if (paymentStatus == "menunggu") return Colors.orange;
    if (paymentStatus == "diterima") return Colors.green;
    return statusColor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xff2E86C1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: (foto != null && foto!.isNotEmpty)
                      ? Builder(
                          builder: (context) {
                            final fileName = foto!.split('/').last;

                            return Image.network(
                              "https://tevacentre.site/uploads/$fileName?t=${DateTime.now().millisecondsSinceEpoch}",
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                print("ERROR LOAD IMAGE: $error");
                                return const Icon(
                                  Icons.person,
                                  color: Color(0xff1672B8),
                                );
                              },
                            );
                          },
                        )
                      : const Icon(Icons.person, color: Color(0xff1672B8)),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(kelas, style: const TextStyle(color: Colors.white70)),
                    Text(
                      tanggal,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: getStatusColor(), // ✅ FIX WARNA
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  getDisplayStatus(), // ✅ FIX TEXT
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: Colors.white30),
          const SizedBox(height: 8),

          /// MAPEL + BIAYA (TIDAK DIUBAH)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Mata Pelajaran",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      getMapel(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Biaya Les",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Rp. $biaya",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          /// TOMBOL
          if (status == "DITERIMA") ...[
            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),

                // ✅ FIX: bisa klik lagi kalau ditolak
                onPressed: (paymentStatus == null)
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PembayaranPage(),
                            settings: RouteSettings(
                              arguments: {'pendaftar_id': id, 'jumlah': biaya},
                            ),
                          ),
                        );
                      }
                    : null,

                child: Text(
                  paymentStatus == null
                      ? "Lanjutkan Pembayaran"
                      : paymentStatus == "menunggu"
                      ? "Menunggu Verifikasi"
                      : paymentStatus == "diterima"
                      ? "Pembayaran Berhasil"
                      : paymentStatus == "ditolak"
                      ? "Pembayaran Ditolak"
                      : "Status Tidak Diketahui",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
