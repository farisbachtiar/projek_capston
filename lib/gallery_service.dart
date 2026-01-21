import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart'; // Untuk deteksi versi Android
import 'package:path/path.dart' as p;

class GalleryService {
  static Future<void> saveBase64Image(String base64String) async {
    try {
      // 1. Cek dan minta permission secara dinamis (support Android 13+)
      bool hasAccess = await _requestSmartPermission();
      
      if (!hasAccess) {
        // Jika permission tidak otomatis granted, fallback pakai Gal
        if (!await Gal.requestAccess()) {
          throw 'Izin akses galeri ditolak. Buka Pengaturan HP > Aplikasi > MyHeadStyle > Izin > Izinkan Foto/Penyimpanan.';
        }
      }

      // 2. Bersihkan format base64 (hapus prefix "data:image/jpeg;base64,")
      String cleanBase64 = base64String.contains(',')
          ? base64String.split(',').last
          : base64String;

      // Decode base64 menjadi bytes
      Uint8List bytes = base64Decode(cleanBase64);

      // 3. Simpan sementara ke folder temp
      final tempDir = await getTemporaryDirectory();
      String fileName = "MyHeadStyle_${DateTime.now().millisecondsSinceEpoch}.jpg";
      final filePath = p.join(tempDir.path, fileName);

      final file = File(filePath);
      await file.writeAsBytes(bytes); // tulis file sementara

      // 4. Simpan ke galeri (album custom)
      await Gal.putImage(filePath, album: 'MyHeadStyle');

      // 5. Hapus file sementara supaya tidak penuh
      if (await file.exists()) {
        await file.delete();
      }

    } catch (e) {
      print("Error GalleryService: $e");

      // Propagasi error agar bisa ditangkap UI
      if (e is GalException) {
        throw "Gagal menyimpan: ${e.type}";
      }
      rethrow;
    }
  }

  // --- PERMISSION SMART HANDLING UNTUK ANDROID ---
  static Future<bool> _requestSmartPermission() async {
    if (Platform.isIOS) {
      // iOS cukup cek status akses dari Gal
      return await Gal.hasAccess();
    }

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;

      // Android 13 / SDK 33 ke atas
      // Android 13 memisahkan izin foto & video dari storage umum
      if (androidInfo.version.sdkInt >= 33) {
        var status = await Permission.photos.status;
        if (status.isGranted) return true;

        status = await Permission.photos.request();
        return status.isGranted;
      } 
      // Android 12 ke bawah pakai storage permission lama
      else {
        var status = await Permission.storage.status;
        if (status.isGranted) return true;

        status = await Permission.storage.request();
        return status.isGranted;
      }
    }

    // default return true untuk OS lain
    return true;
  }
}
