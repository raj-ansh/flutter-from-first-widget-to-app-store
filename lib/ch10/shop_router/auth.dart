import 'package:flutter/foundation.dart';

// #docregion auth
/// Whether the user is signed in. A [ChangeNotifier] (Chapter 14) tells
/// listeners, such as the router, when that changes.
class AuthState extends ChangeNotifier {
  bool _signedIn = false;
  bool get signedIn => _signedIn;

  void signIn() {
    _signedIn = true;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    notifyListeners();
  }
}
// #enddocregion auth
