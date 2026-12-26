import 'package:flutter/foundation.dart';

import '../../ch15/data/result.dart';
import '../../ch16/api_exception.dart';
import '../../ch17/token_store.dart';
import 'inspection_repository.dart';
import 'sitecheck_api.dart';

// #docregion auth
/// Whether the inspector is signed in. The router listens to it.
class AuthController extends ChangeNotifier {
  AuthController(
    this._api,
    this._tokens,
    this._repository, {
    bool initiallySignedIn = false, // main() reads the token first
  }) : _signedIn = initiallySignedIn;

  final SiteCheckApi _api;
  final TokenStore _tokens;
  final InspectionRepository _repository;
  bool _signedIn;

  bool get signedIn => _signedIn;

  Future<Result<void>> signIn(String email, String password) async {
    try {
      await _tokens.save(await _api.signIn(email, password));
    } on ApiException catch (e) {
      return Err(e);
    }
    _set(true);
    return const Ok(null);
  }

  /// The inspector chose to sign out: forget the token and everything
  /// saved on the device, including reports not sent yet.
  Future<void> signOut() async {
    await _tokens.clear();
    await _repository.clear();
    _set(false);
  }

  /// The server refused the token (it expired or was revoked). Ask the
  /// inspector to sign in again, but keep their unsent work.
  Future<void> sessionExpired() async {
    await _tokens.clear();
    _set(false);
  }

  void _set(bool value) {
    if (_signedIn == value) return;
    _signedIn = value;
    notifyListeners();
  }
}
// #enddocregion auth
