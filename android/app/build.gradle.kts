import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// RELEASE SIGNING
//
// The Play Store build is signed with the shop owner's upload key, kept OUT of
// git in android/key.properties:
//
//     storePassword=…
//     keyPassword=…
//     keyAlias=upload
//     storeFile=/absolute/path/to/upload-keystore.jks
//
// Without that file a release build falls back to the debug key, so
// `flutter run --release` still works on a desk — but the Play Console will
// refuse that APK, which is the point. See docs/PLAY_STORE.md.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.frenchmobiles.fm_shop"
    // flutter_local_notifications 23 (the reminders) is built against
    // Android 37 and needs the app built against it too. compileSdk only
    // decides which APIs the code may call; which phones can install the app
    // is minSdk, and how it behaves on them is targetSdk, both unchanged.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (the phone's reminders) needs newer
        // Java date APIs on older Androids.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // The Play Store identity of the app. It can never change after the
        // first upload, so decide it before then (see docs/PLAY_STORE.md).
        applicationId = "com.frenchmobiles.fm_shop"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        // The try-out app for hot reload on the owner's phone (2026-12-19): an
        // app of its own beside the real one, never over it. Its name and its
        // google-services.json are in src/debug.
        debug {
            applicationIdSuffix = ".test"
        }
        release {
            // Flutter's own shrinker rules, plus the app's (proguard-rules.pro).
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
