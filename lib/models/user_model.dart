class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone; // ✅ TAMBAH
  final String? address; // ✅ TAMBAH
  final String? photo;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.photo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'], // ✅ TAMBAH
      address: json['address'], // ✅ TAMBAH
      photo: json['photo'], // ✅ TAMBAH
    );
  }
}
