import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  }) : _auth =
           auth ??
           FirebaseAuth.instance,
       _googleSignIn =
           googleSignIn ??
           GoogleSignIn();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  Stream<
    User?
  >
  authStateChanges() => _auth.authStateChanges();

  Future<
    UserCredential
  >
  signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<
    UserCredential
  >
  registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (displayName !=
            null &&
        displayName.isNotEmpty) {
      await credential.user?.updateDisplayName(
        displayName,
      );
    }
    return credential;
  }

  Future<
    UserCredential
  >
  signInWithGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account ==
        null) {
      throw StateError(
        'Google girişi iptal edildi.',
      );
    }
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    return _auth.signInWithCredential(
      credential,
    );
  }

  Future<
    void
  >
  signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<
    void
  >
  sendPasswordReset(
    String email,
  ) {
    return _auth.sendPasswordResetEmail(
      email: email,
    );
  }

  Future<
    String
  >
  getIdToken() async {
    final user = _auth.currentUser;
    if (user ==
        null) {
      throw StateError(
        'Aktif kullanıcı yok.',
      );
    }
    final token = await user.getIdToken();
    if (token ==
        null) {
      throw StateError(
        'Token alınamadı.',
      );
    }
    return token;
  }
}
