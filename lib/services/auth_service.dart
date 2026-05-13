import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthService {
  // Base URL API backend
  static const String baseUrl = "https://tevacentre.site/api";

  // Login
  static Future<UserModel?> login(String email, String password) async {
    try {
      // Kirim request POST ke endpoint login
      final response = await http.post(
        Uri.parse("$baseUrl/user/login"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },

        // Data dikirim dalam format JSON
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        // Decode JSON response
        final json = jsonDecode(response.body);

        // Convert ke object UserModel
        return UserModel.fromJson(json['data']);
      } else {
        // Jika gagal, tampilkan error di console
        print("LOGIN ERROR: ${response.body}");
        return null;
      }
    } catch (e) {
      // Jika terjadi error
      print("LOGIN EXCEPTION: $e");
      return null;
    }
  }

  // Register
  static Future<bool> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    try {
      // Kirim request POST ke endpoint register
      final response = await http.post(
        Uri.parse("$baseUrl/user/register"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },

        // Data user yang dikirim
        body: jsonEncode({
          "name": name,
          "email": email,
          "phone": phone,
          "password": password,
          "password_confirmation": password,
        }),
      );

      // Return true jika berhasil
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("REGISTER EXCEPTION: $e");
      return false;
    }
  }

  // Get user
  static Future<UserModel?> getUser(int id) async {
    try {
      // Request GET untuk ambil data user berdasarkan ID
      final response = await http.get(
        Uri.parse("$baseUrl/user/$id"),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return UserModel.fromJson(json['data']);
      } else {
        print("GET USER ERROR: ${response.body}");
        return null;
      }
    } catch (e) {
      print("GET USER EXCEPTION: $e");
      return null;
    }
  }

  // Update profil
  static Future<bool> updateProfile({
    required int id,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    try {
      // Request POST untuk update data profile
      final response = await http.post(
        Uri.parse("$baseUrl/user/update-profile"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },

        // Data yang dikirim ke server
        body: jsonEncode({
          "id": id,
          "name": name,
          "email": email,
          "phone": phone,
          "address": address,
        }),
      );

      // Debug response
      print("UPDATE RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("UPDATE EXCEPTION: $e");
      return false;
    }
  }

  // Update profil + IMAGE
  static Future<Map<String, dynamic>?> updateProfileWithImage({
    required int id,
    required String name,
    required String email,
    required String phone,
    required String address,
    File? image,
  }) async {
    try {
      // Gunakan MultipartRequest untuk upload file
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/user/update-profile"),
      );

      request.headers['Accept'] = 'application/json';

      // Field data
      request.fields['id'] = id.toString();
      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['phone'] = phone;
      request.fields['address'] = address;

      // upload image
      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', image.path),
        );
      }

      // Kirim request
      var response = await request.send();

      // Ambil response body
      var responseBody = await response.stream.bytesToString();

      print("UPLOAD STATUS: ${response.statusCode}");
      print("UPLOAD RESPONSE: $responseBody");

      // Jika berhasil
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(responseBody);

        // INI PENTING
        return data;
      }

      return null;
    } catch (e) {
      print("UPLOAD EXCEPTION: $e");
      return null;
    }
  }
}
