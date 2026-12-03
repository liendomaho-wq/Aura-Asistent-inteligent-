import java.util.Properties

plugins {
    id("com.android.application")
    // El plugin de Flutter debe aplicarse después de los plugins de Android y Kotlin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de release: se usa key.properties (o variables de entorno en CI) solo si existen.
// Si no hay keystore, el APK release se firma con la clave debug para que el build nunca falle.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
val releaseStoreFile: String? = keystoreProperties.getProperty("storeFile")
val hasReleaseKeystore = releaseStoreFile != null && file(releaseStoreFile).exists()

android {
    namespace = "com.aura.asistente"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Desugaring requerido por flutter_local_notifications (programación con java.time).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.aura.asistente"
        // Android 8.0 como mínimo; el teléfono objetivo es Android 14 (API 34).
        minSdk = 26
        // targetSdk 34 = Android 14, la versión exacta del Tecno POVA 5.
        // compileSdk es 37 porque lo exigen permission_handler y androidx.core 1.19;
        // compilar con un SDK más nuevo no cambia el comportamiento en Android 14.
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(releaseStoreFile!!)
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
