import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/models/user.dart' as app_models;
import 'offline_cache_service.dart';
import 'fcm_service.dart';

/// FINAL FIX: Simplified auth service that avoids race conditions
/// Key principles:
/// 1. Synchronous profile creation (write immediately after auth)
/// 2. No listener pause/resume complexity
/// 3. Explicit error handling
/// 4. Manual state management
class FirebaseAuthService extends ChangeNotifier {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final Connectivity _connectivity = Connectivity();
  OfflineCacheService? _cache;

  app_models.User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  void setCacheService(OfflineCacheService cache) {
    _cache = cache;
  }

  app_models.User? get currentUser => _currentUser;
  bool get isLoggedIn =>
      _currentUser != null && _auth.currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize: check for existing session and listen for auth changes
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        await _loadUserProfile(firebaseUser.uid);
      }
    } catch (e) {
      _errorMessage = _parseError(e);
      debugPrint('Initialize error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    // Listen to auth state changes
    _auth.authStateChanges().listen((firebase_auth.User? firebaseUser) {
      if (firebaseUser != null) {
        _loadUserProfile(firebaseUser.uid);
      } else {
        _currentUser = null;
        _cache?.clearAll();
        notifyListeners();
      }
    });
  }

  // Load user profile from Firestore
  Future<void> _loadUserProfile(String userId) async {
    try {
      final doc = await db.collection('users').doc(userId).get();
      if (doc.exists) {
        _currentUser = _mapFirestoreUserToAppUser(doc.data()!);
        notifyListeners();
      } else {
        // Profile doesn't exist - only sign out if user wasn't just created
        if (_currentUser != null) {
          await _auth.signOut();
          _currentUser = null;
          _errorMessage = 'প্রোফাইল পাওয়া যায়নি। পুনরায় নিবন্ধন করুন।';
          notifyListeners();
        }
      }
    } catch (e) {
      _errorMessage = _parseError(e);
      debugPrint('Load profile error: $e');
    }
  }

  /// Loads the Firestore profile for the currently-authenticated Firebase user.
  /// Used after an out-of-band sign-in (e.g. OTP login via custom token) so the
  /// app can route by role without waiting on the authStateChanges listener.
  /// Also registers the FCM token, matching the password-login path.
  Future<bool> reloadProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    await _loadUserProfile(uid);
    if (_currentUser != null) {
      await FcmService().initialize(uid);
    }
    return _currentUser != null;
  }

  // Login with phone and password
  Future<bool> login(String phoneNumber, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Network check
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        _errorMessage = 'ইন্টারনেট সংযোগ নেই। পুনরায় চেষ্টা করুন।';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final cleanPhone = phoneNumber.replaceAll('+', '');
      final authEmail = '$cleanPhone@pushtipath.app';

      try {
        await _auth.signInWithEmailAndPassword(
          email: authEmail,
          password: password,
        );
      } catch (e) {
        // KNOWN firebase_auth BUG (v4.x): "PigeonUserDetails" cast error is
        // thrown even though sign-in succeeded. If we are actually signed in,
        // treat it as success; otherwise rethrow to surface the real error.
        if (_auth.currentUser == null) rethrow;
        debugPrint('signIn threw (likely PigeonUserDetails bug): $e');
      }

      // Ensure profile is loaded for the now-authenticated user.
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _loadUserProfile(uid);
        // Register FCM token so this device receives push notifications.
        await FcmService().initialize(uid);
      }

      _isLoading = false;

      // Success ONLY if the Firestore profile actually loaded. An authenticated
      // user with no profile is an orphaned/invalid account — sign out cleanly.
      if (_currentUser == null) {
        await _auth.signOut();
        _errorMessage =
            'প্রোফাইল পাওয়া যায়নি। অনুগ্রহ করে পুনরায় নিবন্ধন করুন।';
        notifyListeners();
        return false;
      }

      notifyListeners();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _parseFirebaseAuthError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// FINAL FIX: Simplified register with NO RACE CONDITION
  /// Strategy:
  /// 1. Create Firebase Auth user
  /// 2. Immediately write profile to Firestore (synchronous from user's perspective)
  /// 3. Load profile into _currentUser manually
  /// 4. Return success without relying on listeners
  Future<bool> register({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String role,
    String? email,
    String? district,
    String? upazila,
    String? village,
    String? unionName,
    String? division,
    String? postCode,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? dateOfBirth,
    String? bloodGroup,
    String? nidNumber,
    // Administrative location ids (canonical, for zone matching)
    String? divisionId,
    String? districtId,
    String? upazilaId,
    String? unionId,
    // Bengali display names
    String? divisionBn,
    String? districtBn,
    String? upazilaBn,
    String? unionBn,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Network check
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        _errorMessage = 'ইন্টারনেট সংযোগ নেই। পুনরায় চেষ্টা করুন।';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Step 1: Create Firebase Auth user
      final cleanPhone = phoneNumber.replaceAll('+', '');
      final authEmail = '$cleanPhone@pushtipath.app';

      firebase_auth.User? authUser;
      try {
        final userCredential = await _auth.createUserWithEmailAndPassword(
          email: authEmail,
          password: password,
        );
        authUser = userCredential.user;
      } on firebase_auth.FirebaseAuthException catch (e) {
        _errorMessage = _parseFirebaseAuthError(e);
        _isLoading = false;
        notifyListeners();
        return false;
      } catch (e) {
        // KNOWN firebase_auth BUG (v4.x): the plugin throws
        // "type 'List<Object?>' is not a subtype of type 'PigeonUserDetails?'"
        // while deserializing the result, EVEN THOUGH the account was created
        // successfully. Recover by reading the already-authenticated user.
        debugPrint('createUser threw (likely PigeonUserDetails bug): $e');
        authUser = _auth.currentUser;
        if (authUser == null) {
          _errorMessage = 'অ্যাকাউন্ট তৈরি করা যায়নি। পুনরায় চেষ্টা করুন।';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      if (authUser == null) {
        _errorMessage = 'অ্যাকাউন্ট তৈরি করা যায়নি। পুনরায় চেষ্টা করুন।';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final userId = authUser.uid;

      // Step 2: Build and save profile data to Firestore
      final userData = <String, dynamic>{
        'id': userId,
        'phone_number': phoneNumber,
        'full_name': fullName,
        'role_id': role,
        'role': role, // Backward compatibility
        'preferred_language': 'bn',
        'is_active': true,
        // CHWs who self-register from the app must be approved by a web admin
        // before they can be assigned to an area. Other roles need no approval.
        if (role == 'chw') 'verification_status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'last_login': FieldValue.serverTimestamp(),
        if (email != null && email.isNotEmpty) 'email': email,
        if (district != null) 'district': district,
        if (upazila != null) 'upazila': upazila,
        if (village != null) 'village': village,
        if (unionName != null) 'union_name': unionName,
        if (unionName != null) 'union': unionName,
        if (division != null) 'division': division,
        if (postCode != null) 'post_code': postCode,
        // Canonical location ids — used to match the user to a web-created zone.
        if (divisionId != null) 'division_id': divisionId,
        if (districtId != null) 'district_id': districtId,
        if (upazilaId != null) 'upazila_id': upazilaId,
        if (unionId != null) 'union_id': unionId,
        // Bengali display names.
        if (divisionBn != null) 'division_bn': divisionBn,
        if (districtBn != null) 'district_bn': districtBn,
        if (upazilaBn != null) 'upazila_bn': upazilaBn,
        if (unionBn != null) 'union_bn': unionBn,
        if (emergencyContactName != null)
          'emergency_contact_name': emergencyContactName,
        if (emergencyContactPhone != null)
          'emergency_contact_phone': emergencyContactPhone,
        if (dateOfBirth != null)
          'date_of_birth': Timestamp.fromDate(dateOfBirth),
        if (bloodGroup != null) 'blood_group': bloodGroup,
        if (nidNumber != null) 'nid_number': nidNumber,
      };

      // Write profile to Firestore
      await db.collection('users').doc(userId).set(userData);

      // Step 3: Manually load the profile (don't wait for listener)
      // Add small delay to ensure write is propagated
      await Future.delayed(const Duration(milliseconds: 300));

      final doc = await db.collection('users').doc(userId).get();
      if (doc.exists) {
        final docData = doc.data();
        if (docData == null) {
          throw Exception('Document exists but data is null');
        }
        // Ensure proper type casting
        final profileData = Map<String, dynamic>.from(docData);
        _currentUser = _mapFirestoreUserToAppUser(profileData);
      } else {
        throw Exception('Profile creation verification failed');
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Register error: $e');
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();

      // Cleanup: delete orphaned auth user
      try {
        await _auth.currentUser?.delete();
      } catch (_) {}

      return false;
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    String? fullName,
    String? email,
    String? district,
    String? upazila,
    String? village,
    String? unionName,
    String? division,
    String? postCode,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? dateOfBirth,
    String? bloodGroup,
    String? profilePhotoUrl,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        _errorMessage = 'কোনো প্রমাণীকৃত ব্যবহারকারী পাওয়া যায়নি';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final updateData = <String, dynamic>{
        'updated_at': FieldValue.serverTimestamp(),
      };

      if (fullName != null) updateData['full_name'] = fullName;
      if (email != null) updateData['email'] = email;
      if (district != null) updateData['district'] = district;
      if (upazila != null) updateData['upazila'] = upazila;
      if (village != null) updateData['village'] = village;
      if (unionName != null) updateData['union_name'] = unionName;
      if (division != null) updateData['division'] = division;
      if (postCode != null) updateData['post_code'] = postCode;
      if (emergencyContactName != null)
        updateData['emergency_contact_name'] = emergencyContactName;
      if (emergencyContactPhone != null)
        updateData['emergency_contact_phone'] = emergencyContactPhone;
      if (dateOfBirth != null)
        updateData['date_of_birth'] = Timestamp.fromDate(dateOfBirth);
      if (bloodGroup != null) updateData['blood_group'] = bloodGroup;
      if (profilePhotoUrl != null)
        updateData['profile_photo_url'] = profilePhotoUrl;

      await db.collection('users').doc(userId).update(updateData);
      final doc = await db.collection('users').doc(userId).get();
      _currentUser = _mapFirestoreUserToAppUser(doc.data()!);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    final userId = _currentUser?.id;
    if (userId != null) {
      await FcmService().clearToken(userId);
    }
    await _auth.signOut();
    _currentUser = null;
    _cache?.clearAll();
    notifyListeners();
  }

  // Check if phone is already registered
  Future<bool> isPhoneRegistered(String phoneNumber) async {
    try {
      final cleanPhone = phoneNumber.replaceAll('+', '');
      final querySnapshot = await db
          .collection('users')
          .where('phone_number', isEqualTo: phoneNumber)
          .limit(1)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking phone registration: $e');
      return false;
    }
  }

  // Map Firestore user to app user with bulletproof error handling
  app_models.User _mapFirestoreUserToAppUser(dynamic dbUserData) {
    try {
      // Handle any type of input - convert to Map<String, dynamic>
      Map<String, dynamic> dbUser;

      if (dbUserData is Map<String, dynamic>) {
        dbUser = dbUserData;
      } else if (dbUserData is Map) {
        // Convert generic Map to Map<String, dynamic>
        dbUser = Map<String, dynamic>.from(dbUserData);
      } else {
        throw FormatException('Unexpected data type: ${dbUserData.runtimeType}');
      }

      app_models.UserRole role;
      final roleId = (dbUser['role_id'] ?? dbUser['role'] ?? 'mother').toString();

      switch (roleId) {
        case 'mother':
        case 'guardian':
          role = app_models.UserRole.guardian;
          break;
        case 'chw':
          role = app_models.UserRole.chw;
          break;
        case 'supervisor':
          role = app_models.UserRole.chw;
          break;
        case 'volunteer':
          role = app_models.UserRole.volunteer;
          break;
        case 'admin':
        case 'health_official':
          role = app_models.UserRole.chw;
          break;
        default:
          role = app_models.UserRole.guardian;
      }

      final fullName = (dbUser['full_name'] as String?) ?? 'User';
      final nameParts = fullName.split(' ');
      final firstName = nameParts.first;
      final lastName =
          nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;

      return app_models.User(
        id: _safeString(dbUser['id']),
        phoneNumber: _safeString(dbUser['phone_number']),
        firstName: firstName,
        lastName: lastName,
        email: dbUser['email'] as String?,
        role: role,
        district: dbUser['district'] as String?,
        upazila: dbUser['upazila'] as String?,
        village: dbUser['village'] as String?,
        createdAt: _safeTimestamp(dbUser['created_at']),
        lastLoginAt: _safeTimestamp(dbUser['last_login']),
        // CHW approval state set by a web admin. Read both casings to be safe.
        verificationStatus:
            (dbUser['verification_status'] ?? dbUser['verificationStatus'])
                as String?,
        areaId: (dbUser['area_id'] ?? dbUser['areaId']) as String?,
      );
    } catch (e) {
      debugPrint('Error mapping Firestore user: $e');
      // Return a minimal user object to prevent crashes
      return app_models.User(
        id: '',
        phoneNumber: '',
        firstName: 'User',
        lastName: null,
        email: null,
        role: app_models.UserRole.guardian,
        district: null,
        upazila: null,
        village: null,
        createdAt: DateTime.now(),
        lastLoginAt: null,
      );
    }
  }

  // Safe string getter
  String _safeString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }

  // Safe timestamp getter
  DateTime _safeTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  // Parse Firebase Auth errors
  String _parseFirebaseAuthError(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'পাসওয়ার্ড খুবই দুর্বল। শক্তিশালী পাসওয়ার্ড ব্যবহার করুন।';
      case 'email-already-in-use':
        return 'এই ফোন নম্বরটি ইতিমধ্যে নিবন্ধিত।';
      case 'invalid-email':
        return 'অবৈধ ফোন নম্বর ফর্ম্যাট।';
      case 'user-not-found':
        return 'ব্যবহারকারী পাওয়া যায়নি।';
      case 'wrong-password':
        return 'ভুল পাসওয়ার্ড।';
      case 'too-many-requests':
        return 'অনেক ব্যর্থ প্রচেষ্টা। পরে আবার চেষ্টা করুন।';
      default:
        return 'অথেন্টিকেশন ত্রুটি: ${e.message}';
    }
  }

  // Parse general errors
  String _parseError(dynamic e) {
    if (e is SocketException) {
      return 'নেটওয়ার্ক সংযোগ ব্যর্থ। ইন্টারনেট সংযোগ পরীক্ষা করুন।';
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'অনুমতি নেই। পুনরায় চেষ্টা করুন।';
      }
      return 'ডাটাবেস ত্রুটি: ${e.message}';
    }
    return 'কিছু একটা ভুল হয়েছে। পুনরায় চেষ্টা করুন।';
  }
}
