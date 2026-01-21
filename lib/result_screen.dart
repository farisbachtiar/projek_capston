import 'dart:convert';
import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'edit_style_page.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const ResultScreen({super.key, required this.data});

  // Fungsi pembersihan data base64
  String _cleanBase64(String source) {
    if (source.isEmpty) return "";
    if (source.contains(',')) {
      return source.split(',').last.trim();
    }
    return source.trim();
  }

  @override
  Widget build(BuildContext context) {
    final String faceShape = data['face_shape'] ?? 'Oval';
    final String recommendationsText = data['recommendations_text'] ?? 'Gaya ini sangat cocok untuk Anda!';
    final List<dynamic> recommendations = data['recommendations'] ?? [];
    
    // 🔥 FIX: Mengambil photo_base64 dari dictionary data
    final String rawBase64 = data['photo_base64'] ?? '';
    final String cleanedBase64 = _cleanBase64(rawBase64);
    
    final String gender = data['gender'] ?? 'Laki-Laki';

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
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    children: [
                      // --- AREA FOTO WAJAH ---
                      Container(
                        width: 250,
                        height: 280,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: cleanedBase64.isNotEmpty
                              ? Image.memory(
                                  base64Decode(cleanedBase64), // DECODE FOTO
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                                )
                              : const Icon(Icons.person, size: 100, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text("Bentuk Wajah Terdeteksi: $faceShape", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      
                      // --- REKOMENDASI BOX ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(25)),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Icon(Icons.lightbulb_outline, color: Colors.yellowAccent),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(recommendationsText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                                ]),
                                const SizedBox(height: 15),
                                ...recommendations.map((item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(children: [
                                    const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(item.toString(), style: const TextStyle(color: Colors.white))),
                                  ]),
                                )),
                              ],
                            ),
                            // Floating Button Chatbot
                            Positioned(
                              bottom: -5, right: -5,
                              child: GestureDetector(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(initialContext: data))),
                                child: const CircleAvatar(backgroundColor: Colors.white24, radius: 28, child: Icon(Icons.smart_toy, color: Colors.white, size: 35)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      
                      // --- TOMBOL EDIT ---
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD354FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 5),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => EditStylePage(
                              imageBase64: cleanedBase64, // Kirim foto ke edit page
                              gender: gender,
                              faceShape: faceShape,
                            )));
                          },
                          child: const Text("edit sekarang", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}