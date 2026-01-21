import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:myheadstyle/gallery_service.dart';
import 'api_service.dart';
import 'package:path_provider/path_provider.dart';

class EditStylePage extends StatefulWidget {
  final String imageBase64;
  final String gender;
  final String faceShape; // 🔥 Data hasil scan

  const EditStylePage({super.key, required this.imageBase64, required this.gender, required this.faceShape});

  @override
  State<EditStylePage> createState() => _EditStylePageState();
}

class _EditStylePageState extends State<EditStylePage> {
  late String currentImage;
  bool isLoading = false;
  bool isSaving = false;
  String selectedCategory = "Rambut";

  @override
  void initState() {
    super.initState();
    currentImage = widget.imageBase64;
  }

  // Database Asset Lengkap Sesuai Versi Kamu
  List<Map<String, dynamic>> getAssets() {
    bool isMale = widget.gender.toLowerCase().contains("laki") || widget.gender.toLowerCase().contains("pria") || widget.gender.toLowerCase().contains("male");
    if (selectedCategory == "Rambut") {
      return isMale ? [
        {"label": "Side Swept", "image": "assets/images/hair/male/m1.png"},
        {"label": "Quiff Grey", "image": "assets/images/hair/male/m2.png"},
        {"label": "Wolf Cut", "image": "assets/images/hair/male/m3.png"},
        {"label": "Side Part", "image": "assets/images/hair/male/m4.png"},
      ] : [
        {"label": "Layered", "image": "assets/images/hair/female/f1.png"},
        {"label": "Messy Bun", "image": "assets/images/hair/female/f2.png"},
        {"label": "Wavy Blonde", "image": "assets/images/hair/female/f3.png"},
        {"label": "Straight", "image": "assets/images/hair/female/f4.png"},
      ];
    } else if (selectedCategory == "Kacamata") {
      return [
        {"label": "Wayfarer", "image": "assets/images/glasses/g1.png"},
        {"label": "Round", "image": "assets/images/glasses/g2.png"},
        {"label": "Aviator", "image": "assets/images/glasses/g3.png"},
        {"label": "Sporty", "image": "assets/images/glasses/g4.png"},
      ];
    } else if (selectedCategory == "Hijab") {
      return [
        {"label": "Black Basic", "image": "assets/images/hijab/h1.png"},
        {"label": "Navy Shawl", "image": "assets/images/hijab/h2.png"},
        {"label": "Cream", "image": "assets/images/hijab/h3.png"},
        {"label": "Pink", "image": "assets/images/hijab/h4.png"},
      ];
    } else if (selectedCategory == "Warna") {
      return [
        {"label": "Silver", "color": Colors.grey},
        {"label": "Blonde", "color": Colors.amberAccent},
        {"label": "Red", "color": Colors.redAccent},
        {"label": "Blue", "color": Colors.blueAccent},
        {"label": "Black", "color": Colors.black},
        {"label": "Brown", "color": Colors.brown},
      ];
    }
    return [];
  }

  Future<void> _processAiEdit(Map<String, dynamic> item) async {
    setState(() => isLoading = true);
    try {
      String editType = selectedCategory == "Kacamata" ? "glasses" : selectedCategory == "Hijab" ? "hijab" : selectedCategory == "Rambut" ? "hair" : "color";
      String value = editType == "color" ? item['label'] : item['image'].split('/').last.replaceAll('.png', '');
      
      final response = await ApiService.processEditLocal(
        imageBase64: widget.imageBase64, 
        editType: editType, 
        value: value
      );
      
      if (response['status'] == 'success') {
        setState(() => currentImage = "data:image/jpeg;base64,${response['image_result']}");
        _showSnack("✨ Style berhasil diterapkan!", Colors.green);
      }
    } catch (e) {
      _showSnack("Gagal memproses AI", Colors.red);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleSave() async {
    setState(() => isSaving = true);
    try {
      await GalleryService.saveBase64Image(currentImage);
      String clean = currentImage.contains(',') ? currentImage.split(',').last : currentImage;
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/ai_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(base64Decode(clean));

      // 🔥 FIX: Kirim faceShape dan Gender ke History
      await ApiService.saveToHistory(
        imageFile: file, 
        styleName: "MyHeadStyle - $selectedCategory", 
        faceShape: widget.faceShape, 
        gender: widget.gender
      );
      _showSnack("✅ Tersimpan di Galeri & History!", Colors.green);
    } catch (e) {
      _showSnack("❌ Gagal simpan", Colors.red);
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final assets = getAssets();
    return Scaffold(
      backgroundColor: const Color(0xFFB120E5),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: const Text("Styling", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.save, color: Colors.white),
            onPressed: (isLoading || isSaving) ? null : _handleSave,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Stack(alignment: Alignment.center, children: [
              ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.memory(base64Decode(currentImage.contains(',') ? currentImage.split(',').last : currentImage), fit: BoxFit.cover)),
              if (isLoading) Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(15)), child: Column(mainAxisSize: MainAxisSize.min, children: const [CircularProgressIndicator(color: Colors.white), SizedBox(height: 10), Text("AI sedang bekerja...", style: TextStyle(color: Colors.white))])),
            ]),
          )),
          Container(
            height: 300,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
            child: Column(children: [
              const SizedBox(height: 15),
              SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ["Rambut", "Warna", "Kacamata", "Hijab"].map((cat) {
                bool isSelected = selectedCategory == cat;
                return GestureDetector(onTap: () => setState(() => selectedCategory = cat), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(children: [
                  CircleAvatar(backgroundColor: isSelected ? Colors.white : Colors.white24, child: Icon(cat == "Rambut" ? Icons.face : cat == "Warna" ? Icons.palette : cat == "Kacamata" ? Icons.remove_red_eye : Icons.checkroom, color: isSelected ? const Color(0xFFB120E5) : Colors.white)),
                  const SizedBox(height: 6),
                  Text(cat, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))
                ])));
              }).toList())),
              const Divider(color: Colors.white30, height: 25),
              Expanded(child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 0.75, crossAxisSpacing: 15, mainAxisSpacing: 15),
                itemCount: assets.length,
                itemBuilder: (context, index) {
                  final item = assets[index];
                  return GestureDetector(onTap: () => _processAiEdit(item), child: Column(children: [
                    Expanded(child: item.containsKey('color') ? CircleAvatar(backgroundColor: item['color'], radius: 25) : Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), image: DecorationImage(image: AssetImage(item['image']), fit: BoxFit.contain)))),
                    const SizedBox(height: 5),
                    Text(item['label'], style: const TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center)
                  ]));
                },
              ))
            ]),
          ),
        ],
      ),
    );
  }
}