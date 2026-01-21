import 'package:flutter/material.dart';
import 'login_screen.dart'; // Import halaman tujuan setelah onboarding

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // 🎨 Gradien warna untuk background onboarding
    const bgGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFBF36FF),
        Color(0xFF6A1B9A),
      ],
    );

    return Scaffold(
      body: Container(
        width: double.infinity,   // ✔ Full width layar
        height: double.infinity,  // ✔ Full height layar
        decoration: const BoxDecoration(gradient: bgGradient), // Pasang background gradient

        child: Column(
          children: [
            const Spacer(flex: 2), // ➤ Kosongkan ruang atas agar layout lebih rapi

            // 🔹 BAGIAN LOGO APLIKASI
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white, // Background putih untuk logo
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Image.asset(
                  "assets/logo.png", // ✔ Logo harus ada dalam assets
                  width: 150,
                  height: 150,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🔹 NAMA APLIKASI
            const Text(
              "MyHeadStyle",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

            const Spacer(flex: 1),

            // 🔹 HEADING
            const Text(
              "Selamat Datang",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // 🔹 SUBTITLE / DESKRIPSI
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Kami akan bantu temukan gaya rambut yang cocok untukmu",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),

            const Spacer(flex: 2),

            // 🔹 TOMBOL MULAI / CTA BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    // ➤ Navigasi ke halaman LoginScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD354FF), // Warna ungu cerah
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25), // Tombol melengkung
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    "Mulai",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
