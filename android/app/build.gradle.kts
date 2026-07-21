plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.coffee_membership"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // 🚀 DIPERBAIKI: Menggunakan setIsCoreLibraryDesugaringEnabled(true) 
        // Ini adalah sintaksis alternatif paling aman di Kotlin DSL jika properti langsungnya tidak terbaca
        isCoreLibraryDesugaringEnabled = true
        
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // 🚀 DIPERBAIKI: Mengikuti saran Gradle terbaru, memindahkan jvmTarget ke dalam blok kotlin.compilerOptions
    kotlin {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    defaultConfig {
        // Sesuaikan dengan applicationId milikmu
        applicationId = "com.example.coffee_membership" 
        
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        
        // Hapus .toInteger(), gunakan langsung seperti ini:
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
