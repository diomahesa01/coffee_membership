import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ── 1. LOGIN USERNAME / EMAIL & PASSWORD (UPDATED) ──────────────────────────
  Future<User?> login(String usernameOrEmail, String password) async {
    String emailToBeUsed = usernameOrEmail.trim();

    try {
      // Cek apakah input mengandung karakter '@'. Jika TIDAK, dideteksi sebagai USERNAME
      if (!emailToBeUsed.contains('@')) {
        print("LOG AUTH: Input dideteksi sebagai Username. Mencari email di Firestore...");

        // Cari dokumen di koleksi 'users' yang field 'username'-nya cocok
        final snapshot = await _firestore
            .collection('users')
            .where('username', isEqualTo: emailToBeUsed)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          // Ambil email yang terikat dengan username tersebut
          emailToBeUsed = snapshot.docs.first.data()['email'] ?? '';
          print("LOG AUTH: Username ditemukan! Email yang digunakan: $emailToBeUsed");
        } else {
          // Jika username tidak ditemukan di Firestore, langsung lempar error
          throw 'Username tidak terdaftar.';
        }
      } else {
        print("LOG AUTH: Input dideteksi sebagai Email.");
      }

      // Jalankan proses login Firebase Auth menggunakan Email yang valid
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: emailToBeUsed,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Mengubah kode error Firebase menjadi pesan yang user-friendly
      if (e.code == 'user-not-found') {
        throw 'Email tidak terdaftar.';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'Password yang Anda masukkan salah.';
      } else if (e.code == 'invalid-email') {
        throw 'Format email tidak valid.';
      } else if (e.code == 'user-disabled') {
        throw 'Akun ini telah dinonaktifkan.';
      }
      throw e.message ?? 'Terjadi kesalahan saat login.';
    } catch (e) {
      // Memastikan error teks custom (seperti 'Username tidak terdaftar.') lolos utuh ke UI
      throw e.toString().replaceAll('Exception: ', '');
    }
  }

  // ── 2a. LOGIN DENGAN APPLE ──────────────────────────────────────────────────
  Future<User?> loginWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oAuthProvider = OAuthProvider('apple.com');
      final credential = oAuthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final UserCredential result = await _auth.signInWithCredential(credential);
      final User? user = result.user;

      if (user != null) {
        final doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (!doc.exists) {
          String nama = '';
          if (appleCredential.givenName != null || appleCredential.familyName != null) {
            nama = [
              appleCredential.givenName,
              appleCredential.familyName,
            ].whereType<String>().join(' ').trim();
          }

          await _firestore.collection('users').doc(user.uid).set({
            'nama': nama,
            'email': user.email ?? '',
            'noHp': '',
            'tanggalLahir': null,
            'poin': 0,
            'level': 'Bronze',
            'totalTransaksi': 0,
            'kodeReferral': '',
            'totalReferral': 0,
            'isMember': false,
            'role': 'member',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return user;
    } catch (e) {
      throw e.toString();
    }
  }

  // ── 2b. LOGIN DENGAN GOOGLE ──────────────────────────────────────────────────
  Future<User?> loginWithGoogle() async {
    try {
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // Pengguna membatalkan dialog login

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential result = await _auth.signInWithCredential(credential);
      final User? user = result.user;

      // Jika user berhasil login, cek & buat dokumen di Firestore jika belum ada
      if (user != null) {
        final doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (!doc.exists) {
          await _firestore.collection('users').doc(user.uid).set({
            'nama': user.displayName ?? '',
            'email': user.email ?? '',
            'noHp': '',
            'tanggalLahir': null,
            'poin': 0,
            'level': 'Bronze',
            'totalTransaksi': 0,
            'kodeReferral': '',
            'totalReferral': 0,
            'isMember': false,
            'role': 'member', // Ditambahkan agar data user baru konsisten memiliki role string
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return user;
    } catch (e) {
      throw e.toString();
    }
  }

  // ── 3. REGISTER AKUN BIASA ─────────────────────────────────────────────────
  Future<User?> registerAkun({
    required String email,
    required String password,
    required String nama,
    required String username,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        await user.updateDisplayName(nama);

        await _firestore.collection('users').doc(user.uid).set({
          'nama': nama,
          'email': email,
          'username': username.trim().toLowerCase(),
          'noHp': '',
          'tanggalLahir': null,
          'poin': 0,
          'level': 'Bronze',
          'totalTransaksi': 0,
          'kodeReferral': '',
          'totalReferral': 0,
          'isMember': false,
          'role': 'member', // Ditambahkan agar pendaftaran akun baru langsung terdefinisi sebagai member
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw 'Email ini sudah digunakan oleh akun lain.';
      } else if (e.code == 'weak-password') {
        throw 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      } else if (e.code == 'invalid-email') {
        throw 'Format email tidak valid.';
      }
      throw e.message ?? 'Terjadi kesalahan saat mendaftar.';
    } catch (e) {
      throw e.toString();
    }
  }

  // ── 4. FUNGSI BARU: KIRIM EMAIL RESET PASSWORD ─────────────────────────────
  Future<void> kirimEmailResetPassword(String email) async {
    try {
      print("LOG: Mengirim email reset password ke $email");
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw 'Email tidak terdaftar di sistem kami.';
      } else if (e.code == 'invalid-email') {
        throw 'Format email yang Anda masukkan salah.';
      }
      throw e.message ?? 'Gagal mengirim email reset password.';
    } catch (e) {
      print("ERROR RESET PASSWORD: $e");
      throw e.toString();
    }
  }

  // ── 5. AKTIVASI MEMBERSHIP ──────────────────────────────────────────────────
  Future<Map<String, dynamic>> aktivasiMembership({
    required String nama,
    required String noHp,
    required String email,
    required DateTime tanggalLahir,
    String kodeReferralDipakai = '',
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw 'User tidak ditemukan';

      String kodeReferral = uid.substring(0, 8).toUpperCase();
      int poinAwal = 100;
      String referralDariUid = '';

      if (kodeReferralDipakai.isNotEmpty) {
        final cekReferral = await _firestore
            .collection('users')
            .where('kodeReferral', isEqualTo: kodeReferralDipakai.toUpperCase())
            .limit(1)
            .get();

        if (cekReferral.docs.isNotEmpty) {
          final referrerDoc = cekReferral.docs.first;
          referralDariUid = referrerDoc.id;

          final poinReferrer = referrerDoc.data()['poin'] ?? 0;
          await _firestore
              .collection('users')
              .doc(referralDariUid)
              .update({
            'poin': poinReferrer + 50,
            'totalReferral': FieldValue.increment(1),
          });

          final namaMember = _auth.currentUser?.displayName ?? '';
          final emailMember = _auth.currentUser?.email ?? '';
          await _firestore
              .collection('users')
              .doc(referralDariUid)
              .collection('referral')
              .add({
            'namaReferral': namaMember,
            'emailReferral': emailMember,
            'bonusPoin': 50,
            'tanggal': FieldValue.serverTimestamp(),
          });

          poinAwal = poinAwal + 25;
        }
      }

      // Menggunakan set(merge: true) alih-alih update() supaya proses ini
      // tetap berhasil walaupun dokumen users/{uid} belum pernah dibuat
      // sebelumnya (misalnya karena alur baru: guest langsung daftar member
      // tanpa melalui registerAkun() terlebih dahulu).
      await _firestore.collection('users').doc(uid).set({
        'nama': nama,
        'noHp': noHp,
        'tanggalLahir': Timestamp.fromDate(tanggalLahir),
        'poin': poinAwal,
        'kodeReferral': kodeReferral,
        'kodeReferralDipakai': kodeReferralDipakai.toUpperCase(),
        'referralDariUid': referralDariUid,
        'isMember': true,
        'role': 'member', // Memastikan field role tetap aman terisi string 'member'
        'memberSince': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return {
        'poin': poinAwal,
        'pakaiReferral':
            kodeReferralDipakai.isNotEmpty && referralDariUid.isNotEmpty,
      };
    } catch (e) {
      throw e.toString();
    }
  }

  // ── 6. LOGOUT (EMAIL + GOOGLE) ──────────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  // ── 7. GET CURRENT USER ─────────────────────────────────────────────────────
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ── 8. OPTIMASI BARU: GET ROLE USER TUNGGAL (1x Read Dokumen Firestore) ──────
  Future<String> dapatkanRoleUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      
      if (doc.exists) {
        final data = doc.data();
        
        // Utama: Jika dokumen sudah bermigrasi menggunakan field string tunggal 'role'
        if (data != null && data.containsKey('role')) {
          return data['role'] ?? 'member';
        }

        // Cadangan: Antisipasi jika ada dokumen lama yang masih memakai boolean terpisah
        if (data?['isAdmin'] == true) return 'admin';
        if (data?['isKasir'] == true) return 'kasir';
      }
      
      return 'member'; // Default jika dokumen tidak ditemukan atau role kosong
    } catch (e) {
      print("LOG ERROR GET ROLE: $e");
      return 'member'; // Fallback aman jika terjadi kendala timeout/jaringan
    }
  }

  // ── 9. LEGACY METHODS (Disederhanakan agar tetap berjalan efisien tanpa double read) ──
  Future<bool> cekIsAdmin(String uid) async {
    final role = await dapatkanRoleUser(uid);
    return role == 'admin';
  }

  Future<bool> cekIsKasir(String uid) async {
    final role = await dapatkanRoleUser(uid);
    return role == 'kasir';
  }
}