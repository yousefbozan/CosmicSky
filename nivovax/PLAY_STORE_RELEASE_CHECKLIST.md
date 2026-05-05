# Play Store Release Checklist

## ✅ Technical Requirements (Completed)

### 1. Android Configuration
- ✅ targetSdk = 34 (Play Store minimum requirement)
- ✅ minSdk = 21
- ✅ 64-bit architecture support (arm64-v8a, armeabi-v7a)
- ✅ ProGuard/R8 enabled for release builds
- ✅ Resource shrinking enabled

### 2. Permissions
- ✅ INTERNET permission for Firebase and API calls
- ✅ Location permissions with proper SDK version handling
- ✅ Camera permission for image picker
- ✅ Storage permissions with proper SDK version handling
- ✅ All permissions properly documented in AndroidManifest.xml

### 3. Security
- ✅ usesCleartextTraffic = false
- ✅ allowBackup with backup rules
- ✅ Network security configured

### 4. Signing
- ✅ Release signing configuration added to build.gradle.kts
- ✅ Keystore setup guide created (KEYSTORE_SETUP_GUIDE.md)
- ⚠️ **ACTION REQUIRED**: Generate release keystore and create key.properties file

## 📋 Play Store Console Requirements (Action Required)

### 1. Store Listing
- [ ] App name: Nivovax
- [ ] Short description (80 chars max)
- [ ] Full description (4000 chars max)
- [ ] App icon (512x512 PNG)
- [ ] Feature graphic (1024x500 JPG/PNG)
- [ ] Screenshots (at least 2, phone and tablet)
- [ ] Promotional video (optional)

### 2. Content Rating
- [ ] Complete content rating questionnaire
- [ ] App category: Books & Reference
- [ ] Target audience: General audience
- [ ] No violence, sexual content, or strong language

### 3. Privacy Policy
- ✅ Privacy policy HTML created (PRIVACY_POLICY.html)
- ⚠️ **ACTION REQUIRED**: Host privacy policy on a website and provide URL
- [ ] Add privacy policy URL in Play Store Console

### 4. Data Safety
- [ ] Complete data safety section
- [ ] Declare data collection practices
- [ ] Declare data sharing practices
- [ ] Declare security practices
- [ ] Declare data deletion practices

### 5. App Access
- [ ] Select app access: Public
- [ ] Select countries/regions for distribution
- [ ] Set pricing: Free

### 6. Release Management
- [ ] Create internal testing track
- [ ] Upload signed App Bundle (.aab)
- [ ] Test on at least one device
- [ ] Create closed testing track (optional)
- [ ] Create open testing track (optional)
- [ ] Schedule production release

## 🔧 Pre-Release Actions (Manual)

### 1. Generate Release Keystore
```bash
cd android
keytool -genkey -v -keystore release-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias release
```

### 2. Create key.properties File
Create `android/key.properties` with:
```properties
storePassword=<your_keystore_password>
keyPassword=<your_key_password>
keyAlias=release
storeFile=release-keystore.jks
```

### 3. Build Release App Bundle
```bash
flutter build appbundle --release
```

### 4. Test Release Build
```bash
flutter install --release
```

### 5. Verify App Functionality
- [ ] Test on physical Android device
- [ ] Test authentication flow
- [ ] Test all major features
- [ ] Test Firebase services
- [ ] Test image upload
- [ ] Test location services
- [ ] Check for crashes

## 📊 Analytics & Crash Reporting

### Firebase Integration
- ✅ Firebase Analytics integrated (pubspec.yaml)
- ✅ Firebase Authentication integrated
- ✅ Cloud Firestore integrated
- ✅ Firebase Storage integrated

### Optional Enhancements
- [ ] Add Firebase Crashlytics for crash reporting
- [ ] Add Firebase Performance Monitoring
- [ ] Set up custom analytics events

## 🎨 App Assets Required

### Store Listing Assets
- [ ] High-res app icon (512x512)
- [ ] Feature graphic (1024x500)
- [ ] Phone screenshots (at least 2)
- [ ] Tablet screenshots (optional)

### In-App Assets
- ✅ App launcher icons generated (flutter_launcher_icons)
- [ ] Splash screen (if needed)
- [ ] Adaptive icons

## 📝 Content Rating Information

### App Category
- Primary: Books & Reference
- Secondary: Education

### Content Rating
- Violence: None
- Sexual Content: None
- Strong Language: None
- Gambling: None
- Drugs: None
- Alcohol/Tobacco: None

### Target Audience
- General audience
- No special content warnings needed

## 🔒 Security Checklist

- ✅ SSL/TLS enabled (usesCleartextTraffic = false)
- ✅ Firebase security rules configured
- ✅ Proper authentication implementation
- ✅ Input validation
- ✅ No hardcoded sensitive data
- ⚠️ **ACTION REQUIRED**: Review Firebase security rules before release

## 📦 App Size Optimization

- ✅ Code shrinking enabled (ProGuard/R8)
- ✅ Resource shrinking enabled
- ✅ App bundle format (smaller than APK)
- ⚠️ **ACTION REQUIRED**: Review and optimize image assets
- ⚠️ **ACTION REQUIRED**: Remove unused dependencies

## 🧪 Testing Checklist

### Functional Testing
- [ ] User registration/login
- [ ] Book browsing and search
- [ ] Adding books to library
- [ ] Reading books
- [ ] Profile management
- [ ] Image upload
- [ ] Location features
- [ ] Social features (comments, likes)

### Compatibility Testing
- [ ] Test on Android 8.0+ (minSdk 21)
- [ ] Test on Android 13+ (targetSdk 34)
- [ ] Test on different screen sizes
- [ ] Test on tablets
- [ ] Test on different device manufacturers

### Performance Testing
- [ ] App launch time < 3 seconds
- [ ] Smooth scrolling
- [ ] No memory leaks
- [ ] Battery usage acceptable

## 🚀 Post-Release Actions

- [ ] Monitor crash reports
- [ ] Monitor user feedback
- [ ] Monitor performance metrics
- [ ] Respond to reviews
- [ ] Plan future updates

## 📞 Contact Information for Play Store

Provide in Play Store Console:
- Developer name
- Developer email (for support)
- Developer website (optional)
- Privacy policy URL (required)
- Physical address (if selling apps)

## ⚠️ Critical Reminders

1. **NEVER** commit keystore or key.properties to version control
2. **ALWAYS** test release build before publishing
3. **ALWAYS** keep backups of keystore file
4. **NEVER** lose keystore passwords - you won't be able to update the app
5. **ALWAYS** review Firebase security rules
6. **ALWAYS** test on physical devices before release

## 📅 Release Timeline

1. **Day 1**: Complete all technical requirements
2. **Day 2**: Generate keystore and build release bundle
3. **Day 3**: Test release build thoroughly
4. **Day 4**: Create store listing and upload to Play Store
5. **Day 5-7**: Internal testing
6. **Day 8-14**: Closed testing (optional)
7. **Day 15**: Production release

## 🔄 Version Management

Current version: 1.0.0 (versionCode: 1)

Future updates:
- Increment versionCode for each release
- Update versionName according to semantic versioning
- Document changes in release notes
