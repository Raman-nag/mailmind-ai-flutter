# Android Release Signing Guide

This guide prepares MailMind AI for release APK generation without committing secrets.

## 1. Generate the Upload Keystore

Run this from the project root when you are ready to create the real signing key:

```powershell
keytool -genkey -v -keystore android/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Use strong, unique passwords when prompted. Store those passwords in a secure password manager.

Do not commit `upload-keystore.jks`. The Android `.gitignore` already excludes `*.jks`, `*.keystore`, and `key.properties`.

## 2. Create `key.properties`

Create this file locally:

```text
android/key.properties
```

Use this template, replacing every placeholder with the real local value:

```properties
storePassword=REPLACE_WITH_KEYSTORE_PASSWORD
keyPassword=REPLACE_WITH_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

`storeFile` is resolved from `android/app/build.gradle.kts`, so `../upload-keystore.jks` points to `android/upload-keystore.jks`.

## 3. Configure Gradle Signing

`android/app/build.gradle.kts` is configured to load release signing values from `android/key.properties`.

Expected local file layout after setup:

```text
android/
  key.properties
  upload-keystore.jks
  app/
    build.gradle.kts
```

When `key.properties` exists, release builds use the `release` signing config. When it does not exist, no release signing secrets are loaded.

## 4. Security Recommendations

- Never commit `android/key.properties`, `android/upload-keystore.jks`, passwords, aliases tied to private keys, or screenshots containing signing values.
- Back up the keystore in at least two secure locations, such as an encrypted drive and a password manager that supports file attachments.
- Limit keystore access to release owners only.
- Use unique passwords that are not reused across other projects or services.
- Record the alias, keystore creation date, and owner in private release notes.
- Rotate credentials if the keystore or passwords are exposed.
- For Google Play distribution, keep the upload key separate from app signing keys managed by Play App Signing.
