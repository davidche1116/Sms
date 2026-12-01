import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 发布签名：仓库内 android/key.properties + android/app/key/sms.keystore（与 1.9.0 同一证书）。
// storeFile 相对 android/app/ 解析。
// CI 若同时配置了 KEYSTORE_BASE64 / STORE_PASSWORD / KEY_PASSWORD / KEY_ALIAS，会覆盖这两份文件。
// 无 key.properties 时，普通 release 回退 debug 签名。标签发布传 -Psms.requireReleaseSigning=true，此时直接失败。
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

// 标签发布必须用正式证书，禁止退回 debug 签名。
val requireReleaseSigning = findProperty("sms.requireReleaseSigning")?.toString() == "true"

// 本地默认只打 arm64-v8a。发布工作流写入 sms.abiFilters，用来打通用包和按 ABI 拆分的包。
val smsAbiFilters: List<String> =
    (findProperty("sms.abiFilters") as String?)
        ?.split(",")
        ?.map { it.trim() }
        ?.filter { it.isNotEmpty() }
        ?.takeIf { it.isNotEmpty() }
        ?: listOf("arm64-v8a")

android {
    namespace = "com.dc16.sms"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // Play 的依赖元数据块用 Google 公钥加密，第三方无法核验内容。
    // IzzyOnDroid / F-Droid 会因此拒绝 APK（#9，@IzzySoft）。
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.dc16.sms"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        ndk {
            // 插件已预置默认 ABI 列表，需先清空再设置（buildType 级 abiFilters 在 AGP 9 下不生效）。
            // --split-per-abi 会写 splits.abi；此时再留 ndk.abiFilters 会和 AGP 冲突。
            abiFilters.clear()
            val splitPerAbi = findProperty("split-per-abi")?.toString() == "true"
            if (!splitPerAbi) {
                abiFilters.addAll(smsAbiFilters)
            }
        }
    }

    signingConfigs {
        // 仅在提供 key.properties 时才创建 release 签名配置。
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (keystorePropertiesFile.exists()) {
                    signingConfigs.getByName("release")
                } else if (requireReleaseSigning) {
                    throw GradleException(
                        "Release signing is required (android/key.properties + android/app/key/sms.keystore). Refusing the debug keystore.",
                    )
                } else {
                    signingConfigs.getByName("debug")
                }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    testOptions {
        unitTests {
            // android.util.Log 等桩方法返回默认值而不是抛 Stub!，便于纯 JVM 单测。
            // 不开 includeAndroidResources：会与 Flutter 的 copyFlutterAssetsDebug
            // 产生任务依赖校验冲突，而本套测试用 FakeCursor/Mock 并不需要资源。
            isReturnDefaultValues = true
        }
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.mockito:mockito-core:5.24.0")
    testImplementation("org.mockito.kotlin:mockito-kotlin:5.4.0")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
