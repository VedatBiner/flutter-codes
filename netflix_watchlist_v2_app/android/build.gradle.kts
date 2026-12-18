// 📁 android/build.gradle.kts
//
// ============================================================================
// 🎬 Netflix Watchlist V2 – Android Root Gradle Yapılandırması
// ============================================================================
//
// Bu dosya Android projesinin üst seviye Gradle yapılandırmasını yönetir.
//
// ---------------------------------------------------------------------------
// 🔹 Sorumlulukları
// ---------------------------------------------------------------------------
//
// • Android ve Flutter bağımlılıklarının indirileceği depoları tanımlar.
// • Projenin build çıktı dizinini belirler.
// • Alt projelerin build dizinlerini düzenler.
// • share_plus modülünün Android SDK uyumluluğunu yönetir.
// • App modülünün değerlendirme sırasını yönetir.
// • Gradle clean görevini oluşturur.
//
// ---------------------------------------------------------------------------
// 🔹 AndroidX Bağımlılık Yönetimi
// ---------------------------------------------------------------------------
//
// AndroidX kütüphanelerinin sürümleri Gradle bağımlılık çözümleme
// mekanizmasına bırakılmıştır.
//
// Önceki yapılandırmada kullanılan AndroidX Core 1.16.0 sürüm
// zorlaması kaldırılmıştır.
//
// ---------------------------------------------------------------------------
// 🔹 share_plus SDK Uyumluluğu
// ---------------------------------------------------------------------------
//
// share_plus modülü Android SDK 36 ile derlenmeye çalışmaktadır.
//
// Ancak kullandığı aşağıdaki AndroidX bağımlılıkları en az
// Android SDK 37 gerektirmektedir.
//
// • androidx.core:core:1.19.1
// • androidx.core:core-ktx:1.19.1
//
// Bu nedenle yalnızca share_plus modülünün compileSdk değeri
// gerektiğinde 37 seviyesine yükseltilmektedir.
//
// ============================================================================


// ============================================================================
// 📦 Android Gradle Plugin API
// ============================================================================
//
// Android kütüphane modüllerinin yapılandırmasına erişebilmek için
// kullanılan Android Components API sınıfı.
//
// ============================================================================

import com.android.build.api.variant.LibraryAndroidComponentsExtension


// ============================================================================
// 🔌 Android Gradle Plugin
// ============================================================================
//
// Android Gradle Plugin sınıflarının root Gradle dosyasında
// kullanılabilmesini sağlar.
//
// apply false sayesinde root proje bir Android uygulamasına
// dönüştürülmez.
//
// Plugin sürümü settings.gradle.kts içerisinden alınır.
//
// ============================================================================

plugins {
    id("com.android.application") apply false
}


// ============================================================================
// 📦 Bağımlılık Depoları
// ============================================================================
//
// google()
// Android SDK, AndroidX ve Google kütüphanelerini sağlar.
//
// mavenCentral()
// Java, Kotlin ve diğer üçüncü taraf kütüphaneleri sağlar.
//
// ============================================================================

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}


// ============================================================================
// 📂 Flutter Build Çıktı Dizini
// ============================================================================
//
// Android derleme çıktılarının Flutter proje ana dizinindeki
// build klasörü altında oluşturulmasını sağlar.
//
// ============================================================================

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)


// ============================================================================
// 📁 Alt Projelerin Build Dizinleri
// ============================================================================
//
// Android uygulama modülü ve Flutter eklentilerinin her biri için
// ayrı bir derleme çıktı dizini belirler.
//
// Örnek:
//
// build/app
// build/share_plus
// build/device_info_plus
// build/package_info_plus
// build/permission_handler_android
//
// ============================================================================

subprojects {
    val newSubprojectBuildDir: Directory =
        newBuildDir.dir(project.name)

    project.layout.buildDirectory.value(newSubprojectBuildDir)
}


// ============================================================================
// 🛠 share_plus – Android SDK Uyumluluk Düzenlemesi
// ============================================================================
//
// Bu bölüm yalnızca share_plus modülünü hedef alır.
//
// İşlem sırası:
//
// 1️⃣ Alt projenin share_plus olup olmadığı kontrol edilir.
//
// 2️⃣ Android Library Plugin uygulanması beklenir.
//
// 3️⃣ LibraryAndroidComponentsExtension üzerinden Android
//    yapılandırmasına erişilir.
//
// 4️⃣ finalizeDsl() ile modülün kendi Gradle yapılandırmasının
//    tamamlanması beklenir.
//
// 5️⃣ Mevcut compileSdk değeri 37'den küçükse 37 yapılır.
//
// Gelecekte share_plus daha yüksek bir SDK kullanmaya başlarsa
// mevcut yüksek SDK değeri korunur.
//
// Bu işlem:
//
// • minSdk değerini değiştirmez.
// • targetSdk değerini değiştirmez.
// • AndroidX sürümlerini zorlamaz.
// • Pub Cache dosyalarını değiştirmez.
// • Diğer Flutter eklentilerini etkilemez.
//
// ============================================================================

subprojects {
    if (project.name == "share_plus") {

        pluginManager.withPlugin("com.android.library") {

            val androidComponents =
                project.extensions.getByType(
                    LibraryAndroidComponentsExtension::class.java
                )

            androidComponents.finalizeDsl { androidExtension ->

                val currentSdk = androidExtension.compileSdk

                if (currentSdk != null && currentSdk < 37) {

                    androidExtension.compileSdk = 37

                    logger.lifecycle(
                        "[OK] share_plus compileSdk: $currentSdk -> 37"
                    )
                }
            }
        }
    }
}


// ============================================================================
// ⚙️ Alt Projelerin Değerlendirme Sırası
// ============================================================================
//
// App modülünün yapılandırmasının önceden değerlendirilmesini sağlar.
//
// ============================================================================

subprojects {
    project.evaluationDependsOn(":app")
}


// ============================================================================
// 🧹 Gradle Clean Görevi
// ============================================================================
//
// Projenin build dizinini ve içerisindeki derleme çıktılarını temizler.
//
// Windows PowerShell:
//
// .\gradlew.bat clean
//
// ============================================================================

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}