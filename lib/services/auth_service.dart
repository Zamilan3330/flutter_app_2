import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register with email and password
  Future<UserCredential?> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // Update display name
      await userCredential.user?.updateDisplayName(fullName);
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Нууц үг хэтэрхий энгийн байна';
      case 'email-already-in-use':
        return 'Энэ имэйл хаяг аль хэдийн бүртгэлтэй байна';
      case 'invalid-email':
        return 'Имэйл хаяг буруу байна';
      case 'user-not-found':
        return 'Хэрэглэгч олдсонгүй';
      case 'wrong-password':
        return 'Нууц үг буруу байна';
      case 'user-disabled':
        return 'Энэ хэрэглэгч идэвхгүй болсон';
      case 'too-many-requests':
        return 'Хэт олон оролдлого хийлээ. Түр хүлээнэ үү';
      case 'operation-not-allowed':
        return 'Энэ үйлдэл зөвшөөрөгдөөгүй байна';
      default:
        return 'Алдаа гарлаа: ${e.message}';
    }
  }
}
