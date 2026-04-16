import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  final int userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser(widget.userId);
  }

  /// LOGOUT
  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("user_id");

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  /// KONFIRMASI LOGOUT
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Keluar"),
        content: const Text("Apakah Anda yakin ingin keluar?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _logout(context);
            },
            child: const Text("Keluar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder(
          future: _userFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Gagal memuat data"));
            }

            final user = snapshot.data;

            return Column(
              children: [
                const SizedBox(height: 20),

                /// HEADER
                const Text(
                  "Profil",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 35),

                /// AVATAR
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFEAEAEA),
                  backgroundImage:
                      (user.photo != null && user.photo.toString().isNotEmpty)
                      ? NetworkImage(
                          "https://tevacentre.site/uploads/${user.photo}",
                        )
                      : null,
                  child: (user.photo == null || user.photo == "")
                      ? const Icon(Icons.person, size: 55, color: Colors.grey)
                      : null,
                ),

                const SizedBox(height: 18),

                /// NAMA
                Text(
                  user.name ?? "",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                /// EMAIL
                Text(
                  user.email ?? "",
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),

                const SizedBox(height: 40),

                /// MENU
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        /// EDIT PROFILE
                        ListTile(
                          leading: const Icon(Icons.edit_outlined),
                          title: const Text(
                            "Edit profil",
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProfilePage(
                                  userId: widget.userId,
                                  userName: user.name ?? "",
                                  email: user.email ?? "",
                                  phone: user.phone,
                                  address: user.address,
                                  existingPhoto: user.photo,
                                ),
                              ),
                            );

                            /// 🔥 REFRESH DATA SETELAH EDIT
                            if (result != null) {
                              setState(() {
                                _userFuture = AuthService.getUser(
                                  widget.userId,
                                );
                              });
                            }
                          },
                        ),

                        const Divider(height: 1),

                        /// LOGOUT
                        ListTile(
                          leading: const Icon(Icons.logout),
                          title: const Text(
                            "Keluar",
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _confirmLogout(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
