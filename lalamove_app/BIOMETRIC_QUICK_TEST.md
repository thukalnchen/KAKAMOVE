# 🧪 Biometric Authentication - Quick Test Guide

## Test Account
- **Email**: test123@gmail.com
- **Password**: *(your password)*

## ✅ Quick Test Steps

### Test 1: Enable Biometric (First Time)
1. Launch app
2. Login with email/password
3. **Expected**: Dialog appears asking to enable biometric
4. Tap "Yes/Enable"
5. Enter password to confirm
6. **Expected**: ✅ Success toast message

### Test 2: Biometric Login
1. Logout from app
2. Return to login screen
3. **Expected**: 👆 Biometric button visible
4. Tap biometric button
5. **Expected**: System biometric prompt appears
6. Authenticate with Face ID/Fingerprint
7. **Expected**: ✅ Automatic login to home screen

### Test 3: Profile Settings
1. Navigate to Profile screen (bottom navigation)
2. Scroll to "Xác thực sinh trắc học" section
3. **Expected**: Switch shows current status
4. Toggle switch OFF
5. **Expected**: Biometric disabled
6. Toggle switch ON
7. Enter password when prompted
8. **Expected**: Biometric re-enabled

### Test 4: Biometric Failure Handling
1. Tap biometric login button
2. Cancel the biometric prompt
3. **Expected**: Returns to login screen, no crash
4. Can still login with password

## 📱 Device Requirements

### To Test Biometric:
- **iOS**: iPhone with Face ID or Touch ID enabled
- **Android**: Device with fingerprint sensor or face unlock

### Check if Device Supports Biometric:
```dart
// This is already implemented in the app
final supported = await authProvider.isBiometricSupported();
print('Biometric supported: $supported');
```

## 🔍 Debugging

### Check Logs:
Look for these console messages:
- `✅ Biometric authentication enabled`
- `🔐 Biometric login attempt...`
- `✅ Login successful!`
- `❌ Biometric authentication failed`

### Common Issues:

**Issue**: "Device not supported"
- **Cause**: Device has no biometric hardware
- **Solution**: Test on physical device with biometric

**Issue**: "Biometric authentication failed"
- **Cause**: No biometric credentials enrolled
- **Solution**: Go to device Settings → Add Face ID/Fingerprint

**Issue**: App crashes on profile screen
- **Cause**: TextEditingController disposal (already fixed)
- **Solution**: Already resolved in latest code

## 🎯 Expected Behavior

### ✅ Correct Behavior:
- Biometric prompt appears when tapping button
- Login succeeds after biometric authentication
- Biometric can be enabled/disabled from settings
- App doesn't crash during navigation
- Password login always works as fallback

### ❌ Incorrect Behavior (Report if Seen):
- App crashes when enabling biometric
- Biometric button doesn't appear after enabling
- TextEditingController errors in console
- State management errors ("_dependents.isEmpty")

## 📊 Test Results Template

```
Test Date: ___________
Device: ___________
OS Version: ___________

[ ] Test 1: Enable Biometric - PASS / FAIL
[ ] Test 2: Biometric Login - PASS / FAIL
[ ] Test 3: Profile Settings - PASS / FAIL
[ ] Test 4: Failure Handling - PASS / FAIL

Notes:
______________________________
______________________________
```

## 🚀 Performance Notes

- Biometric authentication typically takes 0.5-2 seconds
- First-time setup requires password entry
- Credentials stored securely on device
- No network calls during biometric authentication

---

**Quick Start**: Login → Enable Biometric → Logout → Test Biometric Login ✅
