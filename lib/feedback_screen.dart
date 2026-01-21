import 'package:flutter/material.dart';
import 'api_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  // Controller untuk input pesan feedback dari user
  final TextEditingController _msgController = TextEditingController();

  // Default rating bintang = 5
  int _rating = 5;

  // Untuk handle loading saat submit feedback
  bool _isLoading = false;

  // =============================
  //  FUNCTION KIRIM FEEDBACK
  // =============================
  void _submit() async {
    if (_msgController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mohon isi pesan feedback Anda.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // PERBAIKAN: Tambahkan parameter rating: _rating
    final response = await ApiService.sendFeedback(
      rating: _rating, // Ambil nilai bintang dari variabel _rating
      message: _msgController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (response['status'] == 'success') {
      // AI mendeteksi sentimen (opsional untuk ditampilkan)
      String detected = response['detected_sentiment'] ?? "";
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Terkirim! AI mendeteksi sentimen: $detected"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? "Gagal mengirim feedback"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  // =============================
  //  UI / TAMPILAN FEEDBACK PAGE
  // =============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background gradasi ungu (matching profile theme)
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                // Tombol kembali
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                
                const SizedBox(height: 20),
                
                // Judul Halaman
                const Center(
                  child: Text(
                    'Beri Masukan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Card feedback putih semi transparan
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      // Judul dalam card
                      const Text(
                        "Bagaimana pengalaman Anda?",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 20),

                      // Rating bintang (custom clickable)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return IconButton(
                            icon: Icon(
                              index < _rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 40,
                            ),
                            onPressed: () {
                              // Update rating sesuai bintang yang dipencet
                              setState(() {
                                _rating = index + 1;
                              });
                            },
                          );
                        }),
                      ),

                      const SizedBox(height: 20),

                      // Input feedback dari user
                      TextField(
                        controller: _msgController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: "Tulis kritik, saran, atau request fitur disini...",
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Tombol Kirim Feedback
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6A1B9A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  "Kirim Feedback",
                                  style: TextStyle(color: Colors.white, fontSize: 18),
                                ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
