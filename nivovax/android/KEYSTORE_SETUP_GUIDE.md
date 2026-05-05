# Play Store Release Keystore Setup Guide

## Step 1: Generate Release Keystore

Run the following command in the `android` directory:

```bash
keytool -genkey -v -keystore release-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias release
```

You will be prompted to enter:
- Keystore password (remember this!)
- Key password (remember this!)
- Your name, organization, etc.

**IMPORTANT:** Store the keystore file and passwords securely. If you lose them, you won't be able to update your app on Play Store.

## Step 2: Create key.properties File

Create a file named `key.properties` in the `android` directory with the following content:

```properties
storePassword=<your_keystore_password>
keyPassword=<your_key_password>
keyAlias=release
storeFile=release-keystore.jks
```

## Step 3: Add key.properties to .gitignore

The `key.properties` file is already in `.gitignore` for security. Never commit this file to version control.

## Step 4: Update build.gradle.kts

The `build.gradle.kts` file has been updated to read from `key.properties` for release builds.

## Step 5: Build Release APK/App Bundle

After setting up the keystore, build the release:

```bash
flutter build appbundle --release
```

This will generate an `.aab` file in `build/app/outputs/bundle/release/` which you can upload to Play Store Console.

## Security Notes

- Never commit the keystore file or key.properties to version control
- Store the keystore file and passwords in a secure location
- Use different passwords for keystore and key
- Keep backups of the keystore file

## Troubleshooting

If you get "keystore file not found" error:
- Make sure `key.properties` is in the `android` directory
- Make sure the `storeFile` path is correct relative to the gradle file
- Make sure the keystore file exists

If you get "wrong password" error:
- Double-check the passwords in key.properties
- Make sure you're using the correct alias
