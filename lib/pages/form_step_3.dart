import 'package:flutter/material.dart';
import '../models/form_pendaftaran_model.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'success_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FormStep3Page extends StatelessWidget {
  // Menerima semua data dari step sebelumnya
  final FormPendaftaranModel formData;

  const FormStep3Page({super.key, required this.formData});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff7DB6DB);

    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Header(step: 3),

              const SizedBox(height: 12),

              // TOTAL BIAYA
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total Biaya",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      // Menampilkan total biaya yang sudah dihitung sebelumnya
                      "Rp ${formData.totalHarga} / bulan",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff006FB8),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // FORM
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListView(
                    children: [
                      const Text(
                        "Anggota Keluarga",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 10),

                      FamilyRow(
                        label: "Ayah",

                        // Menyimpan input langsung ke model
                        onChanged: (value) {
                          formData.namaAyah = value;
                        },
                      ),
                      FamilyRow(
                        label: "Ibu",
                        onChanged: (value) {
                          formData.namaIbu = value;
                        },
                      ),
                      FamilyRow(label: "Sdr. Kandung"),

                      const SizedBox(height: 20),

                      const Text(
                        "Foto",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 10),

                      UploadBox(formData: formData),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              BottomButtonFinal(formData: formData),
            ],
          ),
        ),
      ),
    );
  }
}

class Header extends StatelessWidget {
  final int step;

  const Header({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Formulir Pendaftaran\nAnak",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          ProgressCircle(step: step, total: 3),
        ],
      ),
    );
  }
}

class ProgressCircle extends StatelessWidget {
  final int step;
  final int total;

  const ProgressCircle({super.key, required this.step, required this.total});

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
            backgroundColor: Colors.grey.shade300,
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

class FamilyRow extends StatelessWidget {
  final String label;
  final Function(String)? onChanged;

  const FamilyRow({super.key, required this.label, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: FieldBox(hint: label, onChanged: onChanged),
          ),
          const SizedBox(width: 8),
          const SizedBox(width: 80, child: FieldBox(hint: "Umur")),
        ],
      ),
    );
  }
}

class FieldBox extends StatelessWidget {
  final String hint;
  final Function(String)? onChanged;

  const FieldBox({super.key, required this.hint, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xffF2F4F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class UploadBox extends StatefulWidget {
  final FormPendaftaranModel formData;

  const UploadBox({super.key, required this.formData});

  @override
  State<UploadBox> createState() => _UploadBoxState();
}

class _UploadBoxState extends State<UploadBox> {
  File? imageFile;
  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      File file = File(image.path);

      setState(() {
        imageFile = file;
      });

      // Simpan file ke model
      widget.formData.fotoSiswa = file;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: const Color(0xffF2F4F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: imageFile == null
            ? const Center(
                child: Text(
                  "Upload foto di sini\n(JPEG/PNG max 10MB)",
                  textAlign: TextAlign.center,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  imageFile!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }
}

class BottomButtonFinal extends StatefulWidget {
  final FormPendaftaranModel formData;

  const BottomButtonFinal({super.key, required this.formData});

  @override
  State<BottomButtonFinal> createState() => _BottomButtonFinalState();
}

class _BottomButtonFinalState extends State<BottomButtonFinal> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final formData = widget.formData;

    return Container(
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
                    side: const BorderSide(color: Color(0xff006FB8)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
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
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          // validasi Peringatan foto
                          if (formData.fotoSiswa == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Foto wajib diupload!"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          setState(() {
                            isLoading = true;
                          });

                          try {
                            // AMBIL USER ID
                            final prefs = await SharedPreferences.getInstance();
                            final userId = prefs.getInt("user_id");

                            if (userId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("User belum login"),
                                ),
                              );
                              return;
                            }

                            // BUAT REQUEST mengirim data teks dan file sekaligus
                            var request = http.MultipartRequest(
                              "POST",
                              Uri.parse(
                                "https://tevacentre.site/api/pendaftaran",
                              ),
                            );

                            // TAMBAHKAN USER ID
                            request.fields['user_id'] = userId.toString();

                            request.fields['nama'] = formData.nama ?? "";
                            request.fields['hp_orangtua'] =
                                formData.hpOrangtua ?? "";
                            request.fields['hp_siswa'] = formData.hpSiswa ?? "";
                            request.fields['agama'] = formData.agama ?? "";
                            request.fields['tanggal_lahir'] =
                                formData.tanggalLahir ?? "";
                            request.fields['sekolah'] = formData.sekolah ?? "";
                            request.fields['kelas'] =
                                formData.kelas?.namaKelas ?? "";
                            request.fields['alamat'] = formData.alamat ?? "";

                            request.fields['mapel_wajib'] = jsonEncode(
                              formData.mapelWajib,
                            );

                            request.fields['mapel_reguler'] = jsonEncode(
                              formData.mapelReguler,
                            );

                            request.fields['mapel_ekskul'] = jsonEncode(
                              formData.mapelEkskul,
                            );

                            request.fields['total_harga'] = formData.totalHarga
                                .toString();

                            request.fields['nama_ayah'] =
                                formData.namaAyah ?? "";

                            request.fields['nama_ibu'] = formData.namaIbu ?? "";

                            // FOTO
                            if (formData.fotoSiswa != null) {
                              request.files.add(
                                await http.MultipartFile.fromPath(
                                  'foto',
                                  formData.fotoSiswa!.path,
                                ),
                              );
                            }

                            // KIRIM
                            var response = await request.send();

                            var responseString = await response.stream
                                .bytesToString();

                            debugPrint("STATUS API: ${response.statusCode}");
                            debugPrint("RESPONSE API: $responseString");

                            if (response.statusCode == 200) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SuccessPage(),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Gagal mengirim data (${response.statusCode})",
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            debugPrint("ERROR API: $e");

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Terjadi kesalahan koneksi"),
                              ),
                            );
                          }

                          setState(() {
                            isLoading = false;
                          });
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text("Kirim Pendaftaran"),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            height: 1,
            color: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
}
