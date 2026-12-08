#!/usr/bin/env python3
"""Applies Masbahati native settings to the files created by `flutter create`.

Android: applicationId, minSdk 21 (Android 5+), targetSdk 35, release signing via
         android/key.properties (never committed), R8 + ProGuard rules.
iOS:     deployment target 12.0, display name, bundle id, orientations.
Idempotent: running it twice changes nothing.
"""
import os, re, plistlib, glob, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def p(*a): return os.path.join(ROOT, *a)
def read(f): return open(f, encoding="utf-8").read()
def write(f, s): open(f, "w", encoding="utf-8").write(s)

APP_ID = "com.gumah.masbaha"
MIN_SDK, TARGET_SDK = 21, 35

# ---------------- Android ----------------
def patch_gradle():
    kts = os.path.exists(p("android/app/build.gradle.kts"))
    f = p("android/app/build.gradle.kts" if kts else "android/app/build.gradle")
    s = read(f)
    if "MASBAHATI-CONFIGURED" in s:
        print("android gradle already configured"); return

    s = re.sub(r'applicationId\s*=?\s*"[^"]+"',
               ('applicationId = "%s"' if kts else 'applicationId "%s"') % APP_ID, s)
    s = re.sub(r'^\s*minSdk(Version)?\b.*$',
               ("        minSdk = %d" if kts else "        minSdkVersion %d") % MIN_SDK, s, flags=re.M)
    s = re.sub(r'^\s*targetSdk(Version)?\b.*$',
               ("        targetSdk = %d" if kts else "        targetSdkVersion %d") % TARGET_SDK, s, flags=re.M)

    # NOTE: no ndk.abiFilters here - it conflicts with `--split-per-abi`
    # (AGP "Conflicting configuration"). ABIs are chosen with
    # `--target-platform android-arm,android-arm64` in the build commands.
    ndk = '        // MASBAHATI-CONFIGURED\n'
    s = re.sub(r'(defaultConfig\s*\{\n)', r'\1' + ndk.replace('\\', '\\\\'), s, count=1)

    if kts:
        header = ('import java.util.Properties\n\n'
                  'val keystoreProperties = Properties()\n'
                  'val keystorePropertiesFile = rootProject.file("key.properties")\n'
                  'if (keystorePropertiesFile.exists()) {\n'
                  '    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }\n}\n\n')
        signing = ('    signingConfigs {\n'
                   '        create("release") {\n'
                   '            if (keystorePropertiesFile.exists()) {\n'
                   '                keyAlias = keystoreProperties["keyAlias"] as String\n'
                   '                keyPassword = keystoreProperties["keyPassword"] as String\n'
                   '                storeFile = file(keystoreProperties["storeFile"] as String)\n'
                   '                storePassword = keystoreProperties["storePassword"] as String\n'
                   '            }\n        }\n    }\n\n')
        s = re.sub(r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
                   'signingConfig = if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")', s)
        s = re.sub(r'(buildTypes\s*\{\s*\n\s*release\s*\{\n)',
                   r'\1            isMinifyEnabled = true\n            isShrinkResources = true\n'
                   r'            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")\n', s, count=1)
    else:
        header = ('def keystoreProperties = new Properties()\n'
                  'def keystorePropertiesFile = rootProject.file("key.properties")\n'
                  'if (keystorePropertiesFile.exists()) {\n'
                  '    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n}\n\n')
        signing = ('    signingConfigs {\n'
                   '        release {\n'
                   '            if (keystorePropertiesFile.exists()) {\n'
                   '                keyAlias keystoreProperties["keyAlias"]\n'
                   '                keyPassword keystoreProperties["keyPassword"]\n'
                   '                storeFile file(keystoreProperties["storeFile"])\n'
                   '                storePassword keystoreProperties["storePassword"]\n'
                   '            }\n        }\n    }\n\n')
        s = re.sub(r'signingConfig\s+signingConfigs\.debug',
                   'signingConfig keystorePropertiesFile.exists() ? signingConfigs.release : signingConfigs.debug', s)
        s = re.sub(r'(buildTypes\s*\{\s*\n\s*release\s*\{\n)',
                   r"\1            minifyEnabled true\n            shrinkResources true\n"
                   r"            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'\n", s, count=1)

    s = re.sub(r'(\nandroid\s*\{\n)', lambda m: m.group(1) + signing, s, count=1)
    # imports must be first in .kts; plugins{} block stays valid after it
    s = header + s if kts else s.replace("android {", header + "android {", 1)
    write(f, s)
    print("patched", os.path.basename(f))

def write_proguard():
    write(p("android/app/proguard-rules.pro"),
          "# Flutter + sqflite are handled by the default rules.\n"
          "-keep class io.flutter.** { *; }\n"
          "-keep class com.tekartik.sqflite.** { *; }\n"
          "-dontwarn com.google.android.play.core.**\n")

def patch_manifest():
    f = p("android/app/src/main/AndroidManifest.xml")
    s = read(f)
    s = re.sub(r'android:label="[^"]*"', 'android:label="مِسبحتي"', s, count=1)
    if "android.permission.VIBRATE" not in s:
        s = s.replace("<application", '<uses-permission android:name="android.permission.VIBRATE"/>\n    <application', 1)
    if "android:screenOrientation" not in s:
        s = s.replace("<activity", '<activity android:screenOrientation="portrait"', 1)
    write(f, s)
    print("patched AndroidManifest.xml")

# ---------------- iOS ----------------
def patch_ios():
    f = p("ios/Runner/Info.plist")
    with open(f, "rb") as fh:
        d = plistlib.load(fh)
    d["CFBundleDisplayName"] = "مِسبحتي"
    d["CFBundleName"] = "Masbahati"
    d["CFBundleLocalizations"] = ["ar", "en"]
    d["CFBundleDevelopmentRegion"] = "en"
    d["ITSAppUsesNonExemptEncryption"] = False
    d["UISupportedInterfaceOrientations"] = ["UIInterfaceOrientationPortrait"]
    d["UISupportedInterfaceOrientations~ipad"] = [
        "UIInterfaceOrientationPortrait", "UIInterfaceOrientationPortraitUpsideDown",
        "UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"]
    with open(f, "wb") as fh:
        plistlib.dump(d, fh)
    pbx = p("ios/Runner.xcodeproj/project.pbxproj")
    if os.path.exists(pbx):
        s = read(pbx)
        s = re.sub(r'IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;', 'IPHONEOS_DEPLOYMENT_TARGET = 12.0;', s)
        s = re.sub(r'PRODUCT_BUNDLE_IDENTIFIER = com\.gumah\.masbaha;', 'PRODUCT_BUNDLE_IDENTIFIER = com.gumah.masbaha;', s)
        write(pbx, s)
    pod = p("ios/Podfile")
    if os.path.exists(pod):
        s = read(pod)
        if re.search(r"^#?\s*platform :ios", s, flags=re.M):
            s = re.sub(r"^#?\s*platform :ios.*$", "platform :ios, '12.0'", s, count=1, flags=re.M)
        else:
            s = "platform :ios, '12.0'\n" + s
        write(pod, s)
    print("patched iOS")

if __name__ == "__main__":
    if not os.path.isdir(p("android")) or not os.path.isdir(p("ios")):
        sys.exit("android/ or ios/ missing - run tool/bootstrap.sh first")
    patch_gradle(); write_proguard(); patch_manifest(); patch_ios()
