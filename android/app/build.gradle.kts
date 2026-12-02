import java.util.Properties
import java.io.FileInputStream

// Release signing credentials, kept out of the repository.
//
// `android/key.properties` is gitignored, as are *.jks and *.keystore — the
// upload key is the one secret that cannot be rotated: lose it or leak it and
// the listing can never be updated again. See android/key.properties.example.
//
// Absent, the release build falls back to debug keys so `flutter run --release`
// still works on a fresh clone. That build is runnable but NOT uploadable, and
// the assertion in signingConfigs below makes the difference loud.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.testflow.ferousco"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications schedules with java.time, which does not
        // exist below API 26. Desugaring back-ports it; without this the app
        // fails to build the moment a notification is scheduled.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.testflow.ferousco"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // Pinned rather than inherited from the Flutter tool. From 31 August
        // 2026 Google Play refuses new apps and updates that target below
        // Android 16 (API 36), and the tool's default tracks whatever SDK the
        // installed Flutter shipped with — which is how an app quietly stops
        // being publishable after an upgrade.
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // The real key when key.properties is present, debug otherwise.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }

            // Shrink and obfuscate. Off by default in the Flutter template, and
            // worth having: it strips unused Java/Kotlin from the plugins and
            // makes the uploaded bundle meaningfully smaller.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
