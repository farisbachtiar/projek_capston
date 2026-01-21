import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gal/gal.dart'; 
import 'package:path_provider/path_provider.dart'; 
import 'api_service.dart';
import 'history_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryModel> _historyList = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() { _isLoading = true; _hasError = false; });
    try {
      final response = await ApiService.getHistory();
      if (response['status'] == 'success') {
        final List<dynamic> rawData = response['data'] ?? [];
        setState(() {
          _historyList = rawData.map((item) => HistoryModel.fromJson(item as Map<String, dynamic>)).toList();
          _isLoading = false;
        });
      } else {
        setState(() { _hasError = true; _errorMessage = response['message'] ?? 'Error'; _isLoading = false; });
      }
    } catch (e) {
      setState(() { _hasError = true; _errorMessage = 'Koneksi gagal: $e'; _isLoading = false; });
    }
  }

  Future<void> _deleteHistory(String historyId, int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus History'),
        content: const Text('Yakin ingin menghapus item ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final response = await ApiService.deleteHistory(historyId);
      if (response['status'] == 'success') {
        setState(() => _historyList.removeAt(index));
      }
    } catch (e) { print(e); }
  }

  Future<void> _downloadImage(HistoryModel history) async {
    try {
      if (history.imageUrl.isEmpty) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menyimpan ke Galeri...')));
      Uint8List bytes = base64Decode(history.cleanBase64);
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/MHS_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(bytes);
      await Gal.putImage(file.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil Tersimpan! ✅'), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFBF36FF), Color(0xFF6A1B9A)])),
        child: SafeArea(
          child: Column(
            children: [
              Padding(padding: const EdgeInsets.all(20), child: Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
                const Text('History', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              ])),
              Expanded(
                child: _isLoading ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : _hasError ? _buildErrorState() : _historyList.isEmpty ? _buildEmptyState()
                : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: _historyList.length, itemBuilder: (context, index) => _buildHistoryCard(_historyList[index], index)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(HistoryModel history, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))]),
      child: Row(
        children: [
          Container(width: 80, height: 80, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey[200]), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: _buildImageWidget(history))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(history.styleName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(DateFormat('dd/MM/yyyy').format(history.createdAt), style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            const SizedBox(height: 5),
            Row(children: [
              _buildTag(history.gender, isGender: true), const SizedBox(width: 8), _buildTag(history.faceShape, isGender: false),
            ]),
          ])),
          PopupMenuButton<String>(
            onSelected: (val) { if (val == 'download') _downloadImage(history); if (val == 'delete') _deleteHistory(history.id, index); },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'download', child: Row(children: [Icon(Icons.download, color: Colors.green, size: 20), SizedBox(width: 10), Text('Download')])),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 10), Text('Hapus', style: TextStyle(color: Colors.red))])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, {required bool isGender}) {
    Color bg = isGender ? Colors.blue.withOpacity(0.1) : const Color(0xFFBF36FF).withOpacity(0.1);
    Color fg = isGender ? Colors.blue : const Color(0xFFBF36FF);
    if (isGender && text.toLowerCase().contains('female')) { bg = Colors.pink.withOpacity(0.1); fg = Colors.pink; }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)), child: Text(text.toUpperCase(), style: TextStyle(fontSize: 10, color: fg, fontWeight: FontWeight.bold)));
  }

  Widget _buildImageWidget(HistoryModel history) {
    if (history.imageUrl.isEmpty) return const Icon(Icons.image_not_supported, color: Colors.grey);
    if (history.isBase64) {
      try { return Image.memory(base64Decode(history.cleanBase64), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.red)); }
      catch (_) { return const Icon(Icons.broken_image, color: Colors.orange); }
    }
    return CachedNetworkImage(imageUrl: history.imageUrl, fit: BoxFit.cover, errorWidget: (_, __, ___) => const Icon(Icons.broken_image));
  }

  Widget _buildEmptyState() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.history_toggle_off, size: 80, color: Colors.white.withOpacity(0.5)), const SizedBox(height: 16), const Text("Belum ada history", style: TextStyle(color: Colors.white, fontSize: 18))]));

  Widget _buildErrorState() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error_outline, size: 80, color: Colors.white.withOpacity(0.5)), const SizedBox(height: 16), Text(_errorMessage, style: const TextStyle(color: Colors.white)), const SizedBox(height: 16), ElevatedButton(onPressed: _loadHistory, child: const Text("Coba Lagi"))]));
}