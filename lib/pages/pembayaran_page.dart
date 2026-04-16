import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  File? buktiTransfer;
  bool isLoading = false;

  int step = 1;
  String metode = 'bank';

  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  int pendaftarId = 0;
  int jumlah = 0;

  String? bank;
  String? rekening;
  String? pemilik;
  String? qrisUrl;

  @override
  void initState() {
    super.initState();
    fetchPayment();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (args != null) {
        setState(() {
          pendaftarId = args['pendaftar_id'] ?? 0;
          jumlah = args['jumlah'] ?? 0;
        });
      }
    });
  }

  /// ================= FETCH DATA =================
  Future fetchPayment() async {
    final response = await http.get(
      Uri.parse('https://tevacentre.site/api/payment-setting'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        bank = data['bank'];
        rekening = data['rekening'];
        pemilik = data['pemilik'];

        if (data['qris'] != null) {
          String raw = data['qris'];

          if (raw.startsWith('http')) {
            qrisUrl = raw;
          } else {
            qrisUrl = "https://tevacentre.site/storage/$raw";
          }
        }
      });
    }
  }

  /// ================= PILIH GAMBAR =================
  Future pilihGambar() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (picked != null) {
      setState(() {
        buktiTransfer = File(picked.path);
      });
    }
  }

  /// ================= KIRIM BUKTI =================
  Future kirimBukti() async {
    if (buktiTransfer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload bukti dulu")));
      return;
    }

    setState(() => isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://tevacentre.site/api/upload-bukti'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('bukti', buktiTransfer!.path),
      );

      request.fields['pendaftar_id'] = pendaftarId.toString();
      request.fields['jumlah'] = jumlah.toString();

      var response = await request.send();

      setState(() => isLoading = false);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pembayaran berhasil dikirim")),
        );

        await Future.delayed(const Duration(seconds: 1));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Gagal kirim")));
      }
    } catch (e) {
      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  /// ================= COPY REKENING =================
  void copyRekening() {
    Clipboard.setData(ClipboardData(text: rekening ?? ""));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Rekening disalin")));
  }

  /// ================= RADIO ITEM =================
  Widget metodeItem(String title, String value) {
    return GestureDetector(
      onTap: () {
        setState(() {
          metode = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(
            color: metode == value
                ? const Color(0xff006FB8)
                : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(title),
            const Spacer(),
            Icon(
              metode == value
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: const Color(0xff006FB8),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= BOTTOM BAR =================
  Widget buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text("Total"),
              const Spacer(),
              Text(formatter.format(jumlah)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff006FB8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              onPressed: () {
                setState(() {
                  if (step == 1) {
                    step = 2;
                  } else if (step == 2) {
                    step = 3;
                  } else {
                    kirimBukti();
                  }
                });
              },
              child: Text(step == 3 ? "Kirim Bukti Pembayaran" : "Lanjut"),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (step > 1) {
          setState(() => step--);
          return false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Pembayaran"),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        bottomNavigationBar: buildBottomBar(),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              /// STEP 1
              if (step == 1) ...[
                const Text(
                  "Metode Pembayaran",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Pilih metode pembayaran. Transaksi aman.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                metodeItem("Transfer Bank", "bank"),
                metodeItem("QRIS", "qris"),
              ],

              /// STEP 2
              if (step == 2) ...[
                if (metode == 'qris') ...[
                  const Text(
                    "QRIS",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        qrisUrl != null
                            ? Image.network(qrisUrl!, height: 180)
                            : const Icon(Icons.qr_code, size: 120),
                        const SizedBox(height: 10),
                        const Text("Scan QR untuk melakukan pembayaran"),
                        const SizedBox(height: 8),
                        Text(formatter.format(jumlah)),
                      ],
                    ),
                  ),
                ],
                if (metode == 'bank') ...[
                  const Text(
                    "Transfer Bank",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Bank: ${bank ?? '-'}"),
                        Row(
                          children: [
                            Expanded(
                              child: Text("No Rekening: ${rekening ?? '-'}"),
                            ),
                            IconButton(
                              onPressed: copyRekening,
                              icon: const Icon(Icons.copy),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text("Atas Nama: ${pemilik ?? '-'}"),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ],

              /// STEP 3
              if (step == 3) ...[
                const Text(
                  "Upload Bukti Pembayaran",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: pilihGambar,
                  child: Container(
                    height: 160,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: buktiTransfer == null
                        ? const Center(child: Text("Upload Bukti Pembayaran"))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              buktiTransfer!,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
