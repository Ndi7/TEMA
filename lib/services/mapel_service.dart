import 'dart:convert';
import 'package:http/http.dart' as http;

class MapelService {
  static const String baseUrl = "https://tevacentre.site/api";

  static Future<Map<String, dynamic>> fetchMapelByKelas(int kelasId) async {
    final res = await http.get(Uri.parse("$baseUrl/kelas/$kelasId/mapel"));

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception("Gagal ambil mapel per kelas");
    }
  }
}
