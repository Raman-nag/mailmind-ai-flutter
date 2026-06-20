# APK Release Checklist

Use this checklist before distributing a MailMind AI release APK.

## Build Verification

- Confirm `pubspec.yaml` has the intended `versionName+versionCode`.
- Confirm `android/key.properties` exists only on the release machine.
- Confirm `android/upload-keystore.jks` exists only on the release machine.
- Run `flutter clean` when preparing a final release build.
- Run `flutter pub get`.
- Run `flutter build apk --release`.
- Confirm the APK exists at `build/app/outputs/flutter-apk/app-release.apk`.
- Confirm the APK is release-signed with the upload keystore, not the debug key.

## Installation Verification

- Install the release APK on a physical Android device.
- Confirm the app launches from a fresh install.
- Confirm the app launches after force close and reopen.
- Confirm no debug-only banners, logs, or test endpoints are visible.
- Confirm app permissions appear as expected.

## Login Verification

- Sign in with a valid test account.
- Sign out and sign back in.
- Verify invalid credentials show a clear failure state.
- Verify session persistence after app restart.

## Gmail OAuth Verification

- Start Gmail OAuth from a fresh login.
- Complete account consent successfully.
- Verify OAuth redirect returns to MailMind AI.
- Verify Gmail access state is reflected correctly in the app.
- Revoke access from the Google account and confirm the app handles reconnection cleanly.

## Chat Verification

- Send a normal chat message.
- Confirm the assistant response renders correctly.
- Confirm loading and error states behave correctly.
- Confirm chat history remains usable after navigating away and back.

## Memory Verification

- Create or update a memory through the intended app flow.
- Confirm the memory is available in a later chat.
- Confirm memory state persists after app restart.
- Confirm deleting or changing memory updates future responses correctly.
