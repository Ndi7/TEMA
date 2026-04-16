import 'package:flutter/material.dart';

class FormProvider extends ChangeNotifier {
  // STEP 1 (contoh)
  String? namaAnak;

  // STEP 2
  String? kelas;
  String? mapelRadio;
  String? ekskul;
  String? alamat;

  // STEP 3
  String? ayah;
  String? umurAyah;
  String? ibu;
  String? umurIbu;
  String? saudara;
  String? umurSaudara;

  bool get isStep2Valid {
    if (kelas == null) return false;

    if (kelas == "SMP/SMA/K") {
      if (mapelRadio == null) return false;
    }

    if (kelas == "Kelas 5 SD" || kelas == "Kelas 6 SD") {
      if (ekskul == null) return false;
    }

    if (alamat == null || alamat!.isEmpty) return false;

    return true;
  }

  bool get isStep3Valid {
    return ayah != null &&
        umurAyah != null &&
        ibu != null &&
        umurIbu != null &&
        saudara != null &&
        umurSaudara != null;
  }

  void notify() => notifyListeners();
}
