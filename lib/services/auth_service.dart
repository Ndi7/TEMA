import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthService {
  static const String baseUrl = "https://tevacentre.site/api";

  // ================= LOGIN =================
  static Future<UserModel?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/user/login"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return UserModel.fromJson(json['data']);
      } else {
        print("LOGIN ERROR: ${response.body}");
        return null;
      }
    } catch (e) {
      print("LOGIN EXCEPTION: $e");
      return null;
    }
  }

  // ================= REGISTER =================
  static Future<bool> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/user/register"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "name": name,
          "email": email,
          "phone": phone,
          "password": password,
          "password_confirmation": password,
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("REGISTER EXCEPTION: $e");
      return false;
    }
  }

  // ================= GET USER (FIX YANG TADI MERAH) =================
  static Future<UserModel?> getUser(int id) async {
    try {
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

  // ================= UPDATE PROFILE (NO IMAGE) =================
  static Future<bool> updateProfile({
    required int id,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/user/update-profile"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "id": id,
          "name": name,
          "email": email,
          "phone": phone,
          "address": address,
        }),
      );

      print("UPDATE RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("UPDATE EXCEPTION: $e");
      return false;
    }
  }

  // ================= UPDATE PROFILE + IMAGE =================
  static Future<Map<String, dynamic>?> updateProfileWithImage({
    required int id,
    required String name,
    required String email,
    required String phone,
    required String address,
    File? image,
  }) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/user/update-profile"),
      );

      request.headers['Accept'] = 'application/json';

      request.fields['id'] = id.toString();
      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['phone'] = phone;
      request.fields['address'] = address;

      // ✅ upload image
      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', image.path),
        );
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print("UPLOAD STATUS: ${response.statusCode}");
      print("UPLOAD RESPONSE: $responseBody");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(responseBody);

        // 🔥 INI PENTING
        return data;
      }

      return null;
    } catch (e) {
      print("UPLOAD EXCEPTION: $e");
      return null;
    }
  }
}
