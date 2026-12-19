import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseService {
  bool _initialized = false;

  bool get isInitialized => _initialized;
  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  Future<bool> initialize() async {
    try {
      await Firebase.initializeApp();
      _initialized = true;
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      return true;
    } on FirebaseException {
      _initialized = false;
      return false;
    } catch (_) {
      _initialized = false;
      return false;
    }
  }

  Future<void> ensureSignedIn() async {
    if (!_initialized) return;
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  }
}
