// 📁 android/app/build.gradle.kts
//
// ============================================================================
// 🎬 Netflix Watchlist V2 – Android Uygulama Yapılandırması
// ============================================================================
//
// Bu dosya Android uygulama modülünün derleme ayarlarını yönetir.
//
// Sorumlulukları:
//
// • Android Gradle Plugin yapılandırması
// • Flutter Gradle Plugin entegrasyonu
// • Android SDK sürümleri
// • Java ve Kotlin JVM hedefleri
// • Uygulama kimliği
// • Uygulama versiyon bilgileri
// • Debug ve Release derleme yapılandırmaları
//
// ============================================================================


// ============================================================================
// 🔌 Gradle Plugin Tanımlamaları
// ============================================================================
//
// com.android.application
// Android uygulamasının derlenmesini sağlar.
//
// dev.flutter.flutter-gradle-plugin
// Flutter ile Android Gradle sisteminin entegrasyonunu sağlar.
//
// AGP 9 ve üzeri sürümlerde Built-in Kotlin desteği bulunduğu için
// kotlin-android eklentisi burada ayrıca uygulanmaz.
//
// ============================================================================

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}


// ============================================================================
// 🤖 Android Yapılandırması
// ============================================================================

android {

    // ------------------------------------------------------------------------
    // 📦 Uygulamanın Android namespace bilgisi
    // ------------------------------------------------------------------------

    namespace = "aa.vb.netflix_watchlist_v2_app"


    // ------------------------------------------------------------------------
    // 📱 Android SDK ve NDK sürümleri
    // ------------------------------------------------------------------------
    //
    // compileSdk
    // Uygulamanın derlenmesinde kullanılacak Android SDK seviyesidir.
    //
    // ndkVersion
    // Flutter SDK tarafından önerilen NDK sürümünü kullanır.
    //

    compileSdk = 37
    ndkVersion = flutter.ndkVersion


    // ------------------------------------------------------------------------
    // ☕ Java Derleyici Ayarları
    // ------------------------------------------------------------------------
    //
    // sourceCompatibility
    // Java kaynak kodunun dil seviyesini belirler.
    //
    // targetCompatibility
    // Oluşturulacak Java bytecode hedefini belirler.
    //
    // Java ve Kotlin derleyicilerinin aynı JVM seviyesini hedeflemesi
    // sağlanmaktadır.
    //

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }


    // ------------------------------------------------------------------------
    // ⚙️ Varsayılan Uygulama Ayarları
    // ------------------------------------------------------------------------

    defaultConfig {

        // Android uygulama kimliği
        applicationId = "aa.vb.netflix_watchlist_v2_app"

        // Flutter tarafından belirlenen minimum Android SDK
        minSdk = flutter.minSdkVersion

        // Flutter tarafından belirlenen hedef Android SDK
        targetSdk = flutter.targetSdkVersion

        // pubspec.yaml içerisindeki build numarası
        versionCode = flutter.versionCode

        // pubspec.yaml içerisindeki uygulama versiyonu
        versionName = flutter.versionName
    }


    // ------------------------------------------------------------------------
    // 🏗 Derleme Türleri
    // ------------------------------------------------------------------------
    //
    // Release derlemesinde mevcut debug imzalama ayarı korunmuştur.
    //
    // Google Play üzerinde yayınlama yapılacaksa ayrıca gerçek bir
    // release imzalama yapılandırması oluşturulmalıdır.
    //

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}


// ============================================================================
// 🟣 Kotlin Derleyici Yapılandırması
// ============================================================================
//
// Kotlin kaynak kodlarının JVM 17 hedefiyle derlenmesini sağlar.
//
// compilerOptions kullanılarak JVM hedefi merkezi olarak belirlenir.
//
// Böylece Java ve Kotlin derleme görevlerinin farklı JVM sürümlerini
// hedeflemesinden kaynaklanan uyumsuzlukların önüne geçilir.
//
// ============================================================================

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}


// ============================================================================
// 🐦 Flutter Proje Dizini
// ============================================================================
//
// Flutter uygulamasının ana proje dizinini belirtir.
//
// android/app dizininden iki üst dizine çıkılarak pubspec.yaml
// dosyasının bulunduğu proje kök dizinine ulaşılır.
//
// ============================================================================

flutter {
    source = "../.."
}