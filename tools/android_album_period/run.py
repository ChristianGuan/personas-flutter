#!/usr/bin/env python3
"""Compile emulator-only synthetic date tests in an independent package.
No personal photos are used, and the Halladin package is never replaced.
"""
import argparse
import os
from pathlib import Path
import shutil
import subprocess

root = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser()
parser.add_argument('--device', help='Explicit emulator serial, e.g. emulator-5554')
args = parser.parse_args()
work = root / '.tooling' / 'album-period-native'
app = work / 'app'
(app / 'src/main/java/co/local/personas/data').mkdir(parents=True, exist_ok=True)
(app / 'src/androidTest/java/co/local/personas/flutter').mkdir(parents=True, exist_ok=True)
shutil.copy(root / 'app/src/main/java/co/local/personas/data/Albums.kt', app / 'src/main/java/co/local/personas/data/Albums.kt')
shutil.copy(root / 'flutter_app/android/app/src/androidTest/kotlin/co/local/personas/flutter/AlbumPeriodTest.kt', app / 'src/androidTest/java/co/local/personas/flutter/AlbumPeriodTest.kt')
(work / 'settings.gradle.kts').write_text('pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }\ndependencyResolutionManagement { repositories { google(); mavenCentral() } }\nrootProject.name="AlbumPeriodQA"\ninclude(":app")\n')
(work / 'build.gradle.kts').write_text('plugins { id("com.android.application") version "8.13.2" apply false; id("org.jetbrains.kotlin.android") version "2.2.20" apply false }\n')
(app / 'build.gradle.kts').write_text('''plugins { id("com.android.application"); id("org.jetbrains.kotlin.android") }
android {
 namespace = "co.local.personas.qa.period"
 compileSdk = 36
 defaultConfig { applicationId = "co.local.personas.qa.period"; minSdk = 29; targetSdk = 36; testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner" }
 compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
}
kotlin { compilerOptions { jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17) } }
dependencies {
 implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
 androidTestImplementation("androidx.test:runner:1.6.2")
 androidTestImplementation("androidx.test.ext:junit:1.2.1")
}
''')
(work / 'gradle.properties').write_text('android.useAndroidX=true\norg.gradle.jvmargs=-Xmx2g\n')
(app / 'src/main/AndroidManifest.xml').write_text('<manifest xmlns:android="http://schemas.android.com/apk/res/android"><application android:label="Synthetic Album QA" android:allowBackup="false"/></manifest>')
sdk = Path(os.environ.get('ANDROID_HOME', str(Path.home() / 'Library/Android/sdk')))
(work / 'local.properties').write_text(f'sdk.dir={sdk}\n')
subprocess.run([str(root / 'flutter_app/android/gradlew'), '-p', str(work), ':app:assembleDebug', ':app:assembleDebugAndroidTest', '--console=plain'], check=True)
if args.device:
 if not args.device.startswith('emulator-'):
  raise SystemExit('Only an explicitly selected emulator is supported')
 adb = [str(sdk / 'platform-tools/adb'), '-s', args.device]
 for apk in [app / 'build/outputs/apk/debug/app-debug.apk', app / 'build/outputs/apk/androidTest/debug/app-debug-androidTest.apk']:
  subprocess.run([*adb, 'install', '-r', '-t', str(apk)], check=True)
 result = subprocess.run([*adb, 'shell', 'am', 'instrument', '-w', '-e', 'class', 'co.local.personas.flutter.AlbumPeriodTest', 'co.local.personas.qa.period.test/androidx.test.runner.AndroidJUnitRunner'], capture_output=True, text=True, timeout=120)
 output = result.stdout + result.stderr
 print(output)
 (work / 'instrumentation.txt').write_text(output)
 if result.returncode != 0 or 'OK (2 tests)' not in output or 'FAILURES' in output:
  raise SystemExit('Native date instrumentation failed or was skipped')
