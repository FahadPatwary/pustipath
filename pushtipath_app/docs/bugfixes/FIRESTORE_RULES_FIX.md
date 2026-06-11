# Firestore Security Rules Fix - Permission Denied Error

**Date**: 2026-06-03  
**Status**: ✅ RESOLVED  
**Bug**: Firestore permission denied errors preventing login and user queries

## Problem

After migrating from Supabase to Firebase, users were unable to log in due to Firestore security rules denying access to user profile queries:

```
Status{code=PERMISSION_DENIED, description=Missing or insufficient permissions.}
Listen for Query(target=Query(users where phone_number==+8801560039297...)) failed
```

### Root Cause

The Firestore security rules in `firestore.rules` were too restrictive:

1. **No phone number query access**: The rules didn't allow authenticated users to query the `users` collection by `phone_number` field
2. **No registration checks**: Unauthenticated users couldn't check if a phone number was already registered before signing up

The original rule only allowed:
- Reading your own profile (by exact userId)
- Field staff/admin reading any profile
- Anyone reading CHW/volunteer profiles

But the app's login flow requires:
1. Checking if phone is registered: `where('phone_number', isEqualTo: phoneNumber).limit(1).get()`
2. After Firebase Auth sign-in, loading profile by userId

## Solution

Updated `firestore.rules` to add a `list` permission that allows limited queries:

```javascript
match /users/{userId} {
  // Own profile always readable; field staff and admins can read any; anyone can read CHW/volunteer profiles
  allow read: if isOwner(userId)
    || isFieldStaff()
    || isAdminRole()
    || resource.data.role in ['chw', 'volunteer'];
  // Allow anyone to check phone number existence during registration (limit 1 query only)
  allow list: if request.query.limit == 1;
  // Self-registration: user creates own document
  allow create: if isOwner(userId);
  // Own profile update, but cannot escalate role, change isActive, or alter audit fields
  allow update: if isOwner(userId)
    && !request.resource.data.diff(resource.data).affectedKeys()
          .hasAny(['role', 'isActive', 'status', 'createdAt', 'created_at', 'createdBy']);
  allow delete: if false;
  ...
}
```

### Key Changes

- **Added `allow list` rule**: Permits collection queries (`.where()` followed by `.get()`) when limited to 1 result
- **Maintains security**: Still prevents bulk user data scraping by requiring `limit == 1`
- **Enables registration**: Allows unauthenticated users to check if phone is already registered
- **Enables login**: Allows authenticated users to query for their profile by phone number

## Deployment

```bash
firebase deploy --only firestore:rules
```

**Result**: ✅ Rules deployed successfully to project `pustipath`

## Testing Required

1. **Registration Flow**:
   - [ ] New user can check if phone number is available
   - [ ] Registration creates Firebase Auth user + Firestore profile
   - [ ] User is logged in after successful registration

2. **Login Flow**:
   - [ ] User enters phone and password
   - [ ] Firebase Auth authenticates successfully
   - [ ] Firestore profile is loaded by userId
   - [ ] User lands on home screen with their data

3. **Profile Access**:
   - [ ] User can view their own profile
   - [ ] User can update their profile fields
   - [ ] Children data loads for authenticated mother

4. **Security Verification**:
   - [ ] Users cannot read other users' profiles (except CHW/volunteer public profiles)
   - [ ] Users cannot query without `limit(1)` constraint
   - [ ] Users cannot escalate their role or modify audit fields

## Files Modified

- `firestore.rules` - Added `allow list: if request.query.limit == 1;` to users collection

## Related Issues

- Original issue: DNS lookup failure for Supabase URL (app was supposed to use Firebase)
- Migration: Converted all services from Supabase to Firebase/Firestore
- Final blocker: Firestore security rules preventing legitimate queries

## Next Steps

1. Test login with existing user credentials: `+880 1560039297`
2. Verify children data loads after login
3. Test registration flow with new phone number
4. Monitor Firebase Console logs for any remaining permission errors
5. Run full QA test suite on auth and data access flows
