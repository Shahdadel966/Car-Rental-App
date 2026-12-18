import 'package:firebase_auth/firebase_auth.dart';

class AppConfig {
  static const String currency = 'EGP';

  static String get currentUserId =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest';
}
