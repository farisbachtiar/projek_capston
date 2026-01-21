import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'edit_profile_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';
import 'feedback_screen.dart';
import 'home_screen.dart';
import 'chat_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ➤ Data profil user
  String userName = "Loading...";
  String userEmail = "";
  String? photoUrl;

  // ➤ Status loading
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // ----------------------------------------------------------
  // 🔹 MENGAMBIL DATA PROFIL USER dari backend
  // ----------------------------------------------------------
  Future<void> _loadUserData() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiService.getProfile();
      if (response['status'] == 'success' && response['user'] != null) {
        final user = response['user'];
        setState(() {
          userName = user['full_name'] ?? "No Name";
          userEmail = user['email'] ?? "No Email";
          photoUrl = user['profile_image_url'];
          isLoading = false;
        });
      } else {
        setState(() {
          userName = "Gagal Memuat";
          userEmail = "Silakan login ulang";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        userName = "Error Koneksi";
        isLoading = false;
      });
    }
  }

  // ----------------------------------------------------------
  // 🔹 HANDLE LOGOUT
  // ----------------------------------------------------------
  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.logout();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error logout: $e')),
        );
      }
    }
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
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  children: [
                    // 🔹 APP BAR CUSTOM
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios,
                                color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Text(
                            'Pengaturan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    // 🔹 GAMBAR PROFIL USER
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        color: Colors.white.withOpacity(0.2),
                      ),
                      child: ClipOval(child: _buildProfileImage()),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      userName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      userEmail,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 50),
                    // 🔹 MENU PENGATURAN
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        children: [
                          _buildMenuButton(
                            text: 'Edit Profile',
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const EditProfileScreen()),
                              );
                              if (result == true) _loadUserData();
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildMenuButton(
                            text: 'History',
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const HistoryScreen()));
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildMenuButton(
                            text: 'Feedback',
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const FeedbackScreen()));
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildMenuButton(
                            text: 'Log Out',
                            isLogout: true,
                            onTap: _handleLogout,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // 🔹 NAVIGATION BAR BAWAH
                    Container(
                      margin: const EdgeInsets.all(20),
                      height: 70,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD354FF).withOpacity(0.9),
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5))
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const HomeScreen())),
                            child: const Icon(Icons.home_outlined,
                                color: Colors.white70, size: 32),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const ChatScreen())),
                            child: const Icon(Icons.smart_toy_outlined,
                                color: Colors.white70, size: 38),
                          ),
                          const Icon(Icons.person,
                              color: Colors.white, size: 32),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // 🔹 Helper Foto Profil
  // ----------------------------------------------------------
  Widget _buildProfileImage() {
    if (photoUrl != null && photoUrl!.isNotEmpty) {
      try {
        if (photoUrl!.startsWith('data:image')) {
          var base64String = photoUrl!.split(',').last;
          return Image.memory(base64Decode(base64String), fit: BoxFit.cover);
        } else {
          return Image.network(photoUrl!, fit: BoxFit.cover);
        }
      } catch (e) {
        return const Icon(Icons.person, size: 60, color: Colors.white);
      }
    }
    return const Icon(Icons.person, size: 60, color: Colors.white);
  }

  // ----------------------------------------------------------
  // 🔹 Helper Menu Button
  // ----------------------------------------------------------
  Widget _buildMenuButton(
      {required String text,
      required VoidCallback onTap,
      bool isLogout = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
                color: isLogout ? Colors.red : Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
