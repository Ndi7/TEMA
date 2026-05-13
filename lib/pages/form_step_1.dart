import 'package:flutter/material.dart';
import '../models/form_pendaftaran_model.dart';
import 'form_step_2.dart';
import 'package:flutter/services.dart';

class FormPendaftaranPage extends StatefulWidget {
  const FormPendaftaranPage({super.key});

  @override
  State<FormPendaftaranPage> createState() => _FormPendaftaranPageState();
}

class _FormPendaftaranPageState extends State<FormPendaftaranPage> {
  // Controller untuk mengambil input dari setiap field
  final namaController = TextEditingController();
  final hpOrtuController = TextEditingController();
  final hpSiswaController = TextEditingController();
  final agamaController = TextEditingController();
  final tglController = TextEditingController();
  final sekolahController = TextEditingController();

  // Model untuk menyimpan sementara data form
  final formData = FormPendaftaranModel();

  // FocusNode untuk mengatur perpindahan input
  final focusNama = FocusNode();
  final focusHpOrtu = FocusNode();
  final focusHpSiswa = FocusNode();
  final focusAgama = FocusNode();
  final focusTgl = FocusNode();
  final focusSekolah = FocusNode();

  // Membersihkan controller dan focus node agar tidak memory leak
  @override
  void dispose() {
    namaController.dispose();
    hpOrtuController.dispose();
    hpSiswaController.dispose();
    agamaController.dispose();
    tglController.dispose();
    sekolahController.dispose();

    focusNama.dispose();
    focusHpOrtu.dispose();
    focusHpSiswa.dispose();
    focusAgama.dispose();
    focusTgl.dispose();
    focusSekolah.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff7DB6DB);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // tap luar menutup keyboard
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: primaryBlue,
        body: SafeArea(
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

                      _ProgressCircle(step: 1, total: 3),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                /// FORM
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _InputField(
                        label: "Nama",
                        controller: namaController,
                        icon: Icons.person_outline,
                        focusNode: focusNama,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        onSubmitted: (_) {
                          FocusScope.of(context).requestFocus(focusHpOrtu);
                        },
                      ),

                      _InputField(
                        label: "Nomor HP Orangtua",
                        controller: hpOrtuController,
                        icon: Icons.phone_outlined,
                        focusNode: focusHpOrtu,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        onSubmitted: (_) {
                          FocusScope.of(context).requestFocus(focusHpSiswa);
                        },
                      ),

                      _InputField(
                        label: "Nomor HP Siswa",
                        controller: hpSiswaController,
                        icon: Icons.phone_android_outlined,
                        focusNode: focusHpSiswa,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        onSubmitted: (_) {
                          FocusScope.of(context).requestFocus(focusAgama);
                        },
                      ),
                      _InputField(
                        label: "Agama",
                        controller: agamaController,
                        icon: Icons.menu_book_outlined,
                        focusNode: focusAgama,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) {
                          FocusScope.of(context).requestFocus(focusTgl);
                        },
                      ),

                      _InputField(
                        label: "Tanggal Lahir",
                        controller: tglController,
                        icon: Icons.calendar_month_outlined,
                        focusNode: focusTgl,
                        readOnly: true,

                        // Menampilkan date picker untuk memilih tanggal lahir
                        onTap: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime(2026),
                            firstDate: DateTime(1990),
                            lastDate: DateTime.now(),
                          );

                          if (picked != null) {
                            tglController.text =
                                "${picked.day}/${picked.month}/${picked.year}";
                          }
                        },
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) {
                          FocusScope.of(context).requestFocus(focusSekolah);
                        },
                      ),

                      _InputField(
                        label: "Nama Sekolah",
                        controller: sekolahController,
                        icon: Icons.school_outlined,
                        focusNode: focusSekolah,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.organizationName],
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                /// BUTTON CARD (TIDAK DIUBAH)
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
                              onPressed: () {
                                // Validasi semua field wajib diisi
                                if (namaController.text.isEmpty ||
                                    hpOrtuController.text.isEmpty ||
                                    hpSiswaController.text.isEmpty ||
                                    agamaController.text.isEmpty ||
                                    tglController.text.isEmpty ||
                                    sekolahController.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Semua kolom wajib diisi!"),
                                      backgroundColor: Colors.red,
                                    ),
                                  );

                                  return; // ❗ stop lanjut
                                }

                                // Simpan data ke model agar bisa dikirim ke step berikutnya
                                formData.nama = namaController.text;
                                formData.hpOrangtua = hpOrtuController.text;
                                formData.hpSiswa = hpSiswaController.text;
                                formData.agama = agamaController.text;
                                formData.tanggalLahir = tglController.text;
                                formData.sekolah = sekolahController.text;

                                // Navigasi ke step berikutnya sambil membawa data
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 400,
                                    ),
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) => FormStep2Page(formData: formData),
                                    transitionsBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                        ) {
                                          return SlideTransition(
                                            position:
                                                Tween(
                                                  begin: const Offset(1, 0),
                                                  end: Offset.zero,
                                                ).animate(
                                                  CurvedAnimation(
                                                    parent: animation,
                                                    curve: Curves.easeInOut,
                                                  ),
                                                ),
                                            child: FadeTransition(
                                              opacity: animation,
                                              child: child,
                                            ),
                                          );
                                        },
                                  ),
                                );
                              },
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

class _InputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final IconData icon;
  final TextInputAction textInputAction;

  final TextInputType? keyboardType;
  final List<String>? autofillHints;

  final bool readOnly;
  final VoidCallback? onTap;

  final Function(String)? onSubmitted;

  const _InputField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.icon,
    required this.textInputAction,
    this.keyboardType,
    this.autofillHints,
    this.readOnly = false,
    this.onTap,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xff374151),
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            readOnly: readOnly,
            onTap: onTap,
            onSubmitted: onSubmitted,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xff6B7280)),

              filled: true,
              fillColor: const Color(0xffF2F4F7),

              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 12,
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xff006FB8),
                  width: 1.4,
                ),
              ),
            ),
          ),
        ],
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
    final progress = step / total;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 42,
          height: 42,
          child: CircularProgressIndicator(value: progress, strokeWidth: 4),
        ),

        Text("$step/$total"),
      ],
    );
  }
}
