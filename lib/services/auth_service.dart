import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ── 1. LOGIN EMAIL & PASSWORD ──────────────────────────────────────────────
  Future<User?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Mengubah kode error Firebase menjadi pesan yang user-friendly
      if (e.code == 'user-not-found') {
        throw 'Email tidak terdaftar.';
      } else if (e.code == 'wrong-password') {
        throw 'Password yang Anda masukkan salah.';
      } else if (e.code == 'invalid-email') {
        throw 'Format email tidak valid.';
      } else if (e.code == 'user-disabled') {
        throw 'Akun ini telah dinonaktifkan.';
      }
      throw e.message ?? 'Terjadi kesalahan saat login.';
    } catch (e) {
      throw e.toString();
    }
  }

  // ── 2. LOGIN DENGAN GOOGLE ──────────────────────────────────────────────────
  Future<User?> loginWithGoogle() async {
    try {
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
          'noHp': '',
          'tanggalLahir': null,
          'poin': 0,
          'level': 'Bronze',
          'totalTransaksi': 0,
          'kodeReferral': '',
          'totalReferral': 0,
          'isMember': false,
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

      await _firestore.collection('users').doc(uid).update({
        'nama': nama,
        'noHp': noHp,
        'tanggalLahir': Timestamp.fromDate(tanggalLahir),
        'poin': poinAwal,
        'kodeReferral': kodeReferral,
        'kodeReferralDipakai': kodeReferralDipakai.toUpperCase(),
        'referralDariUid': referralDariUid,
        'isMember': true,
        'memberSince': FieldValue.serverTimestamp(),
      });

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
      final isSignedIn = await _googleSignIn.isSignedIn();
      if (isSignedIn) {
        await _googleSignIn.signOut();
      }
    } catch (_) {}
  }

  // ── 7. GET CURRENT USER ─────────────────────────────────────────────────────
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ── 8. CEK STATUS ADMIN ────────────────────────────────────────────────────
  Future<bool> cekIsAdmin(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data()?['isAdmin'] ?? false;
    } catch (e) {
      return false;
    }
  }
}