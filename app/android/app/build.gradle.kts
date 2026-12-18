import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keyProperties = Properties().apply {
    val propertiesFile = rootProject.file("key.properties")
    if (propertiesFile.isFile) propertiesFile.inputStream().use { load(it) }
}

val environmentSigning = mapOf(
    "storeFile" to System.getenv("KNIFFEX_KEYSTORE_PATH"),
    "storePassword" to System.getenv("KNIFFEX_KEYSTORE_PASSWORD"),
    "keyAlias" to System.getenv("KNIFFEX_KEY_ALIAS"),
    "keyPassword" to System.getenv("KNIFFEX_KEY_PASSWORD"),
)
val fileSigning = environmentSigning.keys.associateWith(keyProperties::getProperty)
val releaseSigning = listOf(environmentSigning, fileSigning)
    .firstOrNull { config -> config.values.all { !it.isNullOrBlank() } }

android {
    namespace = "de.kniffex.app"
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
        applicationId = "de.kniffex.app"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseSigning != null) {
            create("release") {
                storeFile = rootProject.file(releaseSigning.getValue("storeFile")!!)
                storePassword = releaseSigning.getValue("storePassword")
                keyAlias = releaseSigning.getValue("keyAlias")
                keyPassword = releaseSigning.getValue("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
