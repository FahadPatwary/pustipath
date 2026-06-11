/// Run this once to create the demo account:
///   dart run create_demo.dart
///
/// Requires internet access to reach Supabase.
library;

import 'dart:convert';
import 'dart:io';

const _url = 'https://mwbtdbdqtzlcxsnptlvh.supabase.co';
const _key =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im13YnRkYmRxdHpsY3hzbnB0bHZoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc3Mjk0MzEsImV4cCI6MjA5MzMwNTQzMX0.aRX4sZvnF9TnU25YO8cVWH78RglnvYI4sYzR_nlMGnk';

// ── Demo credentials ─────────────────────────────────────────────────────────
const _phone    = '+8801911000001';       // enter as 1911000001 in the app (+880 prefix is added)
const _password = 'Demo@12345';
const _email    = '8801911000001@pushtipath.app'; // internal format used by auth

Future<void> main() async {
  final client = HttpClient();

  // ── Step 1: Create auth user ──────────────────────────────────────────────
  print('Creating auth user...');
  final signupReq = await client.postUrl(Uri.parse('$_url/auth/v1/signup'));
  signupReq.headers
    ..set('apikey', _key)
    ..set('Content-Type', 'application/json');
  signupReq.write(jsonEncode({'email': _email, 'password': _password}));
  final signupRes = await signupReq.close();
  final signupBody = jsonDecode(await signupRes.transform(utf8.decoder).join());

  if (signupRes.statusCode != 200) {
    print('❌ Auth signup failed (${signupRes.statusCode}): $signupBody');
    exit(1);
  }

  final userId = signupBody['user']?['id'] as String?;
  if (userId == null) {
    print('❌ No user ID returned. Body: $signupBody');
    exit(1);
  }
  print('✅ Auth user created. ID: $userId');

  // Small delay to let Supabase propagate the auth record
  await Future.delayed(const Duration(milliseconds: 500));

  // ── Step 2: Sign in to get access token (needed to insert into users table) -
  print('Signing in to get access token...');
  final signinReq = await client.postUrl(
      Uri.parse('$_url/auth/v1/token?grant_type=password'));
  signinReq.headers
    ..set('apikey', _key)
    ..set('Content-Type', 'application/json');
  signinReq.write(jsonEncode({'email': _email, 'password': _password}));
  final signinRes = await signinReq.close();
  final signinBody = jsonDecode(await signinRes.transform(utf8.decoder).join());

  final accessToken = signinBody['access_token'] as String?;
  if (accessToken == null) {
    print('❌ Sign-in failed: $signinBody');
    exit(1);
  }
  print('✅ Signed in successfully.');

  // ── Step 3: Insert user profile into users table ──────────────────────────
  print('Inserting user profile...');
  final profileReq = await client.postUrl(Uri.parse('$_url/rest/v1/users'));
  profileReq.headers
    ..set('apikey', _key)
    ..set('Authorization', 'Bearer $accessToken')
    ..set('Content-Type', 'application/json')
    ..set('Prefer', 'return=representation');

  final profile = {
    'id': userId,
    'phone_number': _phone,
    'full_name': 'Demo User',
    'role': 'mother',
    'district': 'Dhaka',
    'upazila': 'Mirpur',
    'village': 'Mirpur-10',
    'division': 'Dhaka',
    'preferred_language': 'bn',
    'is_active': true,
    'created_at': DateTime.now().toIso8601String(),
    'updated_at': DateTime.now().toIso8601String(),
    'last_login': DateTime.now().toIso8601String(),
  };
  profileReq.write(jsonEncode(profile));

  final profileRes = await profileReq.close();
  final profileBody =
      await profileRes.transform(utf8.decoder).join();

  if (profileRes.statusCode == 201 || profileRes.statusCode == 200) {
    print('✅ User profile inserted successfully.\n');
  } else {
    print('⚠️  Profile insert returned ${profileRes.statusCode}: $profileBody');
    print('   The auth user WAS created — insert the profile manually via the Dashboard.');
  }

  client.close();

  print('─' * 50);
  print('DEMO ACCOUNT CREDENTIALS');
  print('─' * 50);
  print('  Phone    : 1911000001  (enter without +880 prefix in the app)');
  print('  Password : Demo@12345');
  print('  Role     : Mother / Guardian');
  print('  Name     : Demo User');
  print('  Location : Mirpur, Dhaka');
  print('─' * 50);
}
