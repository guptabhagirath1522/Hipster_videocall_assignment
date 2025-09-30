# Hipster Video Call App - Deployment Guide

## Overview
This guide covers the complete setup for signing and deploying the Hipster Video Call Flutter app for both Android and iOS platforms.

## 🤖 Android Deployment

### ✅ Completed Setup

1. **Keystore Creation**: A release keystore has been created at `android/hipster-release-key.keystore`
2. **Signing Configuration**: The app is configured to sign releases with the custom keystore
3. **App Details**:
   - **Package Name**: `com.hipster.videocall.app`
   - **App Name**: `Hipster Video Call`
   - **Version**: 1.0.0 (Build 1)

### 🔑 Keystore Details
- **File**: `android/hipster-release-key.keystore`
- **Alias**: `hipster-key`
- **Store Password**: `hipster123`
- **Key Password**: `hipster123`
- **Validity**: 10,000 days

> ⚠️ **Important**: Keep these credentials secure and backup the keystore file. You'll need them for future app updates.

### 📱 Building Release APK

To build a signed release APK:

```bash
flutter build apk --release
```

The signed APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

### 📦 Building App Bundle (for Google Play Store)

For Google Play Store deployment, build an App Bundle:

```bash
flutter build appbundle --release
```

The signed AAB will be generated at: `build/app/outputs/bundle/release/app-release.aab`

### 🏪 Google Play Store Deployment

1. Create a developer account at [Google Play Console](https://play.google.com/console)
2. Create a new application
3. Upload the signed App Bundle (AAB file)
4. Fill in the required app information, descriptions, and screenshots
5. Set up content rating and privacy policy
6. Submit for review

## 🍎 iOS Deployment

### ✅ Completed Setup

1. **Bundle Identifier**: Updated to `com.hipster.videocall.app`
2. **App Name**: Set to "Hipster Video Call"
3. **Permissions**: Configured for camera, microphone, and network access

### 🔧 Additional iOS Setup Required

To complete iOS deployment, you'll need to:

1. **Apple Developer Account**: Enroll in the Apple Developer Program ($99/year)
2. **Development Team**: Add your team ID to the iOS project
3. **Provisioning Profiles**: Create and configure provisioning profiles
4. **Code Signing**: Set up code signing certificates

### 📱 Building for iOS

Once the Apple Developer setup is complete:

```bash
# For iOS Simulator
flutter build ios --simulator

# For iOS Device
flutter build ios --release

# For App Store
flutter build ipa --release
```

### 🏪 App Store Deployment

1. Use Xcode to upload the IPA to App Store Connect
2. Fill in app information and metadata
3. Submit for App Store review

## 🔧 Configuration Files

### Android Key Properties (`android/key.properties`)
```
storePassword=hipster123
keyPassword=hipster123
keyAlias=hipster-key
storeFile=../hipster-release-key.keystore
```

### Build Configuration
- **Minification**: Currently disabled for faster builds
- **ProGuard**: Configured with rules for Agora SDK and other dependencies
- **Target SDK**: Android 34
- **Min SDK**: Compatible with Agora SDK requirements

## 🛡️ Security Considerations

1. **Never commit keystore files or passwords to version control**
2. **Use environment variables for sensitive data in CI/CD**
3. **Regularly backup your signing keys**
4. **Use strong passwords for production keystores**

## 📋 Pre-Deployment Checklist

### Android
- [ ] Test the signed APK on physical devices
- [ ] Verify all permissions work correctly
- [ ] Test video calling functionality
- [ ] Check app icon and splash screen
- [ ] Validate ProGuard rules don't break functionality

### iOS
- [ ] Set up Apple Developer account
- [ ] Configure development team in Xcode
- [ ] Test on physical iOS devices
- [ ] Verify App Store guidelines compliance
- [ ] Prepare app screenshots and metadata

## 🚀 Next Steps

1. **Testing**: Thoroughly test the signed APK on various Android devices
2. **iOS Setup**: Complete the Apple Developer setup for iOS deployment
3. **Store Listings**: Prepare app descriptions, screenshots, and metadata
4. **Privacy Policy**: Create and host a privacy policy (required for app stores)
5. **Terms of Service**: Prepare terms of service document

## 🆘 Troubleshooting

### Common Android Issues
- **Build failures**: Run `flutter clean` and rebuild
- **Signing errors**: Verify keystore path and credentials
- **Permission issues**: Check AndroidManifest.xml permissions

### Common iOS Issues
- **Code signing errors**: Verify developer account and certificates
- **Provisioning profile issues**: Ensure profiles match bundle identifier
- **Build failures**: Clean build folder in Xcode

## 📞 Support

For deployment issues:
1. Check Flutter documentation: https://docs.flutter.dev/deployment
2. Review platform-specific deployment guides
3. Check console logs for specific error messages

---

**App successfully configured for deployment! 🎉**

The Android app is ready for testing and can be deployed to Google Play Store. iOS setup requires additional Apple Developer configuration.
