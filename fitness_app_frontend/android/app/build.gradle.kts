plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")

     // Firebase
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.fitness_app"

    // Required for the latest Health Connect APIs
    compileSdk = 36

    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.fitness_app"

        // Health package requires Android 8.0+
        minSdk = 26

        targetSdk = 36

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

   compileOptions {
    sourceCompatibility = JavaVersion.VERSION_11
    targetCompatibility = JavaVersion.VERSION_11

    isCoreLibraryDesugaringEnabled = true
}

    kotlinOptions {
        jvmTarget = "11"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}