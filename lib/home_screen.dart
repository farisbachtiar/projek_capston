import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';
import 'result_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart'; // ✅ Halaman profile

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isWanita = false; // ➤ switch gender
  bool _isLoading = false; // ➤ indikator loading proses
  int _selectedIndex = 0; // ➤ untuk nav bottom bar aktif
  final ImagePicker _picker = ImagePicker(); // ➤ untuk akses kamera / galeri

  // ====== PICK IMAGE DARI KAMERA / GALERI ======
  Future<void> _handleAction(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 70, // ➤ kompres biar cepat kirim & hemat bandwidth
    );

    if (pickedFile != null) {
      _processAnalysis(File(pickedFile.path));
    }
  }

  // ====== PROSES ANALISIS WAJAH KE BACKEND ======
  Future<void> _processAnalysis(File imageFile) async {
    setState(() => _isLoading = true); // ➤ aktifkan overlay loading

    try {
      // ➤ ambil userId firebase, fallback ke "anonymous" kalau belum login
      String userId = FirebaseAuth.instance.currentUser?.uid ?? "anonymous";

      // ➤ kirim file ke API + parameter gender + hijab
      final response = await ApiService.analyzeFace(
        imageFile: imageFile,
        gender: isWanita ? "Wanita" : "Pria",
        isHijab: isWanita,
        userId: userId,
      );

      // ➤ jika sukses, navigasi ke hasil
      if (response['status'] == 'success' && response['data'] != null) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(data: response['data']),
          ),
        );
      } 
      // ➤ kalau gagal, tampilkan pesan error
      else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "Gagal menganalisis")),
        );
      }

    } catch (e) {
      // ➤ catching error runtime
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );

    } finally {
      // ➤ always matikan loading
      setState(() => _isLoading = false);
    }
  }

  // ====== UI MAIN ======
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        // ➤ BACKGROUND gradient ungu
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBF36FF), Color(0xFF6A1B9A)],
          ),
        ),

        child: SafeArea(
          child: Stack(
            children: [
              // ====== MAIN CONTENT ======
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    const Text(
                      "Beranda",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // ➤ Tombol kamera
                    _buildMenuCard("Kamera", Icons.camera_alt_outlined, 
                      () => _handleAction(ImageSource.camera)),
                    const SizedBox(height: 20),

                    // ➤ Tombol galeri
                    _buildMenuCard("Galeri", Icons.image_outlined, 
                      () => _handleAction(ImageSource.gallery)),
                    const SizedBox(height: 35),

                    // ====== SWITCH GENDER ======
                    Row(
                      children: [
                        const Text(
                          "Pilih Gender",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),

                        Text(
                          "Pria",
                          style: TextStyle(
                            color: !isWanita ? Colors.white : Colors.white60,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // ➤ Switch Pria/Wanita + hijab auto true
                        Switch(
                          value: isWanita,
                          onChanged: (v) => setState(() => isWanita = v),
                          activeColor: Colors.white,
                          activeTrackColor: const Color(0xFFD354FF),
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: Colors.white24,
                        ),

                        Text(
                          "Wanita",
                          style: TextStyle(
                            color: isWanita ? Colors.white : Colors.white60,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 120),
                  ],
                ),
              ),

              // ====== NAVIGATION BOTTOM BAR ======
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.all(20),
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD354FF).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavIcon(Icons.home_outlined, 0, () {}),

                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ChatScreen()),
                          );
                        },
                        child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 38),
                      ),

                      // ➤ Tombol ke Profile
                      _buildNavIcon(Icons.person_outline, 2, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ProfileScreen()),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              // ====== OVERLAY LOADING ======
              if (_isLoading)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ====== CARD MENU (KAMERA / GALERI) ======
  Widget _buildMenuCard(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Icon(icon, size: 80, color: Colors.white),
          ],
        ),
      ),
    );
  }

  // ====== NAV ICON ACTIVE FEEDBACK ======
  Widget _buildNavIcon(IconData icon, int index, VoidCallback onTap) {
    return IconButton(
      icon: Icon(
        icon,
        color: _selectedIndex == index ? Colors.white : Colors.white70,
        size: 32,
      ),
      onPressed: () {
        setState(() => _selectedIndex = index);
        onTap();
      },
    );
  }
}
