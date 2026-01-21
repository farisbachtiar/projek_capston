import 'package:flutter/material.dart';

class GlassesWidget extends StatelessWidget {
  final Function(String name) onSelected;
  const GlassesWidget({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    // ✅ Tambah item ke-4 (g4.png)
    final List<String> items = ["g1", "g2", "g3", "g4"]; 

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              onSelected(items[index]);
              
              // ✅ Feedback visual
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Kacamata ${items[index]} diterapkan'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              width: 100,
              margin: const EdgeInsets.only(right: 15, top: 10, bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12, 
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  )
                ],
              ),
              child: Stack(
                children: [
                  // ✅ Gambar kacamata dengan fit yang lebih baik
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        "assets/images/glasses/${items[index]}.png",
                        fit: BoxFit.cover,
                        width: 90,
                        height: 130,
                        errorBuilder: (context, error, stackTrace) {
                          debugPrint("❌ Gambar tidak ditemukan: assets/images/glasses/${items[index]}.png");
                          return const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              color: Color(0xFFB120E5), 
                              size: 40,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  
                  // ✅ Label nama kacamata
                  Positioned(
                    bottom: 5,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(15),
                          bottomRight: Radius.circular(15),
                        ),
                      ),
                      child: Text(
                        items[index].toUpperCase(),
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