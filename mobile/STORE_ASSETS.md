# Store Assets & Privacy Manifests

Everything you need to ship Unified Media to the App Store and Google Play.
Regenerate any of the image assets from `assets/branding/` (not committed yet).

## 1. iOS — App Store

### Required images

| Asset | Size | Where |
| --- | --- | --- |
| App icon (master) | 1024×1024 PNG, no alpha | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` |
| Launch image | Any (LaunchScreen.storyboard) | `ios/Runner/Base.lproj/LaunchScreen.storyboard` |
| Screenshots 6.9" | 1290×2796 (iPhone 15 Pro Max) | App Store Connect |
| Screenshots 6.5" | 1242×2688 | App Store Connect |
| Screenshots 5.5" | 1242×2208 | App Store Connect |
| iPad Pro 12.9" | 2048×2732 | App Store Connect |

Generate with `flutter_launcher_icons`:

```yaml
# dev_dependencies
flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: true
  image_path: assets/branding/icon-1024.png
  remove_alpha_ios: true
  min_sdk_android: 21
```

Then `dart run flutter_launcher_icons`.

### Info.plist additions

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Pick photos to create your video template.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Save your rendered videos to Photos.</string>
<key>NSCameraUsageDescription</key>
<string>Take a photo to use in a video template.</string>
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>whatsapp</string>
</array>
```

### Privacy manifest (iOS 17+ required)

Create `ios/Runner/PrivacyInfo.xcprivacy`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSPrivacyTracking</key>
    <false/>
    <key>NSPrivacyTrackingDomains</key>
    <array/>
    <key>NSPrivacyCollectedDataTypes</key>
    <array>
        <dict>
            <key>NSPrivacyCollectedDataType</key>
            <string>NSPrivacyCollectedDataTypeDeviceID</string>
            <key>NSPrivacyCollectedDataTypeLinked</key>
            <false/>
            <key>NSPrivacyCollectedDataTypeTracking</key>
            <false/>
            <key>NSPrivacyCollectedDataTypePurposes</key>
            <array>
                <string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
            </array>
        </dict>
        <dict>
            <key>NSPrivacyCollectedDataType</key>
            <string>NSPrivacyCollectedDataTypeCrashData</string>
            <key>NSPrivacyCollectedDataTypeLinked</key>
            <false/>
            <key>NSPrivacyCollectedDataTypeTracking</key>
            <false/>
            <key>NSPrivacyCollectedDataTypePurposes</key>
            <array>
                <string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
                <string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
            </array>
        </dict>
    </array>
    <key>NSPrivacyAccessedAPITypes</key>
    <array>
        <dict>
            <key>NSPrivacyAccessedAPIType</key>
            <string>NSPrivacyAccessedAPICategoryFileTimestamp</string>
            <key>NSPrivacyAccessedAPITypeReasons</key>
            <array><string>C617.1</string></array>
        </dict>
        <dict>
            <key>NSPrivacyAccessedAPIType</key>
            <string>NSPrivacyAccessedAPICategoryDiskSpace</string>
            <key>NSPrivacyAccessedAPITypeReasons</key>
            <array><string>E174.1</string></array>
        </dict>
        <dict>
            <key>NSPrivacyAccessedAPIType</key>
            <string>NSPrivacyAccessedAPICategorySystemBootTime</string>
            <key>NSPrivacyAccessedAPITypeReasons</key>
            <array><string>35F9.1</string></array>
        </dict>
        <dict>
            <key>NSPrivacyAccessedAPIType</key>
            <string>NSPrivacyAccessedAPICategoryUserDefaults</string>
            <key>NSPrivacyAccessedAPITypeReasons</key>
            <array><string>CA92.1</string></array>
        </dict>
    </array>
</dict>
</plist>
```

Add to `ios/Runner.xcodeproj` under **Runner > Resources > Copy Bundle Resources**.

## 2. Android — Google Play

### Required images

| Asset | Size |
| --- | --- |
| App icon | 512×512 PNG (adaptive foreground 432×432 + solid background) |
| Feature graphic | 1024×500 PNG/JPG |
| Phone screenshots | 1080×1920 minimum |
| 7" tablet screenshots | 1200×1920 |
| 10" tablet screenshots | 1800×2560 |

### AndroidManifest.xml

Add inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"
    android:minSdkVersion="33"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
    android:maxSdkVersion="29"/>

<queries>
    <package android:name="com.whatsapp"/>
    <package android:name="com.whatsapp.w4b"/>
    <intent>
        <action android:name="com.whatsapp.intent.action.ENABLE_STICKER_PACK"/>
    </intent>
</queries>
```

Inside `<application>` add the WhatsApp sticker content provider (the
`whatsapp_stickers_handler` README shows the authoritative snippet; remember
to keep your `applicationId` in sync with the authority).

### Data-safety form (Play Console)

- Collects: *Device or other IDs* (anonymous UUID), *App activity* (content
  views, downloads), *Crash logs*
- Shared with third parties: No
- Encrypted in transit: Yes
- User can request deletion: Yes (contact email in app Settings → About)

## 3. Localized metadata template

| Field | Value |
| --- | --- |
| App name | Unified Media |
| Subtitle | Video templates, media & WhatsApp stickers |
| Promotional text | Create lyrical videos from your photos. Thousands of images, videos, GIFs, and WhatsApp sticker packs — all in one place. |
| Keywords | video templates, lyrical video, whatsapp stickers, status, wishes, festivals |
| Category | Photo & Video (iOS), Video Players & Editors (Android) |
| Age rating | 4+ (iOS), Everyone (Android) |
| Support URL | https://your-domain/support |
| Privacy policy URL | https://your-domain/privacy |

## 4. Release build checklist

- [ ] Flip `APP_ENV=production`, `APP_DEBUG=false` on backend.
- [ ] Set `SENTRY_DSN` for iOS / Android via `--dart-define=SENTRY_DSN=...`.
- [ ] Bump `version:` in `pubspec.yaml`, matching Android `versionCode`.
- [ ] `flutter build ipa --release --dart-define=SENTRY_DSN=...`
- [ ] `flutter build appbundle --release --dart-define=SENTRY_DSN=...`
- [ ] Verify `PrivacyInfo.xcprivacy` is in the built `.ipa`.
- [ ] Smoke test on a real device with airplane-mode toggling.
- [ ] Run the iOS App Store privacy nutrition label through
      `App Store Connect → App Privacy → Get Started`.
