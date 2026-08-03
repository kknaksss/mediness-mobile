plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val productionReleaseRequested = gradle.startParameter.taskNames.any {
    it.contains("ProductionRelease", ignoreCase = true)
}
val signingEnvironment = providers.environmentVariable("MEDINESS_SIGNING_ENV").orNull
val signingStoreFile = providers.environmentVariable("MEDINESS_ANDROID_STORE_FILE").orNull
val signingStorePassword = providers.environmentVariable("MEDINESS_ANDROID_STORE_PASSWORD").orNull
val signingKeyAlias = providers.environmentVariable("MEDINESS_ANDROID_KEY_ALIAS").orNull
val signingKeyPassword = providers.environmentVariable("MEDINESS_ANDROID_KEY_PASSWORD").orNull
val signingValues = listOf(
    signingStoreFile,
    signingStorePassword,
    signingKeyAlias,
    signingKeyPassword,
)
val hasCompleteProductionSigning =
    signingEnvironment == "production" && signingValues.all { !it.isNullOrBlank() }

if (productionReleaseRequested && !hasCompleteProductionSigning) {
    throw GradleException(
        "Production release signing is unavailable. Provide a production-only " +
            "external signing configuration; debug/development signing will not be used.",
    )
}

android {
    namespace = "com.kknaks.mediness"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.kknaks.mediness"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val productionSigningConfig = if (hasCompleteProductionSigning) {
        signingConfigs.create("production") {
            storeFile = file(signingStoreFile!!)
            storePassword = signingStorePassword
            keyAlias = signingKeyAlias
            keyPassword = signingKeyPassword
        }
    } else {
        null
    }

    flavorDimensions += "environment"
    productFlavors {
        create("development") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appName"] = "Mediness Dev"
        }
        create("production") {
            dimension = "environment"
            manifestPlaceholders["appName"] = "Mediness"
            signingConfig = productionSigningConfig
        }
    }

    buildTypes {
        release {
            signingConfig = null
        }
    }

    check(productFlavors.getByName("development").signingConfig == null) {
        "Development flavor must not use a production signing configuration."
    }
    if (hasCompleteProductionSigning) {
        check(productFlavors.getByName("production").signingConfig?.name == "production") {
            "Production flavor must use only the external production signing configuration."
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
