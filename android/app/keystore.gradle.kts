// Dibuat `make jks`; dipakai lewat apply(from = "keystore.gradle.kts") di build.gradle.kts.
import com.android.build.gradle.internal.dsl.BaseAppModuleExtension

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = java.util.Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(java.io.FileInputStream(keystorePropertiesFile))
}
configure<BaseAppModuleExtension> {
    signingConfigs {
        create("releaseConfig") {
            keyAlias = keystoreProperties["keyAlias"] as? String
            keyPassword = keystoreProperties["keyPassword"] as? String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as? String
        }
    }
    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("releaseConfig")
        }
    }
}
