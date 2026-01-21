// lib/models/user_model.dart

// 📌 Model User untuk aplikasi
// Tujuan: menyimpan struktur data user agar rapi, konsisten, dan mudah dipakai

class UserModel {
  // 📍 Data utama user
  final String uid;                 // UID dari Firebase Auth
  final String name;                // Nama lengkap user
  final String email;               // Email user
  final String? profileImageUrl;    // URL foto profil (opsional)
  final String? gender;             // Gender user (opsional)
  final DateTime createdAt;         // Waktu data dibuat
  final DateTime updatedAt;         // Waktu terakhir di-update

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImageUrl,
    this.gender,
    required this.createdAt,
    required this.updatedAt,
  });

  // 📌 Factory method: Konversi data Firestore → Model
  // `data` = map dari Firestore, `uid` dari auth/documentId
  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      gender: data['gender'],

      // Firestore menyimpan timestamp → perlu `.toDate()`
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
    );
  }

  // 📌 Konversi dari Model → Map (untuk save/update ke Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'gender': gender,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // 📌 copyWith → membuat salinan object tapi sebagian field bisa diganti
  // Contoh pemakaian:
  // user.copyWith(name: "Aisyah")
  UserModel copyWith({
    String? name,
    String? email,
    String? profileImageUrl,
    String? gender,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid, // UID tidak berubah
      name: name ?? this.name,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      gender: gender ?? this.gender,
      createdAt: createdAt, // createdAt tidak boleh berubah
      updatedAt: updatedAt ?? DateTime.now(), // auto update timestamp
    );
  }
}
