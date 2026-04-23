plugins {
    id("com.android.application")

    // FlutterFire Configuration (already exists)
    id("com.google.gms.google-services")

    id("kotlin-android")
    // Flutter Gradle Plugin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.focus_goal"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.focus_goal"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // For now use debug key
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ------------------------------------
    // Firebase BOM (Required)
    // ------------------------------------
    implementation(platform("com.google.firebase:firebase-bom:33.1.0"))

    // ------------------------------------
    // Firebase PRODUCTS you need
    // ------------------------------------
    implementation("com.google.firebase:firebase-database")   // Realtime DB
    implementation("com.google.firebase:firebase-auth")       // Auth
    implementation("com.google.firebase:firebase-analytics")  // Optional

    // (Flutter will add its own dependencies)
}
