import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Diisi oleh .github/workflows/apk.yml. Tanpa kunci, APK memakai kunci debug.
val berkasKunci: String? = System.getenv("KUNCI_APK_BERKAS")

// Dari `--dart-define=VERSI_DEV=true`. Flutter mengirimnya dalam base64, dipisah koma.
val versiDev = (project.findProperty("dart-defines") as String?).orEmpty()
    .split(",")
    .any { String(Base64.getDecoder().decode(it)) == "VERSI_DEV=true" }

android {
    namespace = "io.github.anandaardane.belajar_nahwu_sharaf"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.anandaardane.belajar_nahwu_sharaf"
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
        manifestPlaceholders["namaAplikasi"] = if (versiDev) "Nahwu Dev" else "Belajar Nahwu Sharaf"
        // Id sendiri, supaya terpasang di samping versi biasa dan kemajuannya terpisah.
        if (versiDev) applicationIdSuffix = ".dev"
    }

    signingConfigs {
        if (berkasKunci != null) {
            create("rilis") {
                storeFile = file(berkasKunci)
                storeType = "PKCS12"
                storePassword = System.getenv("KUNCI_APK_SANDI")
                keyAlias = "aplikasi"
                keyPassword = System.getenv("KUNCI_APK_SANDI")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (berkasKunci != null) "rilis" else "debug")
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
