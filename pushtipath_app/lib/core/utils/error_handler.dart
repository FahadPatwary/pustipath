import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/exceptions/validation_exception.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class ErrorHandler {
  static void showError(
    BuildContext context,
    Object error, {
    String? customMessage,
  }) {
    final l = AppLocalizations.of(context)!;
    final errorInfo = _parseError(error, customMessage, l);
    if (errorInfo.isCritical) {
      _showErrorDialog(context, errorInfo, l);
    } else {
      _showErrorSnackBar(context, errorInfo, l);
    }
  }

  static _ErrorInfo _parseError(Object error, String? customMessage, AppLocalizations l) {
    if (customMessage != null && customMessage.isNotEmpty) {
      return _ErrorInfo(message: customMessage, isCritical: false);
    }

    if (error is ValidationException) {
      return _ErrorInfo(
        message: '${l.errValidation} ${error.message}',
        isCritical: false,
      );
    }

    if (error is FirebaseAuthException) {
      return _parseFirebaseAuthException(error, l);
    }

    if (error is FirebaseException) {
      return _parseFirebaseException(error, l);
    }

    if (error is SocketException) {
      return _ErrorInfo(message: l.errNoInternet, isCritical: false);
    }

    final msg = error.toString().toLowerCase();
    if (msg.contains('network') || msg.contains('connection') || msg.contains('timeout')) {
      return _ErrorInfo(message: l.errConnectionFailed, isCritical: false);
    }

    return _ErrorInfo(message: l.errGeneric, isCritical: false);
  }

  static _ErrorInfo _parseFirebaseAuthException(FirebaseAuthException error, AppLocalizations l) {
    switch (error.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return _ErrorInfo(message: l.errInvalidCredentials, isCritical: true);
      case 'email-already-in-use':
        return _ErrorInfo(message: l.errAlreadyRegistered, isCritical: true);
      case 'weak-password':
        return _ErrorInfo(message: l.errWeakPassword, isCritical: false);
      case 'too-many-requests':
        return _ErrorInfo(message: l.errTooManyRequests, isCritical: false);
      case 'network-request-failed':
        return _ErrorInfo(message: l.errNoInternet, isCritical: false);
      case 'session-expired':
      case 'user-token-expired':
        return _ErrorInfo(message: l.errSessionExpired, isCritical: true);
      default:
        return _ErrorInfo(
          message: error.message ?? l.errGeneric,
          isCritical: true,
        );
    }
  }

  static _ErrorInfo _parseFirebaseException(FirebaseException error, AppLocalizations l) {
    switch (error.code) {
      case 'permission-denied':
      case 'unauthorized':
        return _ErrorInfo(message: l.permissionDenied, isCritical: true);
      case 'not-found':
        return _ErrorInfo(message: l.errNotFound, isCritical: false);
      case 'unavailable':
      case 'internal':
        return _ErrorInfo(message: l.serverError, isCritical: false);
      case 'deadline-exceeded':
        return _ErrorInfo(message: l.errTimeout, isCritical: false);
      default:
        return _ErrorInfo(
          message: '${l.errDatabaseError} ${error.message ?? error.code}',
          isCritical: false,
        );
    }
  }

  static void _showErrorSnackBar(BuildContext context, _ErrorInfo errorInfo, AppLocalizations l) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorInfo.message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: l.close,
          textColor: Colors.white,
          onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
        ),
      ),
    );
  }

  static void _showErrorDialog(BuildContext context, _ErrorInfo errorInfo, AppLocalizations l) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(l.error),
          ],
        ),
        content: Text(errorInfo.message, style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              l.ok,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _ErrorInfo {
  final String message;
  final bool isCritical;
  _ErrorInfo({required this.message, required this.isCritical});
}
