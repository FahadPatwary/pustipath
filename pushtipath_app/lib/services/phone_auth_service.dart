import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import 'firebase_auth_service.dart';

/// Handles real Firebase Phone Auth (SMS OTP) for two flows:
///
///  • **OTP login** — verify the phone, then exchange the phone-auth identity
///    for the user's real email/password account via the `otpLogin` Cloud
///    Function (which mints a custom token).
///  • **Password reset** — verify the phone, then call `resetPasswordWithOtp`
///    so the Admin SDK sets a new password on the matching account.
///
/// Accounts are keyed by the synthetic email `{phone}@pushtipath.app`, so phone
/// verification is the only channel that can prove ownership.
class PhoneAuthService extends ChangeNotifier {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  bool _isLoading = false;
  String? _errorMessage;
  String? _verificationId;
  int? _resendToken;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get canResend => _resendToken != null;

  void _update({bool? loading, String? error}) {
    if (loading != null) _isLoading = loading;
    _errorMessage = error;
    notifyListeners();
  }

  /// Sends an SMS OTP to [fullPhone] (E.164, e.g. `+8801XXXXXXXXX`).
  ///
  /// [onCodeSent] fires once the SMS has been dispatched. [onAutoVerified] may
  /// fire on Android instant verification (no code entry needed). [onFailed]
  /// reports a delivery/verification error.
  Future<void> sendOtp({
    required String fullPhone,
    required VoidCallback onCodeSent,
    void Function(fb.PhoneAuthCredential credential)? onAutoVerified,
    void Function(String message)? onFailed,
    bool isResend = false,
  }) async {
    _update(loading: true, error: null);
    await _auth.verifyPhoneNumber(
      phoneNumber: fullPhone,
      timeout: const Duration(seconds: 60),
      forceResendingToken: isResend ? _resendToken : null,
      verificationCompleted: (credential) {
        onAutoVerified?.call(credential);
      },
      verificationFailed: (e) {
        final msg = _mapAuthError(e);
        _update(loading: false, error: msg);
        onFailed?.call(msg);
      },
      codeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        _update(loading: false, error: null);
        onCodeSent();
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  fb.PhoneAuthCredential _credentialFor(String smsCode) =>
      fb.PhoneAuthProvider.credential(
        verificationId: _verificationId ?? '',
        smsCode: smsCode,
      );

  /// Completes an OTP login: signs in with the SMS code (phone identity), then
  /// swaps to the user's real account via the `otpLogin` Cloud Function and
  /// loads the profile through [authService]. Returns true on success.
  Future<bool> loginWithOtp(
    String smsCode,
    FirebaseAuthService authService,
  ) async {
    _update(loading: true, error: null);
    try {
      await _auth.signInWithCredential(_credentialFor(smsCode));

      final callable = _functions.httpsCallable('otpLogin');
      final result = await callable.call();
      final token = (result.data as Map?)?['token'] as String?;
      if (token == null || token.isEmpty) {
        throw Exception('No custom token returned');
      }

      await _auth.signInWithCustomToken(token);
      final ok = await authService.reloadProfile();
      if (!ok) {
        await _auth.signOut();
        _update(loading: false, error: 'প্রোফাইল লোড করা যায়নি। আবার চেষ্টা করুন।');
        return false;
      }

      _reset();
      _update(loading: false, error: null);
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _update(loading: false, error: _mapAuthError(e));
      return false;
    } on FirebaseFunctionsException catch (e) {
      await _auth.signOut(); // discard the throwaway phone identity
      _update(loading: false, error: _mapFunctionsError(e));
      return false;
    } catch (_) {
      await _auth.signOut();
      _update(loading: false, error: 'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।');
      return false;
    }
  }

  /// Verifies the OTP for a password-reset flow. Signs in with the phone
  /// identity (proving ownership) and stays signed in for [resetPassword].
  Future<bool> verifyOtpForReset(String smsCode) async {
    _update(loading: true, error: null);
    try {
      await _auth.signInWithCredential(_credentialFor(smsCode));
      _update(loading: false, error: null);
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _update(loading: false, error: _mapAuthError(e));
      return false;
    }
  }

  /// Sets a new password on the account matching the verified phone, via the
  /// `resetPasswordWithOtp` Cloud Function. Must be called after a successful
  /// [verifyOtpForReset]. Signs out afterwards so the user logs in fresh.
  Future<bool> resetPassword(String newPassword) async {
    _update(loading: true, error: null);
    try {
      final callable = _functions.httpsCallable('resetPasswordWithOtp');
      await callable.call({'newPassword': newPassword});
      await _auth.signOut();
      _reset();
      _update(loading: false, error: null);
      return true;
    } on FirebaseFunctionsException catch (e) {
      _update(loading: false, error: _mapFunctionsError(e));
      return false;
    } catch (_) {
      _update(loading: false, error: 'পাসওয়ার্ড পরিবর্তন ব্যর্থ হয়েছে।');
      return false;
    }
  }

  void _reset() {
    _verificationId = null;
    _resendToken = null;
  }

  String _mapAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-verification-code':
        return 'ভুল কোড। আবার চেষ্টা করুন।';
      case 'invalid-phone-number':
        return 'অবৈধ ফোন নম্বর।';
      case 'too-many-requests':
        return 'অনেকবার চেষ্টা করা হয়েছে। কিছুক্ষণ পরে আবার চেষ্টা করুন।';
      case 'session-expired':
        return 'কোডের মেয়াদ শেষ। নতুন কোড নিন।';
      case 'quota-exceeded':
        return 'এসএমএস সীমা অতিক্রম করেছে। পরে চেষ্টা করুন।';
      default:
        return 'যাচাই ব্যর্থ হয়েছে: ${e.message ?? e.code}';
    }
  }

  String _mapFunctionsError(FirebaseFunctionsException e) {
    if (e.code == 'not-found') {
      return 'এই নম্বরে কোনো অ্যাকাউন্ট নেই। অনুগ্রহ করে নিবন্ধন করুন।';
    }
    if (e.code == 'invalid-argument') {
      return 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';
    }
    return e.message ?? 'সার্ভার ত্রুটি। আবার চেষ্টা করুন।';
  }
}
