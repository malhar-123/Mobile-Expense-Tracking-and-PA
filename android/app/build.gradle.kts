plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}



android {
    namespace = "com.example.mytask_assistant"
    compileSdk = 36  // ✅ update to latest

    defaultConfig {
        applicationId = "com.example.mytask_assistant"
        minSdk = flutter.minSdkVersion
        targetSdk = 36

        // ✅ Flutter version handling (keep from before)
        val flutterVersionCode = project.findProperty("flutterVersionCode")?.toString()?.toIntOrNull() ?: 1
        val flutterVersionName = project.findProperty("flutterVersionName")?.toString() ?: "1.0"
        versionCode = flutterVersionCode
        versionName = flutterVersionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// ✅ Add this dependencies block in Kotlin DSL syntax
dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk8")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

