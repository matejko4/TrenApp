import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Společný podpisový klíč TrenApp (android/app/trenapp.keystore), aby měla
// aplikace na každém počítači stejný otisk SHA-1 a fungovalo Google
// přihlášení. Cestu a hesla obsahuje android/key.properties. Klíč ani
// key.properties nejsou v gitu (viz android/.gitignore) – nosí se na flashce.
// Když key.properties chybí, podepisuje se výchozím debug klíčem počítače.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.tren_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Plugin flutter_local_notifications (připomínky tréninků) používá
        // novější Java API pro práci s časem, na starších Androidech je
        // doplní tzv. desugaring (knihovna v dependencies dole).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // ID aplikace zůstalo ze šablony projektu. Je pod ním aplikace
        // zaregistrovaná ve Firebase (google-services.json) i otisk klíče
        // pro Google přihlášení – změna by znamenala registrovat aplikaci
        // ve Firebase znovu. Pro vydání na Google Play by chtělo vlastní ID
        // (např. cz.trenapp.app), stejně jako vlastní release klíč (dole).
        applicationId = "com.example.tren_app"
        // Verze Androidu a verze aplikace se berou z Flutteru a pubspec.yaml.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("trenapp") {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        // Všechny varianty (debug, profile, release) podepisuje stejný klíč.
        // Pro vydání na Google Play by release chtěl vlastní release klíč.
        val signing = signingConfigs.findByName("trenapp") ?: signingConfigs.getByName("debug")
        configureEach {
            signingConfig = signing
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
