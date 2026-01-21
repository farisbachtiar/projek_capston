import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class HairColorWidget extends StatefulWidget {
  final Function(String) onColorSelected;
  const HairColorWidget({super.key, required this.onColorSelected});

  @override
  State<HairColorWidget> createState() => _HairColorWidgetState();
}

class _HairColorWidgetState extends State<HairColorWidget> {
  Color pickerColor = const Color(0xFF8B4513); // Default brown

  @override
  Widget build(BuildContext context) {
    // ✅ HAPUS SingleChildScrollView - Tidak perlu scroll
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min, // ✅ PENTING: min size
        children: [
          // ✅ Color Wheel dengan ukuran fixed
          SizedBox(
            height: 110, // ✅ Dikurangi dari 120 → 110
            child: ColorPicker(
              pickerColor: pickerColor,
              onColorChanged: (color) => setState(() => pickerColor = color),
              colorPickerWidth: 250,
              pickerAreaHeightPercent: 0.6, // ✅ Dikurangi dari 0.7 → 0.6
              enableAlpha: false,
              displayThumbColor: false, // ✅ Hilangkan lingkaran putih
              paletteType: PaletteType.hueWheel,
              labelTypes: const [], // ✅ Hilangkan label RGB
              hexInputBar: false, // ✅ Hilangkan input hex
            ),
          ),

          const SizedBox(height: 10), // ✅ Dikurangi dari 12 → 10

          // ✅ Preview warna dengan hex code
          Container(
            width: double.infinity,
            height: 40, // ✅ Dikurangi dari 45 → 40
            decoration: BoxDecoration(
              color: pickerColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '#${pickerColor.value.toRadixString(16).substring(2).toUpperCase()}',
                style: TextStyle(
                  color: pickerColor.computeLuminance() > 0.5
                      ? Colors.black
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14, // ✅ Dikurangi dari 16 → 14
                ),
              ),
            ),
          ),

          const SizedBox(height: 10), // ✅ Dikurangi dari 12 → 10

          // ✅ Tombol Terapkan
          SizedBox(
            width: double.infinity,
            height: 40, // ✅ Dikurangi dari 45 → 40
            child: ElevatedButton.icon(
              onPressed: () {
                String hex =
                    '#${pickerColor.value.toRadixString(16).substring(2)}';
                widget.onColorSelected(hex);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Warna $hex diterapkan'),
                    duration: const Duration(seconds: 1),
                    backgroundColor: pickerColor,
                  ),
                );
              },
              icon:
                  const Icon(Icons.check_circle, color: Colors.white, size: 18),
              label: const Text(
                "Terapkan Warna",
                style: TextStyle(
                  fontSize: 14, // ✅ Dikurangi dari 16 → 14
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD354FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
