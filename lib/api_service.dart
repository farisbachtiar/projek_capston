import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // === URL server backend (Ganti URL Ngrok ini jika restart) ===
  static const String baseUrl =
      "https://zelda-noninspissating-effervescingly.ngrok-free.dev";

  static const String _tokenKey = 'auth_token';
  static String? _authToken;

  // ============================================================
  // TOKEN MANAGEMENT
  // ============================================================
  static Future<void> setAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getAuthToken() async {
    if (_authToken != null) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString(_tokenKey);
    return _authToken;
  }

  static Future<void> clearAuthToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getAuthToken();
    return {
      'ngrok-skip-browser-warning': 'true',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _processResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (response.statusCode == 401) {
        return {
          "status": "error",
          "message": "Sesi habis, silakan login ulang."
        };
      }
      if (body is Map) {
        if (body.containsKey('msg') && !body.containsKey('message')) {
          body['message'] = body['msg'];
        }
        if (response.statusCode >= 400 && !body.containsKey('status')) {
          body['status'] = 'error';
        }
      }
      return body;
    } catch (e) {
      return {
        "status": "error",
        "message": "Error parsing data (${response.statusCode})"
      };
    }
  }

  // ============================================================
  // AUTHENTICATION
  // ============================================================
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/register"),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Content-Type': 'application/json'
        },
        body: jsonEncode(
            {"email": email, "password": password, "full_name": fullName}),
      );
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/login"),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({"email": email, "password": password}),
      );
      final data = _processResponse(response);
      if (response.statusCode == 200 && data['token'] != null) {
        await setAuthToken(data['token']);
      }
      return data;
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> loginWithGoogle(String idToken) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/google-login"),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({"id_token": idToken}),
      );
      final data = _processResponse(response);
      if (response.statusCode == 200 && data['token'] != null) {
        await setAuthToken(data['token']);
      }
      return data;
    } catch (e) {
      return {"status": "error", "message": "Google Login Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> logout() async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(Uri.parse("$baseUrl/api/auth/logout"),
          headers: headers);
      await clearAuthToken();
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  // ============================================================
  // PROFILE & USER DATA
  // ============================================================
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(Uri.parse("$baseUrl/api/auth/profile"),
          headers: headers);
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    String? email,
  }) async {
    try {
      final headers = await _authHeaders();
      final body = {"full_name": fullName};
      if (email != null) body["email"] = email;
      final response = await http.put(Uri.parse("$baseUrl/api/auth/profile"),
          headers: headers, body: jsonEncode(body));
      final data = _processResponse(response);
      if (data['token'] != null) await setAuthToken(data['token']);
      return data;
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/change-password"),
        headers: headers,
        body: jsonEncode(
            {"current_password": currentPassword, "new_password": newPassword}),
      );
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> uploadProfilePhoto(File imageFile) async {
    try {
      final token = await getAuthToken();
      var request = http.MultipartRequest(
          'POST', Uri.parse("$baseUrl/api/auth/upload-photo"));
      request.headers.addAll({
        'ngrok-skip-browser-warning': 'true',
        'Authorization': 'Bearer $token'
      });
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));
      var streamedResponse = await request.send();
      return _processResponse(await http.Response.fromStream(streamedResponse));
    } catch (e) {
      return {"status": "error", "message": "Upload Gagal: $e"};
    }
  }

  // ============================================================
  // HISTORY
  // ============================================================
  static Future<Map<String, dynamic>> getHistory() async {
    try {
      final headers = await _authHeaders();
      final response =
          await http.get(Uri.parse("$baseUrl/api/history/"), headers: headers);
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> saveToHistory({
    required File imageFile,
    required String styleName,
    required String faceShape,
    required String gender,
  }) async {
    try {
      final token = await getAuthToken();
      var request =
          http.MultipartRequest('POST', Uri.parse("$baseUrl/api/history/"));
      request.headers.addAll({
        'ngrok-skip-browser-warning': 'true',
        'Authorization': 'Bearer $token'
      });
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));
      request.fields['style_name'] = styleName;
      request.fields['face_shape'] = faceShape;
      request.fields['gender'] = gender;
      var streamedResponse = await request.send();
      return _processResponse(await http.Response.fromStream(streamedResponse));
    } catch (e) {
      return {"status": "error", "message": "Gagal simpan history: $e"};
    }
  }

  static Future<Map<String, dynamic>> deleteHistory(String historyId) async {
    try {
      final headers = await _authHeaders();
      final response = await http.delete(
          Uri.parse("$baseUrl/api/history/$historyId"),
          headers: headers);
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> clearAllHistory() async {
    try {
      final headers = await _authHeaders();
      final response = await http
          .delete(Uri.parse("$baseUrl/api/history/clear"), headers: headers);
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  // ============================================================
  // CORE AI (ANALYSIS, CHAT RAG, EDIT)
  // ============================================================
  static Future<Map<String, dynamic>> analyzeFace({
    required File imageFile,
    required String gender,
    required bool isHijab,
    required String userId,
  }) async {
    try {
      var request = http.MultipartRequest(
          'POST', Uri.parse("$baseUrl/api/style/analyze"));
      request.headers.addAll({'ngrok-skip-browser-warning': 'true'});
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));
      request.fields['user_id'] = userId;
      request.fields['gender'] = gender;
      request.fields['is_hijab'] = isHijab.toString();
      var streamedResponse = await request.send();
      return _processResponse(await http.Response.fromStream(streamedResponse));
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<Map<String, dynamic>> sendChatToBot({
    required String message,
    required String userId,
    String? faceShape,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse("$baseUrl/api/chat"),
        headers: headers,
        body: jsonEncode({
          "user_id": userId,
          "message": message,
          "face_shape": faceShape ?? "Unknown"
        }),
      );
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "reply": "Gagal terhubung ke AI server."};
    }
  }

  static Future<Map<String, dynamic>> processEditLocal({
    required String imageBase64,
    required String editType,
    required String value,
  }) async {
    try {
      String cleanBase64 =
          imageBase64.contains(',') ? imageBase64.split(',').last : imageBase64;
      final response = await http
          .post(
            Uri.parse("$baseUrl/api/edit/process"),
            headers: {
              'ngrok-skip-browser-warning': 'true',
              'Content-Type': 'application/json'
            },
            body: jsonEncode({
              "image_base64": cleanBase64,
              "edit_type": editType,
              "value": value
            }),
          )
          .timeout(const Duration(seconds: 60));
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }

  // ============================================================
  // FEEDBACK (DENGAN USER ID)
  // ============================================================
  static Future<Map<String, dynamic>> sendFeedback({
    required int rating,
    required String message,
  }) async {
    try {
      final token = await getAuthToken();
      // Tips: Kamu bisa ambil userId dari SharedPreferences atau Auth,
      // tapi untuk sekarang kita kirim message & rating dulu.
      final response = await http.post(
        Uri.parse("$baseUrl/api/feedback"),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "rating": rating,
          "message": message
          // Jika ingin lebih detail, tambahkan: "user_id": "ID_DARI_AUTH"
        }),
      );
      return _processResponse(response);
    } catch (e) {
      return {"status": "error", "message": "Koneksi Gagal: $e"};
    }
  }
}
