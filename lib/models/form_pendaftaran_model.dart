import 'dart:io';
import '../models/kelas_model.dart';

class FormPendaftaranModel {
  // STEP 1
  String? nama;
  String? hpOrangtua;
  String? hpSiswa;
  String? agama;
  String? tanggalLahir;
  String? sekolah;

  // STEP 2
  KelasModel? kelas;
  String? alamat;

  List<Map<String, dynamic>> mapelWajib = [];
  List<Map<String, dynamic>> mapelReguler = [];
  List<Map<String, dynamic>> mapelEkskul = [];

  int totalHarga = 0;

  // STEP 3
  String? namaAyah;
  int? umurAyah;

  String? namaIbu;
  int? umurIbu;

  String? namaSaudara;
  int? umurSaudara;

  // FOTO SISWA
  File? fotoSiswa;
}
