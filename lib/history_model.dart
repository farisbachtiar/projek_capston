class HistoryModel {
  final String id;
  final String userId;
  final String imageUrl;
  final String? thumbnailUrl;
  final String styleName;
  final String faceShape;
  final String gender;
  final Map<String, dynamic> allScores;
  final Map<String, dynamic>? appliedStyles;
  final DateTime createdAt;
  final bool isFavorite;

  HistoryModel({
    required this.id,
    required this.userId,
    required this.imageUrl,
    this.thumbnailUrl,
    required this.styleName,
    required this.faceShape,
    required this.gender,
    required this.allScores,
    this.appliedStyles,
    required this.createdAt,
    this.isFavorite = false,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      
      // 🔥 FIX: Mengambil 'result_image_url' sesuai simpanan Backend Python kamu
      imageUrl: json['result_image_url'] ?? json['photo_base64'] ?? json['image_url'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? json['thumbnailUrl'] ?? json['thumbnail'],
      
      styleName: json['style_name'] ?? json['styleName'] ?? 'MyHeadStyle Result',
      
      // 🔥 FIX: Mengambil 'face_shape' (snake_case) agar tidak UNKNOWN lagi
      faceShape: json['face_shape'] ?? json['faceShape'] ?? 'Unknown',
      gender: json['gender'] ?? 'Unknown',
      
      allScores: json['all_scores'] != null 
          ? Map<String, dynamic>.from(json['all_scores'])
          : (json['allScores'] != null ? Map<String, dynamic>.from(json['allScores']) : {}),
      
      appliedStyles: json['applied_styles'] != null 
          ? Map<String, dynamic>.from(json['applied_styles'])
          : (json['appliedStyles'] != null ? Map<String, dynamic>.from(json['appliedStyles']) : null),

      createdAt: _parseDateTime(json['timestamp'] ?? json['created_at']),
      isFavorite: json['is_favorite'] ?? json['isFavorite'] ?? false,
    );
  }

  static DateTime _parseDateTime(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    if (dateValue is DateTime) return dateValue;
    if (dateValue is String) {
      try { return DateTime.parse(dateValue); } catch (_) { return DateTime.now(); }
    }
    return DateTime.now();
  }

  // ✅ Getter pembersih Base64 agar gambar muncul (membuang header data:image/jpeg;base64,)
  String get cleanBase64 {
    if (imageUrl.isEmpty) return "";
    String clean = imageUrl;
    if (clean.contains(',')) {
      clean = clean.split(',').last; 
    }
    return clean.replaceAll('\n', '').replaceAll(' ', '').trim();
  }

  bool get isBase64 => imageUrl.contains('base64') || !imageUrl.startsWith('http');
}