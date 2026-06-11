# Camera Permission Manual Testing Guide

This guide provides step-by-step instructions for manually testing camera permission requests on both Android and iOS platforms.

## Prerequisites

- Physical Android device or Android emulator (API level 23+)
- Physical iOS device or iOS simulator (iOS 10.0+)
- Flutter development environment set up
- App built and ready to install

## Test Scenarios

### Scenario 1: First-Time Permission Request (Android)

**Steps:**
1. Install the app on an Android device (fresh install, no previous permissions granted)
2. Launch the app
3. Navigate to the face capture screen (`/face_capture`) or arm capture screen (`/arm_capture`)
4. Tap the capture button to trigger camera access

**Expected Results:**
- ✅ System permission dialog should appear with the message: "Allow pushtipath_app to take pictures and record video?"
- ✅ Dialog should have "Allow" and "Deny" options
- ✅ If "Allow" is tapped, camera should open successfully
- ✅ If "Deny" is tapped, app should show a user-friendly error message

**Verification:**
- Check Android Settings → Apps → pushtipath_app → Permissions
- Camera permission should be listed and show the correct status

---

### Scenario 2: First-Time Permission Request (iOS)

**Steps:**
1. Install the app on an iOS device (fresh install, no previous permissions granted)
2. Launch the app
3. Navigate to the face capture screen or arm capture screen
4. Tap the capture button to trigger camera access

**Expected Results:**
- ✅ System permission dialog should appear with the custom message from Info.plist: "This app needs access to your camera to capture photos of children for malnutrition screening and assessment."
- ✅ Dialog should have "Don't Allow" and "OK" options
- ✅ If "OK" is tapped, camera should open successfully
- ✅ If "Don't Allow" is tapped, app should show a user-friendly error message

**Verification:**
- Check iOS Settings → pushtipath_app → Camera
- Camera permission should be listed and show the correct status

---

### Scenario 3: Permission Previously Denied (Android)

**Steps:**
1. Ensure camera permission was previously denied
2. Launch the app
3. Navigate to camera capture screen
4. Tap the capture button

**Expected Results:**
- ✅ If user selected "Deny" without "Don't ask again": Permission dialog appears again
- ✅ If user selected "Deny" with "Don't ask again": App should detect permission is permanently denied and show a message directing user to Settings
- ✅ App should provide a button/link to open app settings

**Verification:**
- User should be able to grant permission from Settings and return to app
- After granting permission, camera should work without app restart

---

### Scenario 4: Permission Previously Denied (iOS)

**Steps:**
1. Ensure camera permission was previously denied
2. Launch the app
3. Navigate to camera capture screen
4. Tap the capture button

**Expected Results:**
- ✅ iOS does not re-prompt for denied permissions
- ✅ App should detect permission is denied and show a message directing user to Settings
- ✅ App should provide a button to open app settings

**Verification:**
- User should be able to grant permission from Settings
- After granting permission and returning to app, camera should work

---

### Scenario 5: Permission Previously Granted

**Steps:**
1. Ensure camera permission was previously granted
2. Launch the app
3. Navigate to camera capture screen
4. Tap the capture button

**Expected Results:**
- ✅ No permission dialog should appear
- ✅ Camera should open immediately
- ✅ User should be able to capture photos successfully

---

### Scenario 6: Camera Hardware Not Available

**Steps:**
1. Test on a device/emulator without camera hardware (if possible)
2. Or test with camera disabled in device settings
3. Navigate to camera capture screen
4. Tap the capture button

**Expected Results:**
- ✅ App should detect camera is not available
- ✅ App should show appropriate error message
- ✅ App should not crash

---

## Testing Commands

### Run Automated Configuration Tests
```bash
# Run the camera permission configuration tests
flutter test test/permissions/camera_permission_test.dart

# Run with verbose output
flutter test test/permissions/camera_permission_test.dart --verbose
```

### Build and Install for Manual Testing

**Android:**
```bash
# Build debug APK
flutter build apk --debug

# Install on connected device
flutter install

# Or run directly
flutter run
```

**iOS:**
```bash
# Build for iOS device
flutter build ios --debug

# Or run directly on connected device
flutter run

# For simulator
open -a Simulator
flutter run
```

---

## Verification Checklist

### Android Verification
- [ ] AndroidManifest.xml contains `<uses-permission android:name="android.permission.CAMERA"/>`
- [ ] Permission dialog appears on first camera access
- [ ] Permission dialog text is clear and appropriate
- [ ] "Allow" grants camera access successfully
- [ ] "Deny" shows user-friendly error message
- [ ] "Deny" with "Don't ask again" directs user to Settings
- [ ] Camera works after granting permission from Settings
- [ ] No crashes when permission is denied
- [ ] No crashes when camera hardware is unavailable

### iOS Verification
- [ ] Info.plist contains `NSCameraUsageDescription` key
- [ ] Info.plist has meaningful description string
- [ ] Permission dialog appears on first camera access
- [ ] Permission dialog shows custom description from Info.plist
- [ ] "OK" grants camera access successfully
- [ ] "Don't Allow" shows user-friendly error message
- [ ] Denied permission directs user to Settings
- [ ] Camera works after granting permission from Settings
- [ ] No crashes when permission is denied
- [ ] No crashes when camera hardware is unavailable

---

## Common Issues and Troubleshooting

### Issue: Permission dialog doesn't appear
**Possible Causes:**
- Permission already granted/denied in previous install
- Configuration not properly added to manifest/plist
- App not rebuilt after configuration changes

**Solutions:**
- Uninstall app completely and reinstall
- Run `flutter clean` and rebuild
- Verify configuration files are correct

### Issue: Camera doesn't open after granting permission
**Possible Causes:**
- image_picker package not properly initialized
- App needs restart after permission grant
- Camera implementation issue in code

**Solutions:**
- Check image_picker package is in pubspec.yaml
- Run `flutter pub get`
- Restart app after granting permission
- Check for errors in console logs

### Issue: App crashes when accessing camera
**Possible Causes:**
- Missing permission configuration
- Null safety issues in camera handling code
- Platform-specific implementation issues

**Solutions:**
- Verify all configuration steps completed
- Check error logs for specific error messages
- Test on different devices/OS versions

---

## Test Results Template

Use this template to document your test results:

```
Test Date: _______________
Tester: _______________

### Android Testing
Device: _______________
OS Version: _______________

| Scenario | Pass/Fail | Notes |
|----------|-----------|-------|
| First-time permission request | ☐ Pass ☐ Fail | |
| Permission denied | ☐ Pass ☐ Fail | |
| Permission granted | ☐ Pass ☐ Fail | |
| Camera unavailable | ☐ Pass ☐ Fail | |

### iOS Testing
Device: _______________
OS Version: _______________

| Scenario | Pass/Fail | Notes |
|----------|-----------|-------|
| First-time permission request | ☐ Pass ☐ Fail | |
| Permission denied | ☐ Pass ☐ Fail | |
| Permission granted | ☐ Pass ☐ Fail | |
| Camera unavailable | ☐ Pass ☐ Fail | |

### Overall Result
☐ All tests passed
☐ Some tests failed (see notes)
☐ Testing incomplete

Additional Notes:
_________________________________
_________________________________
_________________________________
```

---

## Next Steps After Testing

1. ✅ If all tests pass: Mark task 1.1.3 as complete
2. ❌ If tests fail: Document failures and fix issues before proceeding
3. 📝 Document any platform-specific quirks or issues discovered
4. ➡️ Proceed to task 1.2: Implement camera capture in face_capture_screen.dart

---

## References

- [Flutter image_picker documentation](https://pub.dev/packages/image_picker)
- [Android Camera permissions](https://developer.android.com/training/permissions/requesting)
- [iOS Camera permissions](https://developer.apple.com/documentation/avfoundation/cameras_and_media_capture/requesting_authorization_for_media_capture_on_ios)
