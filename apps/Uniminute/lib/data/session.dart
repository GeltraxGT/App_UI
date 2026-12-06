import 'package:flutter/foundation.dart';

/// The signed-in session (mock). No packages, no provider — a plain
/// top-level store with a [ValueNotifier] so the Cart screen can swap
/// its CTA between "Continue with …" and "Sign in to place order".
///
/// The mock user is signed in by default, matching the app's other
/// mock screens (the Cart, Account and Orders screens all assume a
/// signed-in shopper until sign-out is built in screen 10).
class SessionStore {
  /// True while the mock user is signed in. Default true.
  final ValueNotifier<bool> signedIn = ValueNotifier<bool>(true);

  /// Mock user — (INVENTED — spec §5, Account: no seed user exists).
  final String userName = 'Aarav Sharma';

  /// Mock user email — (INVENTED).
  final String userEmail = 'aarav@example.com';

  /// Mock user phone — (INVENTED).
  final String userPhone = '+91 98765 43210';

  void signIn() {
    signedIn.value = true;
  }

  void signOut() {
    signedIn.value = false;
  }
}

/// The app-wide session.
final sessionStore = SessionStore();
