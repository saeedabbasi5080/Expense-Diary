import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load signing credentials from key.properties (not committed to git).
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

android {
    namespace = "com.kharjam.kharjam"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.kharjam.kharjam"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = rootProject.file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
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

// Also produce kharjam-<version>.apk next to the default Flutter output.
// Only the filename changes — package name, signing key, and versionCode stay the same.
tasks.register("renameReleaseApk") {
    doLast {
        val versionName = android.defaultConfig.versionName ?: "release"
        val candidates = listOf(
            rootProject.file("../build/app/outputs/flutter-apk/app-release.apk"),
            layout.buildDirectory.file("outputs/flutter-apk/app-release.apk").get().asFile,
            layout.buildDirectory.file("outputs/apk/release/app-release.apk").get().asFile,
        )
        val src = candidates.firstOrNull { it.exists() }
            ?: throw GradleException(
                "Release APK not found. Tried:\n${candidates.joinToString("\n") { it.path }}",
            )
        val dest = File(src.parentFile, "kharjam-$versionName.apk")
        src.copyTo(dest, overwrite = true)
        println("Release APK copy: ${dest.absolutePath}")
    }
}

tasks.matching { it.name == "assembleRelease" }.configureEach {
    finalizedBy("renameReleaseApk")
}
