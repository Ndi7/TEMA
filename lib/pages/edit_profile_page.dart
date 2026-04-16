import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  final int userId;
  final String userName;
  final String email;
  final String? phone;
  final String? address;
  final String? existingPhoto;

  const EditProfilePage({
    super.key,
    required this.userId,
    required this.userName,
    required this.email,
    this.phone,
    this.address,
    this.existingPhoto,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  bool _isLoading = false;

  // ✅ TAMBAHAN
  File? _image;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.userName);
    _emailController = TextEditingController(text: widget.email);
    _phoneController.text = widget.phone ?? '';
    _addressController.text = widget.address ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // ✅ TAMBAHAN: PICK IMAGE
  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  void _saveProfile() async {
    setState(() => _isLoading = true);

    final result = await AuthService.updateProfileWithImage(
      id: widget.userId,
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      image: _image,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil berhasil diperbarui")),
      );

      Navigator.pop(context, {
        "name": _nameController.text,
        "email": _emailController.text,
        "phone": _phoneController.text,
        "address": _addressController.text,

        // 🔥 INI KUNCI UTAMA
        "photo": result['photo'],
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal update profil")));
    }
  }

  Widget _buildInput({
    required String label,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Edit Profil",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            /// AVATAR + CAMERA
            Stack(
              children: [
                GestureDetector(
                  onTap: _pickImage, // ✅ TAMBAHAN
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: const Color(0xFFEAEAEA),

                    backgroundImage: _image != null
                        ? FileImage(_image!)
                        : (widget.existingPhoto != null &&
                              widget.existingPhoto!.isNotEmpty)
                        ? NetworkImage(
                            "https://tevacentre.site/uploads/${widget.existingPhoto}",
                          )
                        : null,

                    child:
                        (_image == null &&
                            (widget.existingPhoto == null ||
                                widget.existingPhoto!.isEmpty))
                        ? const Icon(Icons.person, size: 50, color: Colors.grey)
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _pickImage, // ✅ TAMBAHAN
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(6),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            _buildInput(
              label: "Nama",
              icon: Icons.person_outline,
              controller: _nameController,
            ),
            _buildInput(
              label: "No Telepon",
              icon: Icons.phone_outlined,
              controller: _phoneController,
            ),
            _buildInput(
              label: "Email",
              icon: Icons.email_outlined,
              controller: _emailController,
            ),
            _buildInput(
              label: "Alamat",
              icon: Icons.location_on_outlined,
              controller: _addressController,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Color(0xFF006FB8),
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Simpan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
