import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic>? initialContext;

  const ChatScreen({super.key, this.initialContext});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isBotThinking = false;
  
  String? _faceShape;
  String? _gender;
  bool? _isHijab;

  @override
  void initState() {
    super.initState();
    _setupContext(); 
  }

  void _setupContext() async {
    if (widget.initialContext != null) {
      setState(() {
        _faceShape = widget.initialContext!['face_shape'];
        _gender = widget.initialContext!['gender'];
        _isHijab = widget.initialContext!['is_hijab'];
      });

      _addBotMessage(
        "Halo! 👋 Saya melihat wajahmu terdeteksi $_faceShape. Ada yang ingin ditanyakan tentang gaya rambut ini?"
      );
    } else {
      _addBotMessage("Halo! 👋 Saya bisa membantu merekomendasikan gaya rambut.");
      await _loadLatestDataFromFirebase();
    }
  }

  Future<void> _loadLatestDataFromFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('style_history')
          .where('user_id', isEqualTo: user.uid)
          .orderBy('created_at', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final latest = snapshot.docs.first.data();
        setState(() {
          _faceShape = latest['face_shape'];
          _gender = latest['gender'];
          _isHijab = latest['is_hijab'];
        });
      }
    } catch (e) {
      print("Error loading context: $e");
    }
  }

  void _addBotMessage(String text) {
    setState(() {
      _messages.insert(0, {"sender": "bot", "text": text});
    });
  }

  // ==============================
  // HANDLE KIRIM PESAN USER (SINKRON DENGAN API SERVICE)
  // ==============================
  void _handleSendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    String userText = _controller.text;
    String userId = FirebaseAuth.instance.currentUser?.uid ?? "anonymous"; // Ambil UID

    setState(() {
      _messages.insert(0, {"sender": "user", "text": userText});
      _isBotThinking = true;
    });

    _controller.clear();

    try {
      // PERBAIKAN: Menambahkan userId agar sesuai dengan ApiService terbaru
      final response = await ApiService.sendChatToBot(
        message: userText,
        userId: userId, // Parameter yang tadinya kurang
        faceShape: _faceShape ?? "Unknown",
      );

      setState(() {
        _addBotMessage(response['reply'] ?? "Maaf, saya tidak mengerti.");
        _isBotThinking = false;
      });
    } catch (e) {
      setState(() {
        _addBotMessage("Maaf, koneksi ke server chatbot bermasalah.");
        _isBotThinking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBF36FF), 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "CHATBOT MyHeadStyle",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true, 
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                bool isBot = _messages[index]['sender'] == "bot";
                return _buildChatBubble(_messages[index]['text'], isBot);
              },
            ),
          ),

          if (_isBotThinking)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                "Bot sedang mengetik...",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      hintText: "Kirim pesan",
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _handleSendMessage(),
                  ),
                ),
                GestureDetector(
                  onTap: _handleSendMessage,
                  child: const Icon(
                    Icons.send_outlined,
                    color: Color(0xFFFF85A1),
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isBot) {
    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isBot ? const Color(0xFFFFD1DC) : const Color(0xFFFF85A1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isBot ? Radius.zero : const Radius.circular(20),
            bottomRight: isBot ? const Radius.circular(20) : Radius.zero,
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}