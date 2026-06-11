# QA Agent Testing Prompt

## Context
The Pusthipath Flutter app has been migrated from Supabase to Firebase (Firebase Auth + Cloud Firestore). The migration is technically complete and Firestore security rules have been deployed. The app now needs comprehensive QA testing to verify functionality.

## Your Mission
Execute comprehensive QA testing of the Firebase authentication and Firestore data access flows. Focus on identifying any permission errors, authentication failures, or data access issues.

## Test Environment
- **Firebase Project**: `pustipath`
- **Firestore Rules**: Deployed (2026-06-03)
- **Test User Phone**: `+880 1560039297` (existing user)
- **New Test Phone**: `+880 1700000001` (for registration test)
- **App Platform**: Android (Flutter)

## Primary Test Objectives

### 🔴 CRITICAL (Must Pass)
1. **Login Flow**: User can login with phone and password, profile loads from Firestore
2. **No Permission Errors**: Zero `PERMISSION_DENIED` errors in Firebase Console logs
3. **Profile Access**: User can view and update their own profile
4. **Children Data**: Mother can view her children's profiles and add/view metrics

### 🟡 HIGH PRIORITY
5. **Registration Flow**: New users can register and create profile
6. **Phone Validation**: App checks if phone is already registered
7. **Network Error Handling**: Clear Bengali error messages for network failures
8. **Security Rules**: Users cannot access other users' data

### 🟢 MEDIUM PRIORITY
9. **Offline Caching**: Cached data displays when offline
10. **Metric Queue**: Failed writes retry after reconnection
11. **Error Messages**: All errors display in Bengali
12. **Session Management**: Orphaned auth sessions cleaned up properly

## Test Execution Steps

### Step 1: Pre-Test Verification
1. Open Firebase Console: https://console.firebase.google.com/project/pustipath
2. Navigate to Firestore Database > Rules
3. Verify rules updated today (2026-06-03)
4. Check users collection has test user with phone `+880 1560039297`

### Step 2: Critical Path Testing
1. **Run Login Test (TC-LOGIN-01)**:
   - Open app on Android device/emulator
   - Enter phone: `+880 1560039297`
   - Enter password: [actual password]
   - Tap "Login"
   - **VERIFY**: App loads home screen with user profile
   - **CHECK LOGS**: No `PERMISSION_DENIED` errors

2. **Run Children Access Test (TC-CHILD-01)**:
   - Navigate to "My Children" screen
   - **VERIFY**: Children list loads successfully
   - **CHECK LOGS**: Firestore query succeeds

3. **Run Profile Update Test (TC-PROFILE-02)**:
   - Navigate to profile edit screen
   - Update name or district
   - Tap "Save"
   - **VERIFY**: Update succeeds without errors

### Step 3: Full Test Suite
Execute all test cases in the comprehensive test plan:
📄 **Full Test Plan**: `docs/bugfixes/QA_TEST_PLAN_FIRESTORE_AUTH.md`

**Test Suites**:
- Suite 1: User Registration Flow (3 tests)
- Suite 2: User Login Flow (4 tests)
- Suite 3: Profile Data Access (3 tests)
- Suite 4: Children Data Access (4 tests)
- Suite 5: Security & Permissions (2 tests)
- Suite 6: Offline & Network Resilience (2 tests)

**Total Test Cases**: 18

### Step 4: Log Monitoring
During all tests, monitor Firebase Console:
1. Go to Firestore Database > Usage
2. Filter by `PERMISSION_DENIED` errors
3. Check if any queries are being denied
4. Cross-reference denied queries with test failures

### Step 5: Result Documentation
After testing, update the test execution log table in `QA_TEST_PLAN_FIRESTORE_AUTH.md` with:
- ✅ PASS - Test succeeded
- ❌ FAIL - Test failed (document error)
- ⚠️ BLOCKED - Cannot test due to dependency

## Success Criteria

**Test suite PASSES if:**
- ✅ Login flow (TC-LOGIN-01) succeeds
- ✅ No `PERMISSION_DENIED` errors in Firebase logs
- ✅ Children data loads for authenticated mother
- ✅ Profile updates succeed
- ✅ Network errors show Bengali messages
- ✅ Security rules prevent cross-user access

**Test suite FAILS if:**
- ❌ Any permission denied errors occur
- ❌ Login does not complete
- ❌ User profile fails to load
- ❌ Children data query is denied

## Bug Reporting

If you find issues, create a bug report with:
1. **Test Case ID**: (e.g., TC-LOGIN-01)
2. **Expected Result**: What should happen
3. **Actual Result**: What actually happened
4. **Error Logs**: Firebase error codes and messages
5. **Screenshots**: UI showing error state
6. **Reproduction Steps**: How to recreate the bug

## Reference Documentation

📄 **QA Test Plan**: `docs/bugfixes/QA_TEST_PLAN_FIRESTORE_AUTH.md` (detailed 18 test cases)  
📄 **Migration Summary**: `FIREBASE_MIGRATION_COMPLETE.md` (technical context)  
📄 **Firestore Rules Fix**: `docs/bugfixes/FIRESTORE_RULES_FIX.md` (security rules changes)  
📄 **Firestore Rules File**: `firestore.rules` (actual rules code)

## Quick Start Command

```bash
# Run the app on connected Android device
cd "E:\Software Engineering Lab\pusthipath\pushtipath_app"
flutter run
```

## Expected Timeline

- **Setup & Pre-verification**: 10 minutes
- **Critical Path Testing (3 tests)**: 15 minutes
- **Full Test Suite (18 tests)**: 45-60 minutes
- **Bug Documentation**: 15-30 minutes
- **Total Estimated Time**: 1.5 - 2 hours

## Contact for Issues

If you encounter blockers:
1. Check Firebase Console logs first
2. Verify Firestore rules are deployed
3. Confirm test user exists in Authentication tab
4. Review `FIRESTORE_RULES_FIX.md` for recent changes

## Your Deliverables

1. ✅ Updated test execution log table in `QA_TEST_PLAN_FIRESTORE_AUTH.md`
2. ✅ Bug reports for any failed tests (if applicable)
3. ✅ Summary report with pass/fail counts
4. ✅ Screenshots of critical errors (if any)
5. ✅ Recommendation: Release-ready OR needs fixes

---

**Ready to Start?**

1. Read the full test plan: `docs/bugfixes/QA_TEST_PLAN_FIRESTORE_AUTH.md`
2. Open Firebase Console: https://console.firebase.google.com/project/pustipath
3. Run the app: `flutter run`
4. Execute TC-LOGIN-01 first (critical path)
5. Monitor logs for permission errors
6. Document results in test execution log

**Good luck with testing!** 🚀
