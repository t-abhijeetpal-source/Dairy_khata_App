import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Firebase + Google Sign-In for this app.
///
/// **Firebase Console (you must do this once):**
/// 1. Open [Firebase Console](https://console.firebase.google.com/) → your project →
///    **Authentication** → **Sign-in method** → enable **Google**.
/// 2. **Project settings** → **Your apps** → Android app → add **SHA-1** and **SHA-256**
///    fingerprints (debug keystore for local runs; release keystore for Play builds).
///    Debug SHA-1 example:
///    `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
/// 3. Missing SHA-1 commonly causes `ApiException: 10` (DEVELOPER_ERROR) on Android.
///
/// **Sign-in flow:**
/// 1. [GoogleSignIn.signIn] — system account picker / consent.
/// 2. Read `accessToken` and `idToken` from [GoogleSignInAuthentication].
/// 3. [GoogleAuthProvider.credential] — builds an [OAuthCredential] for Firebase.
/// 4. [FirebaseAuth.signInWithCredential] — creates the Firebase session ([User]).
class GoogleAuthService {
  GoogleAuthService._();

  /// Shared instance; use this from UI (login / logout).
  static final GoogleAuthService instance = GoogleAuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Returns `null` if the user closed the Google account picker (cancel).
  /// Throws [FirebaseAuthException] (and rarely other errors) on real failures.
  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      return null;
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  /// Clears Firebase session and Google’s cached account so the next sign-in
  /// can show the account chooser again.
  Future<void> signOut() async {
    await Future.wait<void>([
      FirebaseAuth.instance.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
