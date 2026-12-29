plugins {
    id("com.android.library")
    id("kotlin-android")
}

android {
    namespace = "io.github.saadahsan626.pureplay.phone"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        minSdk = 24
    }
}
