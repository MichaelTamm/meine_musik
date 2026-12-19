group = "de.michaeltamm.meine_musik_native"
version = "1.0.0"

plugins {
    id("com.android.library")
}

android {
    namespace = "de.michaeltamm.meine_musik_native"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        minSdk = flutter.minSdkVersion
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
}
