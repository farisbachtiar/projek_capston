import 'package:flutter/material.dart';

class HairStyleWidget extends StatelessWidget {
  final String gender;
  final Function(String folder, String name) onStyleSelected;

  const HairStyleWidget({
    super.key,
    required this.gender,
    required this.onStyleSelected,
  });

  @override
  Widget build(BuildContext context) {
    String g = gender.toLowerCase();
    bool isMale = g.contains("laki") || g.contains("male") || g.contains("pria");

    String subFolder = isMale ? "male" : "female";
    
    // ✅ TAMBAH ITEM KE-4 (dari 3 → 4)
    List<String> styles = isMale 
        ? ["m1", "m2", "m3", "m4"] 
        : ["f1", "f2", "f3", "f4"];

    return SizedBox(
      height: 160, // ✅ Tinggi ditambah sedikit
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: styles.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              onStyleSelected(subFolder, styles[index]);
              
              // ✅ Feedback visual
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Gaya rambut ${styles[index]} diterapkan'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              width: 100,
              margin: const EdgeInsets.only(right: 15, top: 10, bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // ✅ Gambar rambut dengan error handling
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        "assets/images/hair/$subFolder/${styles[index]}.png",
                        fit: BoxFit.cover,
                        width: 90,
                        height: 130,
                        errorBuilder: (context, error, stackTrace) {
                          // ✅ Debug: Print error untuk troubleshooting
                          debugPrint("❌ Gambar tidak ditemukan: assets/images/hair/$subFolder/${styles[index]}.png");
                          return const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              size: 40,
                              color: Color(0xFFB120E5),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  
                  // ✅ Label nama style
                  Positioned(
                    bottom: 5,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: Text(
                        styles[index].toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}