class KelasModel {
  final int id;
  final String namaKelas;
  final String jenjang;

  KelasModel({
    required this.id,
    required this.namaKelas,
    required this.jenjang,
  });

  factory KelasModel.fromJson(Map<String, dynamic> json) {
    return KelasModel(
      id: json['id'],
      namaKelas: json['nama_kelas'],
      jenjang: json['jenjang'],
    );
  }
}
