import 'package:flutter/material.dart';
import 'api_service.dart'; // API Service untuk panggil server Python
import 'login_screen.dart'; // Untuk navigasi kembali ke login

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  // Controller untuk ambil input user dari TextField
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // State loading untuk disable tombol saat proses request
  bool _isLoading = false;

  // Fungsi utama proses registrasi
  Future<void> _signUp() async {

    // === 1. VALIDASI INPUT ===
    if (_nameController.text.trim().isEmpty) {
      _showMsg("Nama tidak boleh kosong!", isError: true);
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showMsg("Email tidak boleh kosong!", isError: true);
      return;
    }

    if (_passwordController.text.length < 6) {
      _showMsg("Password minimal 6 karakter!", isError: true);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showMsg("Password tidak cocok!", isError: true);
      return;
    }
    // Set loading agar tombol tidak bisa ditekan
    setState(() => _isLoading = true);

    try {
      // === 2. KIRIM DATA KE SERVER PYTHON ===
      // Backend Python akan menyimpan ke Firestore / DB lain
      final response = await ApiService.register(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _nameController.text.trim(),
      );

      // === 3. CEK RESPON DARI SERVER ===
      bool isSuccess = false;

      // Case 1: response berisi email → dianggap sukses
      if (response.containsKey('email')) {
        isSuccess = true;
      
      // Case 2: response mengandung kata "berhasil"
      } else if (response['message'] != null &&
          response['message'].toString().toLowerCase().contains('berhasil')) {
        isSuccess = true;
      }

      // Stop loading
      setState(() => _isLoading = false);

      if (isSuccess) {
        // === SUKSES ===
        if (!mounted) return;

        _showMsg("✅ Berhasil Daftar! Data tersimpan di Server.", isError: false);

        // Kembalikan ke login setelah delay
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context);

      } else {
        // === GAGAL ===
        // Contoh: email sudah digunakan
        String errorMsg = response['message'] ?? "Gagal mendaftar.";
        _showMsg(errorMsg, isError: true);
      }

    } catch (e) {
      // === ERROR KONEKSI / SERVER DOWN ===
      if (mounted) setState(() => _isLoading = false);
      _showMsg("Gagal koneksi: Pastikan Server Nyala. Error: $e", isError: true);
    }
  }

  // Helper untuk menampilkan snackbar notifikasi
  void _showMsg(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Bersihkan controller dari memory
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        // Background gradient UI
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBF36FF), Color(0xFF6A1B9A)],
          ),
        ),

        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 60),

              // Logo
              Image.asset(
                "assets/logo.png",
                width: 150,
                height: 150,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person_add, size: 100, color: Colors.white),
              ),

              const SizedBox(height: 20),

              // Container putih isi form
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 25),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),

                child: Column(
                  children: [
                    const Text(
                      "Daftar",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Input Field
                    customTextField("Nama Lengkap", _nameController),
                    const SizedBox(height: 15),

                    customTextField("Email", _emailController),
                    const SizedBox(height: 15),

                    customTextField("Password", _passwordController, isPassword: true),
                    const SizedBox(height: 15),

                    customTextField("Konfirmasi Password", _confirmPasswordController, isPassword: true),

                    const SizedBox(height: 30),

                    // Tombol Sign Up
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signUp, // disable jika loading
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD354FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),

                        // Loading indicator
                        child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Sign Up",
                              style: TextStyle(color: Colors.white, fontSize: 18),
                            ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Navigasi ke Login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already Have an Account? "),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            "Sign In",
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Text("© MyHeadStyle",
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Custom widget untuk TextField
  Widget customTextField(String hint, TextEditingController controller, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword, // untuk password
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFD354FF), width: 2),
        ),
      ),
    );
  }
}
