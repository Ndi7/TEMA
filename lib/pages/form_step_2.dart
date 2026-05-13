import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/kelas_service.dart';
import '../services/mapel_service.dart';
import '../models/kelas_model.dart';
import '../widgets/paket_card.dart';
import '../models/form_pendaftaran_model.dart';
import 'form_step_3.dart';

class FormStep2Page extends StatefulWidget {
  final FormPendaftaranModel formData;

  const FormStep2Page({super.key, required this.formData});

  @override
  State<FormStep2Page> createState() => _FormStep2PageState();
}

class _FormStep2PageState extends State<FormStep2Page> {
  // Menyimpan kelas yang dipilih user
  KelasModel? selectedKelas;

  // Menyimpan data kelas dari API
  List<KelasModel> kelasList = [];

  // Loading indicator untuk kelas & mapel
  bool isLoadingKelas = true;
  bool isLoadingMapel = false;

  // List mapel berdasarkan kategori
  List<Map<String, dynamic>> mapelWajib = [];
  List<Map<String, dynamic>> mapelReguler = [];
  List<Map<String, dynamic>> mapelEkskul = [];

  // List mapel yang dipilih user
  List<Map<String, dynamic>> selectedReguler = [];
  List<Map<String, dynamic>> selectedEkskul = [];

  // Total harga yang dihitung otomatis
  int totalHarga = 0;

  // Controller untuk input alamat
  final TextEditingController alamatController = TextEditingController();

  final formatRupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    fetchKelas();
  }

  /// FETCH KELAS
  Future<void> fetchKelas() async {
    try {
      final data = await KelasService.fetchKelas();

      setState(() {
        kelasList = data;
        isLoadingKelas = false;
      });
    } catch (e) {
      debugPrint("ERROR FETCH KELAS: $e");
      setState(() => isLoadingKelas = false);
    }
  }

  /// FETCH MAPEL
  Future<void> fetchMapel(int kelasId) async {
    setState(() {
      isLoadingMapel = true;
      mapelWajib.clear();
      mapelReguler.clear();
      mapelEkskul.clear();
    });

    try {
      final json = await MapelService.fetchMapelByKelas(kelasId);

      setState(() {
        mapelWajib = List<Map<String, dynamic>>.from(
          (json['wajib'] ?? []).map(
            (e) => {"nama": e['mapel']['nama_mapel'], "harga": e['harga']},
          ),
        );

        mapelReguler = List<Map<String, dynamic>>.from(
          (json['reguler'] ?? []).map(
            (e) => {"nama": e['mapel']['nama_mapel'], "harga": e['harga']},
          ),
        );

        mapelEkskul = List<Map<String, dynamic>>.from(
          (json['ekskul'] ?? []).map(
            (e) => {"nama": e['mapel']['nama_mapel'], "harga": e['harga']},
          ),
        );

        isLoadingMapel = false;

        hitungTotal();
      });
    } catch (e) {
      debugPrint("ERROR FETCH MAPEL: $e");
      setState(() => isLoadingMapel = false);
    }
  }

  /// HITUNG TOTAL
  void hitungTotal() {
    int total = 0;

    for (var m in mapelWajib) {
      total += (m['harga'] as num).toInt();
    }

    for (var m in selectedReguler) {
      total += (m['harga'] as num).toInt();
    }

    for (var m in selectedEkskul) {
      total += (m['harga'] as num).toInt();
    }

    setState(() {
      totalHarga = total;
    });
  }

  /// CHECKBOX MAPEL UI
  Widget buildCheckboxMapel(
    List<Map<String, dynamic>> data,
    List<Map<String, dynamic>> selected,
  ) {
    return Column(
      children: data.map((e) {
        final isSelected = selected.contains(e);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xffF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xff006FB8) : Colors.transparent,
            ),
          ),
          child: CheckboxListTile(
            value: isSelected,

            title: Text(
              e['nama'],
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),

            subtitle: Text(
              formatRupiah.format(e['harga']),
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),

            controlAffinity: ListTileControlAffinity.leading,
            activeColor: const Color(0xff006FB8),

            onChanged: (val) {
              setState(() {
                if (val == true) {
                  selected.add(e);
                } else {
                  selected.remove(e);
                }

                hitungTotal();
              });
            },
          ),
        );
      }).toList(),
    );
  }

  /// VALIDASI
  void lanjutStep() {
    if (selectedKelas == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan pilih kelas terlebih dahulu"),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    if (alamatController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Alamat wajib diisi"),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    widget.formData.kelas = selectedKelas;
    widget.formData.alamat = alamatController.text;

    widget.formData.mapelReguler = selectedReguler;
    widget.formData.mapelEkskul = selectedEkskul;
    widget.formData.mapelWajib = mapelWajib;

    widget.formData.totalHarga = totalHarga;

    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            FormStep3Page(formData: widget.formData),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position:
                Tween(
                  begin: const Offset(1, 0), // 👉 dari kanan (NEXT STEP)
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                ),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff7DB6DB);

    return Scaffold(
      backgroundColor: primaryBlue,

      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),

        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),

            child: Column(
              children: [
                /// HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Formulir Pendaftaran\nAnak",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      _ProgressCircle(step: 2, total: 3),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                /// FORM CARD
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Kelas",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 6),

                      DropdownButtonFormField<KelasModel>(
                        value: selectedKelas,
                        hint: const Text("Pilih kelas"),

                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xffF2F4F7),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),

                        items: kelasList
                            .map(
                              (k) => DropdownMenuItem(
                                value: k,
                                child: Text("${k.jenjang} ${k.namaKelas}"),
                              ),
                            )
                            .toList(),

                        onChanged: (val) {
                          setState(() {
                            selectedKelas = val;
                            selectedReguler.clear();
                            selectedEkskul.clear();
                          });

                          if (val != null) {
                            fetchMapel(val.id);
                          }
                        },
                      ),

                      const SizedBox(height: 20),

                      if (isLoadingMapel)
                        const Center(child: CircularProgressIndicator()),

                      if (!isLoadingMapel && mapelWajib.isNotEmpty)
                        PaketCard(
                          title: "PAKET WAJIB",
                          items: mapelWajib
                              .map((e) => e['nama'].toString())
                              .toList(),
                        ),

                      if (!isLoadingMapel &&
                          mapelWajib.isEmpty &&
                          mapelReguler.isEmpty &&
                          mapelEkskul.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.red,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Semua kuota kelas ini sudah penuh",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      if (mapelReguler.isNotEmpty) ...[
                        const Text(
                          "Mapel Reguler",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        buildCheckboxMapel(mapelReguler, selectedReguler),
                      ],

                      const SizedBox(height: 20),

                      if (mapelEkskul.isNotEmpty) ...[
                        const Text(
                          "Ekstrakurikuler",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        buildCheckboxMapel(mapelEkskul, selectedEkskul),
                      ],

                      const SizedBox(height: 20),

                      const Text(
                        "Alamat Lengkap",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 6),

                      TextFormField(
                        controller: alamatController,
                        maxLines: 3,
                        keyboardType: TextInputType.streetAddress,
                        decoration: InputDecoration(
                          hintText: "Masukkan alamat lengkap",
                          prefixIcon: const Icon(Icons.location_on_outlined),
                          filled: true,
                          fillColor: const Color(0xffF2F4F7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// TOTAL
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xffEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xffBFDBFE)),
                        ),

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.payments_outlined,
                                  color: Color(0xff006FB8),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Total Biaya",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            Text(
                              formatRupiah.format(totalHarga),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff006FB8),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // BUTTON CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xff006FB8),
                                side: const BorderSide(
                                  color: Color(0xff006FB8),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Kembali"),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff006FB8),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: lanjutStep,
                              child: const Text("Lanjut"),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        width: double.infinity,
                        height: 1,
                        color: Colors.grey.shade300,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressCircle extends StatelessWidget {
  final int step;
  final int total;

  const _ProgressCircle({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff006FB8);

    final progress = step / total;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 42,
          height: 42,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: Colors.grey,
            valueColor: const AlwaysStoppedAnimation(primaryBlue),
          ),
        ),

        Text(
          "$step/$total",
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: primaryBlue,
          ),
        ),
      ],
    );
  }
}
