# QA Test Plan: Firebase Authentication & Firestore Access

**Test Target**: Firebase Authentication and Firestore Security Rules  
**Date**: 2026-06-03  
**Context**: Post-migration from Supabase to Firebase, with Firestore rules fix applied

---

## Test Environment Setup

### Prerequisites
- Firebase project: `pustipath`
- Firestore security rules deployed (latest version)
- Flutter app built and running on Android device/emulator
- Network connectivity available
- Test user credentials ready

### Test User Credentials
- **Existing User Phone**: `+880 1560039297`
- **Existing User Password**: [Use actual password from database]
- **New User Phone**: `+880 1700000001` (or any unused number)
- **New User Password**: `TestPass123`

---

## Test Suite 1: User Registration Flow

### TC-REG-01: Check Phone Number Availability
**Objective**: Verify unauthenticated users can check if phone number is already registered

**Steps**:
1. Open app (not logged in)
2. Navigate to registration screen
3. Enter existing phone number: `+880 1560039297`
4. Tap "Check Availability" or trigger phone validation

**Expected Result**:
- ✅ App successfully queries Firestore without permission errors
- ✅ App shows "Phone number already registered" message
- ✅ User is prompted to login instead

**Pass Criteria**: No `PERMISSION_DENIED` errors in logs

---

### TC-REG-02: Register New User Account
**Objective**: Verify complete registration flow creates Firebase Auth user and Firestore profile

**Steps**:
1. Open app (not logged in)
2. Navigate to registration screen
3. Fill in registration form:
   - Phone: `+880 1700000001`
   - Password: `TestPass123`
   - Full Name: `QA Test User`
   - Role: `mother`
   - District: `Dhaka`
4. Tap "Register" button
5. Wait for registration to complete

**Expected Result**:
- ✅ Firebase Auth user created (email: `8801700000001@pushtipath.app`)
- ✅ Firestore profile document created in `users` collection
- ✅ Profile contains all submitted fields
- ✅ User is automatically logged in after registration
- ✅ User lands on home screen
- ✅ No permission denied errors in Firebase logs

**Pass Criteria**: Registration succeeds, user sees home screen

---

### TC-REG-03: Duplicate Phone Number Prevention
**Objective**: Verify app prevents duplicate registrations

**Steps**:
1. Attempt to register with same phone as TC-REG-02
2. Observe error handling

**Expected Result**:
- ✅ App shows "এই ফোন নম্বরটি ইতিমধ্যে নিবন্ধিত। দয়া করে লগইন করুন।"
- ✅ Registration is blocked
- ✅ User is redirected to login screen

**Pass Criteria**: Duplicate registration prevented with clear error message

---

## Test Suite 2: User Login Flow

### TC-LOGIN-01: Login with Valid Credentials
**Objective**: Verify authenticated user can login and access Firestore profile

**Steps**:
1. Open app (not logged in)
2. Navigate to login screen
3. Enter phone: `+880 1560039297`
4. Enter password: [actual password]
5. Tap "Login" button
6. Wait for authentication

**Expected Result**:
- ✅ Firebase Auth authenticates successfully
- ✅ App queries Firestore for user profile by `phone_number`
- ✅ Profile data loads successfully
- ✅ `last_login` timestamp updated in Firestore
- ✅ User lands on home screen
- ✅ User's name displayed in UI
- ✅ No `PERMISSION_DENIED` errors in logs

**Pass Criteria**: Login succeeds, user profile loads, home screen displays

---

### TC-LOGIN-02: Login with Invalid Password
**Objective**: Verify error handling for wrong password

**Steps**:
1. Navigate to login screen
2. Enter phone: `+880 1560039297`
3. Enter wrong password: `WrongPass123`
4. Tap "Login"

**Expected Result**:
- ✅ Firebase Auth rejects credentials
- ✅ App shows Bengali error: "ফোন নম্বর বা পাসওয়ার্ড সঠিক নয়। পুনরায় চেষ্টা করুন।"
- ✅ User remains on login screen

**Pass Criteria**: Clear error message, no app crash

---

### TC-LOGIN-03: Login with Unregistered Phone
**Objective**: Verify error handling for non-existent user

**Steps**:
1. Navigate to login screen
2. Enter unregistered phone: `+880 1999999999`
3. Enter any password
4. Tap "Login"

**Expected Result**:
- ✅ Firebase Auth rejects credentials (user-not-found)
- ✅ App shows error message in Bengali
- ✅ User remains on login screen

**Pass Criteria**: User-not-found handled gracefully

---

### TC-LOGIN-04: Login Without Network
**Objective**: Verify network error handling

**Steps**:
1. Disable device network (Airplane mode)
2. Attempt to login with valid credentials
3. Observe error handling

**Expected Result**:
- ✅ App detects no connectivity
- ✅ Shows Bengali error: "ইন্টারনেট সংযোগ নেই। অনুগ্রহ করে আপনার নেটওয়ার্ক সংযোগ পরীক্ষা করুন এবং পুনরায় চেষ্টা করুন।"
- ✅ No app crash

**Pass Criteria**: Network error handled with clear message

---

## Test Suite 3: Profile Data Access

### TC-PROFILE-01: View Own Profile
**Objective**: Verify authenticated user can read their own profile

**Steps**:
1. Login successfully (use TC-LOGIN-01)
2. Navigate to profile screen
3. Observe profile data display

**Expected Result**:
- ✅ Profile data loads from Firestore
- ✅ All fields displayed: name, phone, district, role, etc.
- ✅ No permission errors

**Pass Criteria**: Profile displays correctly

---

### TC-PROFILE-02: Update Own Profile
**Objective**: Verify user can update permitted profile fields

**Steps**:
1. Login successfully
2. Navigate to profile edit screen
3. Update fields: Full Name, District, Village
4. Tap "Save"

**Expected Result**:
- ✅ Firestore `update()` succeeds
- ✅ `updated_at` timestamp refreshed
- ✅ Updated data displays immediately
- ✅ No permission errors

**Pass Criteria**: Profile update succeeds

---

### TC-PROFILE-03: Prevent Role Escalation
**Objective**: Verify security rules prevent role tampering (manual Firestore test)

**Steps**:
1. Login as `mother` role user
2. Attempt to update profile with `role: 'admin'` via direct Firestore call

**Expected Result**:
- ✅ Firestore rejects update with `PERMISSION_DENIED`
- ✅ Role remains unchanged in database

**Pass Criteria**: Security rule blocks role escalation

---

## Test Suite 4: Children Data Access

### TC-CHILD-01: Fetch Children List
**Objective**: Verify mother can access her children's profiles

**Steps**:
1. Login as mother (use TC-LOGIN-01)
2. Navigate to "My Children" screen
3. Observe children list loading

**Expected Result**:
- ✅ Firestore query `where('mother_id', isEqualTo: userId)` succeeds
- ✅ Children profiles load and display
- ✅ Only authenticated mother's children shown
- ✅ No permission errors

**Pass Criteria**: Children list loads successfully

---

### TC-CHILD-02: Add New Child Profile
**Objective**: Verify mother can register a child

**Steps**:
1. Login as mother
2. Navigate to "Add Child" screen
3. Fill in child details:
   - Name: `Test Child`
   - Date of Birth: `2024-01-15`
   - Gender: `male`
4. Tap "Save"

**Expected Result**:
- ✅ Firestore `add()` succeeds
- ✅ Child document created with `mother_id` set to current user
- ✅ Child appears in children list
- ✅ No permission errors

**Pass Criteria**: Child profile created successfully

---

### TC-CHILD-03: View Child Metrics
**Objective**: Verify mother can view anthropometric metrics

**Steps**:
1. Login as mother
2. Select a child from list
3. Navigate to growth chart/metrics screen

**Expected Result**:
- ✅ Firestore query to `anthropometric_metrics` succeeds
- ✅ Metrics load and display on chart
- ✅ Data filtered by `child_id`
- ✅ No permission errors

**Pass Criteria**: Child metrics display correctly

---

### TC-CHILD-04: Add Metric Entry
**Objective**: Verify mother can log child measurements

**Steps**:
1. Login as mother
2. Select a child
3. Navigate to "Add Measurement" screen
4. Enter weight, height, MUAC
5. Tap "Save"

**Expected Result**:
- ✅ Firestore `add()` to `anthropometric_metrics` succeeds
- ✅ Metric entry created with current timestamp
- ✅ Chart updates with new data point
- ✅ No permission errors

**Pass Criteria**: Metric saved and visible in chart

---

## Test Suite 5: Security & Permissions

### TC-SEC-01: Prevent Cross-User Data Access
**Objective**: Verify users cannot access other users' children

**Manual Test** (requires Firestore Console or direct SDK):
1. Login as User A
2. Attempt to query children with `mother_id` of User B

**Expected Result**:
- ✅ Firestore rules deny query or return empty results
- ✅ User A cannot see User B's children

**Pass Criteria**: Cross-user data access blocked

---

### TC-SEC-02: Unauthenticated Access Prevention
**Objective**: Verify logged-out users cannot access protected data

**Steps**:
1. Logout from app
2. Attempt to navigate to protected screens (children, profile)
3. Observe app behavior

**Expected Result**:
- ✅ App redirects to login screen
- ✅ No Firestore queries executed while logged out
- ✅ UI shows "Please login" message

**Pass Criteria**: Unauthenticated access prevented at app level

---

## Test Suite 6: Offline & Network Resilience

### TC-OFFLINE-01: Login Failure Without Network
**Objective**: Already covered in TC-LOGIN-04

---

### TC-OFFLINE-02: Cached Data Access
**Objective**: Verify offline cache service provides data during network outage

**Steps**:
1. Login successfully (loads cache)
2. Navigate to children list (cache populated)
3. Logout or close app
4. Disable network
5. Login again (if cached credentials)
6. Navigate to children list

**Expected Result**:
- ✅ Cached children data displays from Hive
- ✅ No network errors for cached data
- ✅ UI indicates offline mode (if implemented)

**Pass Criteria**: Cached data accessible offline

---

### TC-OFFLINE-03: Metric Queue on Network Failure
**Objective**: Verify failed metric writes are queued for retry

**Steps**:
1. Login successfully
2. Disable network
3. Add a child metric
4. Observe "pending" indicator
5. Re-enable network
6. Wait for auto-retry

**Expected Result**:
- ✅ Metric insert queued locally in Hive
- ✅ After reconnect, queued write automatically retries
- ✅ Metric appears in Firestore after flush
- ✅ Optimistic UI shows metric immediately

**Pass Criteria**: Offline writes queued and flushed on reconnect

---

## Test Execution Checklist

### Pre-Test Setup
- [ ] Firebase project `pustipath` accessible
- [ ] Firestore rules deployed (version: 2026-06-03)
- [ ] Test device/emulator ready with network access
- [ ] Test user accounts created in Firebase Auth console
- [ ] Firebase Console open for log monitoring

### During Testing
- [ ] Monitor Firebase Console > Firestore > Usage for query success/failures
- [ ] Check Android Studio Logcat for `PERMISSION_DENIED` errors
- [ ] Take screenshots of error states for bug reporting
- [ ] Note any unexpected behaviors or crashes

### Post-Test Report
- [ ] Document all test results (Pass/Fail)
- [ ] Attach relevant logs and screenshots
- [ ] File bug tickets for any failures
- [ ] Update test plan with any new edge cases discovered

---

## Success Criteria

**All tests must PASS with:**
- ✅ No `PERMISSION_DENIED` errors in Firebase logs
- ✅ Login flow completes successfully
- ✅ User profile loads after authentication
- ✅ Children data accessible to mothers
- ✅ Metrics can be added and retrieved
- ✅ Security rules prevent unauthorized access
- ✅ Network errors handled gracefully with Bengali messages

**Critical Blocker**: If TC-LOGIN-01 fails with permission denied, escalate immediately.

---

## Appendix A: Firebase Console Monitoring

### Check Firestore Rules Version
1. Open Firebase Console: https://console.firebase.google.com/project/pustipath
2. Navigate to Firestore Database > Rules
3. Verify latest rules deployed (timestamp: today)

### Monitor Query Logs
1. Navigate to Firestore Database > Usage
2. Filter by error type: `PERMISSION_DENIED`
3. Check for any denied queries during test execution

### Verify User Documents
1. Navigate to Firestore Database > Data
2. Open `users` collection
3. Verify test user documents exist with correct fields:
   - `id` (userId)
   - `phone_number`
   - `full_name`
   - `role`
   - `created_at`
   - `last_login`

---

## Appendix B: Common Error Codes

| Firebase Error Code | Bengali Error Message | Meaning |
|---------------------|----------------------|---------|
| `invalid-credential` | ফোন নম্বর বা পাসওয়ার্ড সঠিক নয় | Wrong phone/password |
| `email-already-in-use` | এই ফোন নম্বরটি ইতিমধ্যে নিবন্ধিত | Phone already registered |
| `network-request-failed` | সংযোগ ব্যর্থ হয়েছে | Network error |
| `permission-denied` | অনুমতি নেই | Firestore security rule denial |
| `user-not-found` | ফোন নম্বর বা পাসওয়ার্ড সঠিক নয় | User doesn't exist |

---

## Test Execution Log

| Test Case | Date | Tester | Result | Notes |
|-----------|------|--------|--------|-------|
| TC-REG-01 |      |        | ⬜ PENDING | |
| TC-REG-02 |      |        | ⬜ PENDING | |
| TC-REG-03 |      |        | ⬜ PENDING | |
| TC-LOGIN-01 |    |        | ⬜ PENDING | **CRITICAL** |
| TC-LOGIN-02 |    |        | ⬜ PENDING | |
| TC-LOGIN-03 |    |        | ⬜ PENDING | |
| TC-LOGIN-04 |    |        | ⬜ PENDING | |
| TC-PROFILE-01 |  |        | ⬜ PENDING | |
| TC-PROFILE-02 |  |        | ⬜ PENDING | |
| TC-PROFILE-03 |  |        | ⬜ PENDING | Security test |
| TC-CHILD-01 |    |        | ⬜ PENDING | |
| TC-CHILD-02 |    |        | ⬜ PENDING | |
| TC-CHILD-03 |    |        | ⬜ PENDING | |
| TC-CHILD-04 |    |        | ⬜ PENDING | |
| TC-SEC-01 |      |        | ⬜ PENDING | Manual test |
| TC-SEC-02 |      |        | ⬜ PENDING | |
| TC-OFFLINE-02 |  |        | ⬜ PENDING | |
| TC-OFFLINE-03 |  |        | ⬜ PENDING | |

**Legend**: ✅ PASS | ❌ FAIL | ⬜ PENDING | ⚠️ BLOCKED
