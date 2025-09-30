# Hipster Video Call App

A Flutter-based video calling application built with Agora SDK, featuring real-time video communication, user management, and offline support.

## 🚀 Features

### Core Features
- **Authentication**: Email/password login with validation and mock API integration
- **Video Calling**: One-to-one and group video calls using Agora SDK
- **User Management**: Fetch and display user list with caching support
- **Offline Support**: Local caching for users list with SQLite
- **Responsive UI**: Modern Material Design 3 interface

### Video Call Features
- ✅ Local and remote video streams
- ✅ Audio/video mute/unmute controls
- ✅ Camera switching (front/back)
- ✅ Call duration tracking
- ✅ Participant management
- ✅ Screen sharing support (placeholder)
- ✅ Network quality indicators

### Technical Features
- **State Management**: Riverpod for clean and efficient state management
- **Navigation**: GoRouter for type-safe navigation
- **API Integration**: ReqRes API for mock authentication and user data
- **Local Storage**: SQLite for caching, Secure Storage for sensitive data
- **Permissions**: Proper camera, microphone, and storage permissions handling

## 📱 Screenshots

*Note: Add screenshots here after building the app*

## 🛠️ Tech Stack

- **Framework**: Flutter 3.9.0+
- **State Management**: Riverpod
- **Video SDK**: Agora RTC Engine
- **Navigation**: GoRouter
- **HTTP Client**: Dio + HTTP
- **Local Database**: SQLite
- **Secure Storage**: Flutter Secure Storage
- **UI**: Material Design 3

## 🏗️ Architecture

The app follows Clean Architecture principles with feature-based organization:

```
lib/
├── core/
│   ├── router/          # App routing configuration
│   ├── theme/           # App theming
│   └── constants/       # App constants
├── features/
│   ├── auth/
│   │   ├── data/        # Auth data sources and repositories
│   │   ├── domain/      # Auth models and interfaces
│   │   └── presentation/ # Auth UI and providers
│   ├── video_call/
│   │   ├── data/        # Video call service and Agora integration
│   │   ├── domain/      # Video call models
│   │   └── presentation/ # Video call UI and providers
│   └── user_list/
│       ├── data/        # User list API and caching
│       ├── domain/      # User list models
│       └── presentation/ # User list UI and providers
└── shared/
    ├── widgets/         # Reusable widgets
    └── services/        # Shared services
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio / VS Code
- Android SDK (for Android builds)
- Xcode (for iOS builds, macOS only)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd hipster_assignment
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Agora SDK** (Optional - Demo credentials included)
   - Get your Agora App ID from [Agora Console](https://console.agora.io/)
   - Replace `demoAppId` in `lib/features/video_call/data/agora_service.dart`
   ```dart
   static const String appId = 'your_agora_app_id_here';
   ```
   
   **For Production (Token Required):**
   - Get App Certificate from Agora Console
   - Set up a token server (see [Agora Token Server Examples](https://github.com/AgoraIO/Tools/tree/master/DynamicKey))
   - Update `_getTokenFromServer` method in `video_call_providers.dart`
   - Enable App Certificate in Agora Console project settings

4. **Run the app**
   ```bash
   # Debug mode
   flutter run

   # Release mode
   flutter run --release
   ```

### Demo Credentials

The app comes with pre-configured demo credentials for testing:

**Option 1 - ReqRes API:**
- Email: `eve.holt@reqres.in`
- Password: `cityslicka`

**Option 2 - Hardcoded:**
- Email: `test@example.com`
- Password: `password`

## 🔧 Configuration

### Android Setup

1. **Minimum SDK**: API level 21 (Android 5.0)
2. **Permissions**: Already configured in `AndroidManifest.xml`
3. **Proguard**: Configured for release builds

### iOS Setup

1. **Minimum iOS Version**: 11.0
2. **Permissions**: Already configured in `Info.plist`
3. **Camera/Microphone**: Usage descriptions included

### Agora SDK Setup

1. **Get App ID**: Sign up at [Agora.io](https://www.agora.io/) and create a project
2. **Replace App ID**: Update the `appId` in `AgoraService`
3. **Optional Token**: For production, implement token authentication

## 📦 Building for Production

### Android APK

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS IPA

```bash
# Build for iOS
flutter build ios --release

# Archive for App Store (in Xcode)
# Open ios/Runner.xcworkspace in Xcode and archive
```

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Manual Testing Checklist

- [ ] Login with valid credentials
- [ ] Login with invalid credentials (should show error)
- [ ] Navigate to user list
- [ ] Scroll through user list
- [ ] Test offline mode (turn off internet)
- [ ] Start video call
- [ ] Test video/audio controls
- [ ] Test camera switching
- [ ] End video call
- [ ] Test app backgrounding/foregrounding
- [ ] Test permissions handling

## 🚀 CI/CD Pipeline

### GitHub Actions Setup

Create `.github/workflows/flutter.yml`:

```yaml
name: Flutter CI/CD

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.9.0'
    - run: flutter pub get
    - run: flutter test
    - run: flutter analyze

  build-android:
    needs: test
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.9.0'
    - run: flutter pub get
    - run: flutter build apk --release
    - uses: actions/upload-artifact@v3
      with:
        name: android-apk
        path: build/app/outputs/flutter-apk/app-release.apk

  build-ios:
    needs: test
    runs-on: macos-latest
    steps:
    - uses: actions/checkout@v3
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.9.0'
    - run: flutter pub get
    - run: flutter build ios --release --no-codesign
```

## 🐛 Troubleshooting

### Common Issues

1. **Agora SDK Issues**
   - Ensure camera/microphone permissions are granted
   - Check network connectivity
   - Verify App ID is correct

2. **Build Issues**
   - Run `flutter clean && flutter pub get`
   - Check minimum SDK versions
   - Ensure all dependencies are compatible

3. **Authentication Issues**
   - Check internet connectivity
   - Verify ReqRes API is accessible
   - Use fallback hardcoded credentials

4. **SQLite Issues**
   - Clear app data if database schema changes
   - Check file permissions on device

### Performance Optimization

1. **Video Quality**: Adjust video quality settings in `VideoCallConfig`
2. **Memory Usage**: Monitor participant count and clean up resources
3. **Network Usage**: Implement adaptive bitrate based on connection

## 📝 API Documentation

### Authentication API (ReqRes)

```
POST https://reqres.in/api/login
Content-Type: application/json

{
  "email": "eve.holt@reqres.in",
  "password": "cityslicka"
}
```

### Users API (ReqRes)

```
GET https://reqres.in/api/users?page=1
```

## 🔒 Security Considerations

1. **Tokens**: Store authentication tokens securely using Flutter Secure Storage
2. **Permissions**: Request permissions at runtime, not on app start
3. **API Keys**: Never commit API keys to version control
4. **Obfuscation**: Enable code obfuscation for release builds

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support and questions:
- Create an issue in the repository
- Email: [your-email@example.com]

## 🙏 Acknowledgments

- [Agora.io](https://www.agora.io/) for the video calling SDK
- [ReqRes](https://reqres.in/) for the mock API
- [Flutter](https://flutter.dev/) team for the amazing framework
- [Riverpod](https://riverpod.dev/) for state management

---

**Note**: This is a demo application created for evaluation purposes. For production use, ensure proper security measures, error handling, and testing are implemented.