import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

void main() async {
  // ⛔ HARUS: memastikan widget binding siap sebelum Firebase diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // 🔌 Inisialisasi Firebase sebelum app dijalankan
  try {
    await Firebase.initializeApp();
    print("✅ Firebase Terkoneksi!");
  } catch (e) {
    // ⚠️ Log error kalau Firebase gagal konek (misconfig / internet / dll)
    print("❌ Gagal Koneksi Firebase: $e");
  }

  // 🚀 Jalankan aplikasi utama
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ➤ Hilangkan banner debug merah
      title: 'MyHeadStyle', // ➤ Nama app (kadang dipakai OS untuk task manager)
      
      // 🎨 Theme global: warna utama ungu
      theme: ThemeData(primarySwatch: Colors.purple),

      // 👋 Halaman pertama saat app dibuka
      home: const OnboardingScreen(),
    );
  }
}
