import 'package:firebase_auth/firebase_auth.dart';

class CashierAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw 'Email tidak terdaftar';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'Password salah';
      }
      throw e.message ?? 'Gagal login';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? getCurrentUser() => _auth.currentUser;

  String getCurrentUid() => _auth.currentUser?.uid ?? '';
}
