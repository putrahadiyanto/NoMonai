import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val signingFile = rootProject.file("key.properties")
val personalKey = Properties().apply {
    if (signingFile.isFile) signingFile.inputStream().use { load(it) }
}

android {
    namespace = "com.nomonai.nomonai"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.nomonai.nomonai"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (signingFile.isFile) {
            create("personal") {
                storeFile = rootProject.file(personalKey.getProperty("storeFile"))
                storePassword = personalKey.getProperty("storePassword")
                keyAlias = personalKey.getProperty("keyAlias")
                keyPassword = personalKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Unsigned verification builds are safe to produce on a fresh checkout.
            signingConfig = signingConfigs.findByName("personal")
        }
    }

    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "NoMonai Dev")
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "NoMonai")
        }
    }
}

// Only production releases may use the personal application ID and key.
androidComponents {
    beforeVariants { variant ->
        val isProd = variant.productFlavors.any { it.second == "prod" }
        variant.enable = isProd == (variant.buildType == "release")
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
