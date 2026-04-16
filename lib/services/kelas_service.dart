import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kelas_model.dart';

class KelasService {
  static const String baseUrl = "https://tevacentre.site/api";

  // ✅ FETCH LIST KELAS (punya kamu, tetap)
  static Future<List<KelasModel>> fetchKelas() async {
    final res = await http.get(Uri.parse("$baseUrl/kelas"));

    if (res.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(res.body);
      final List data = json['data'];

      return data.map((e) => KelasModel.fromJson(e)).toList();
    } else {
      throw Exception("Gagal ambil data kelas");
    }
  }

  // 🔥 FETCH MAPEL BY KELAS
  static Future<Map<String, List<String>>> fetchMapelByKelas(
    int kelasId,
  ) async {
    final res = await http.get(Uri.parse("$baseUrl/kelas/$kelasId/mapel"));

    if (res.statusCode != 200) {
      throw Exception("Gagal ambil mapel per kelas");
    }

    final jsonData = jsonDecode(res.body);

    return {
      "wajib": List<String>.from(
        (jsonData['wajib'] as List).map((e) => e['mapel']['nama_mapel']),
      ),
      "reguler": List<String>.from(
        (jsonData['reguler'] as List).map((e) => e['mapel']['nama_mapel']),
      ),
      "ekskul": List<String>.from(
        (jsonData['ekskul'] as List).map((e) => e['mapel']['nama_mapel']),
      ),
    };
  }
}
