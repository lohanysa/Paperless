plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.paperless3"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.lohanys.conejolector"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        buildConfig = true
    }

    // Dos versiones de la app:
    //  - play:     para Google Play. SIN "Acceso a todos los archivos"; los
    //              libros de Descargas/WhatsApp se agregan uno a uno con el
    //              selector de archivos del sistema.
    //  - completo: para distribuir fuera de Play (APK propio). Puede leer
    //              Descargas, WhatsApp y Telegram como carpetas completas.
    // Uso: flutter run --flavor completo  |  flutter build appbundle --flavor play
    flavorDimensions += "distribucion"
    productFlavors {
        create("play") {
            dimension = "distribucion"
            buildConfigField("boolean", "ACCESO_TOTAL", "false")
        }
        create("completo") {
            dimension = "distribucion"
            buildConfigField("boolean", "ACCESO_TOTAL", "true")
        }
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
