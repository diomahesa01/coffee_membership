class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String noHp;
  final DateTime? tanggalLahir;
  final int poin;
  final String level;
  final int totalTransaksi;
  final String kodeReferral;
  final int totalReferral;
  final bool isMember;
  final int saldo; // ✅ Field saldo

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.noHp,
    this.tanggalLahir,
    required this.poin,
    required this.level,
    required this.totalTransaksi,
    required this.kodeReferral,
    required this.totalReferral,
    required this.isMember, 
    required this.saldo, // ✅ Wajib diisi saat membuat objek UserModel
  });

  static String hitungLevel(int totalTransaksi) {
    if (totalTransaksi >= 5000000) return 'Platinum';
    if (totalTransaksi >= 2000000) return 'Gold';
    if (totalTransaksi >= 500000) return 'Silver';
    return 'Bronze';
  }

  static List<int> warnaLevel(String level) {
    switch (level) {
      case 'Platinum':
        return [0xFF5C6BC0, 0xFF3949AB];
      case 'Gold':
        return [0xFF6F4E37, 0xFF8B5E3C];
      case 'Silver':
        return [0xFF607D8B, 0xFF455A64];
      default:
        return [0xFF8D6E63, 0xFF6D4C41];
    }
  }

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      nama: data['nama'] ?? '',
      email: data['email'] ?? '',
      noHp: data['noHp'] ?? '',
      tanggalLahir: data['tanggalLahir'] != null
          ? (data['tanggalLahir']).toDate()
          : null,
      poin: data['poin'] ?? 0,
      level: data['level'] ?? 'Bronze',
      totalTransaksi: data['totalTransaksi'] ?? 0,
      kodeReferral: data['kodeReferral'] ?? '',
      totalReferral: data['totalReferral'] ?? 0,
      isMember: data['isMember'] ?? false, 
      saldo: data['saldo'] ?? 0, // ✅ Data saldo diambil dari Firestore (Default 0 jika kosong)
    );
  }
}