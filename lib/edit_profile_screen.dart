import 'dart:convert'; // ✅ WAJIB ADA untuk baca gambar Base64
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'api_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // State Variables
  bool _isLoading = true;
  bool _isSaving = false;
  bool _showPasswordSection = false;
  String? _profileImageUrl;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // --- 1. LOAD PROFILE ---
  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final response = await ApiService.getProfile();

      if (response['status'] == 'success' && response['user'] != null) {
        final user = response['user'];
        setState(() {
          _nameController.text = user['full_name'] ?? '';
          _emailController.text = user['email'] ?? '';
          _profileImageUrl = user['profile_image_url'];
          _isLoading = false;
        });
      } else {
        _showError(response['message'] ?? 'Gagal memuat profil');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showError('Koneksi gagal: $e');
      setState(() => _isLoading = false);
    }
  }

  // --- 2. PICK IMAGE ---
  Future<void> _pickImage() async {
    final picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFFBF36FF)),
              title: const Text('Ambil Foto'),
              onTap: () async {
                Navigator.pop(context);
                final image = await picker.pickImage(
                  source: ImageSource.camera,
                  maxWidth: 800,
                  maxHeight: 800,
                  imageQuality: 85,
                );
                if (image != null) {
                  _uploadImage(File(image.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFFBF36FF)),
              title: const Text('Pilih dari Galeri'),
              onTap: () async {
                Navigator.pop(context);
                final image = await picker.pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 800,
                  maxHeight: 800,
                  imageQuality: 85,
                );
                if (image != null) {
                  _uploadImage(File(image.path));
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- 3. UPLOAD IMAGE ---
  Future<void> _uploadImage(File imageFile) async {
    setState(() {
      _selectedImage = imageFile; 
      _isSaving = true;
    });

    try {
      final response = await ApiService.uploadProfilePhoto(imageFile);

      if (response['status'] == 'success') {
        setState(() {
          _profileImageUrl = response['image_url'];
          _selectedImage = null; // Reset file lokal karena sudah pakai URL server
          _isSaving = false;
        });
        _showSuccess('Foto profil berhasil diupdate');
      } else {
        setState(() {
          _selectedImage = null;
          _isSaving = false;
        });
        _showError(response['message'] ?? 'Gagal upload foto');
      }
    } catch (e) {
      setState(() {
        _selectedImage = null;
        _isSaving = false;
      });
      _showError('Gagal upload foto: $e');
    }
  }

  // --- 4. SAVE DATA ---
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final profileResponse = await ApiService.updateProfile(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
      );

      if (profileResponse['status'] != 'success') {
        setState(() => _isSaving = false);
        _showError(profileResponse['message'] ?? 'Gagal update profil');
        return;
      }

      if (_showPasswordSection && _currentPasswordController.text.isNotEmpty) {
        if (_newPasswordController.text.isEmpty) {
           setState(() => _isSaving = false);
           _showError('Password baru tidak boleh kosong');
           return;
        }

        if (_newPasswordController.text != _confirmPasswordController.text) {
          setState(() => _isSaving = false);
          _showError('Konfirmasi password baru tidak cocok');
          return;
        }

        final passwordResponse = await ApiService.changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );

        if (passwordResponse['status'] != 'success') {
          setState(() => _isSaving = false);
          _showError(passwordResponse['message'] ?? 'Gagal ganti password');
          return;
        }
      }

      setState(() => _isSaving = false);
      _showSuccess('Profil berhasil disimpan');

      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pop(context, true); // Kirim sinyal sukses ke ProfileScreen
      }
    } catch (e) {
      setState(() => _isSaving = false);
      _showError('Koneksi gagal: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBF36FF), Color(0xFF6A1B9A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Edit Profile',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              
              // BODY
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              // --- AVATAR IMAGE ---
                              Stack(
                                children: [
                                  Container(
                                    width: 120, height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 3),
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                    child: ClipOval(
                                      child: _buildProfileImage(), // ✅ PANGGIL FUNGSI YANG DIPERBAIKI
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0, right: 0,
                                    child: GestureDetector(
                                      onTap: _isSaving ? null : _pickImage,
                                      child: Container(
                                        width: 40, height: 40,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD354FF),
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                        child: _isSaving 
                                          ? const Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                            )
                                          : const Icon(Icons.edit, color: Colors.white, size: 20),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 40),

                              // NAMA
                              _buildTextField(
                                controller: _nameController,
                                label: 'Nama',
                                icon: Icons.person,
                                validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                              ),
                              const SizedBox(height: 20),
                              
                              // EMAIL
                              _buildTextField(
                                controller: _emailController,
                                label: 'Email',
                                icon: Icons.email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) => !value!.contains('@') ? 'Email tidak valid' : null,
                              ),
                              
                              const SizedBox(height: 20),
                              // TOMBOL GANTI PASSWORD
                              TextButton.icon(
                                onPressed: () {
                                  setState(() => _showPasswordSection = !_showPasswordSection);
                                },
                                icon: Icon(_showPasswordSection ? Icons.keyboard_arrow_up : Icons.lock, color: Colors.white),
                                label: Text(
                                  _showPasswordSection ? "Batal Ganti Password" : "Ganti Password",
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),

                              if (_showPasswordSection) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white30)
                                  ),
                                  child: Column(
                                    children: [
                                      _buildTextField(controller: _currentPasswordController, label: 'Password Lama', icon: Icons.lock, obscureText: true),
                                      const SizedBox(height: 15),
                                      _buildTextField(controller: _newPasswordController, label: 'Password Baru', icon: Icons.lock_outline, obscureText: true),
                                      const SizedBox(height: 15),
                                      _buildTextField(controller: _confirmPasswordController, label: 'Konfirmasi Password', icon: Icons.lock_outline, obscureText: true),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 40),
                              
                              // TOMBOL SIMPAN
                              GestureDetector(
                                onTap: _isSaving ? null : _saveProfile,
                                child: Container(
                                  width: double.infinity, height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Center(
                                    child: _isSaving
                                        ? const CircularProgressIndicator(color: Color(0xFFBF36FF))
                                        : const Text(
                                            'Simpan',
                                            style: TextStyle(color: Color(0xFFBF36FF), fontSize: 18, fontWeight: FontWeight.bold),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 5. LOGIKA GAMBAR YANG BENAR (BASE64 SUPPORT) ---
  Widget _buildProfileImage() {
    // 1. Prioritas: Gambar yang baru dipilih dari galeri
    if (_selectedImage != null) {
      return Image.file(_selectedImage!, fit: BoxFit.cover);
    }
    
    // 2. Jika ada URL dari server
    if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
      try {
        // Cek apakah formatnya Base64 (Data URI)
        if (_profileImageUrl!.startsWith('data:image')) {
          var base64String = _profileImageUrl!.split(',').last;
          return Image.memory(
            base64Decode(base64String),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => 
               const Icon(Icons.person, size: 60, color: Colors.white),
          );
        } else {
          // Jika URL biasa (https://...)
          return CachedNetworkImage(
            imageUrl: _profileImageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                const Center(child: CircularProgressIndicator(color: Colors.white)),
            errorWidget: (context, url, error) =>
                const Icon(Icons.person, size: 60, color: Colors.white),
          );
        }
      } catch (e) {
        return const Icon(Icons.person, size: 60, color: Colors.white);
      }
    }
    // 3. Default Icon
    return const Icon(Icons.person, size: 60, color: Colors.white);
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool obscureText = false, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label :', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller, obscureText: obscureText, keyboardType: keyboardType, validator: validator,
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(prefixIcon: Icon(icon, color: const Color(0xFFBF36FF)), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)),
      ),
    ]);
  }
}