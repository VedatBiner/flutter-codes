// 📁 <----- lib/providers/theme_provider.dart ----->
//
// ============================================================================
// 🎨 ThemeProvider – Uygulama Tema Yönetimi
// ============================================================================
//
// Bu provider, uygulamanın açık (light) ve koyu (dark) tema modları
// arasında geçiş yapılmasını sağlar.
//
// Tema yönetimi GetX yerine Provider ve ChangeNotifier kullanılarak
// gerçekleştirilmektedir.
//
// ---------------------------------------------------------------------------
// 🎯 Amaç
// ---------------------------------------------------------------------------
// • Kullanıcının uygulama temasını değiştirmesini sağlamak.
// • Tema durumunu merkezi bir noktadan yönetmek.
// • UI bileşenlerinin tema değişiminden otomatik haberdar olmasını sağlamak.
// • GetX bağımlılığını ortadan kaldırmak.
// • Material UI ile tema tipi uyumluluğunu sağlamak.
//
// ---------------------------------------------------------------------------
// 🧠 Neden Provider?
// ---------------------------------------------------------------------------
//
// Tema bilgisi uygulamanın birçok yerinde kullanılabilir:
//
// • AppBar
// • Drawer
// • Card renkleri
// • Background renkleri
// • Icon renkleri
// • Dialog bileşenleri
// • Butonlar
//
// Eğer tema state'i widget içinde tutulursa:
//
// ❌ Her widget kendi state'ini yönetmek zorunda kalır.
// ❌ Tema değişince tüm ekranı güncellemek zorlaşır.
// ❌ Tema bilgisine farklı ekranlardan erişmek zorlaşır.
//
// Provider kullanıldığında:
//
// ✅ Tema merkezi olarak yönetilir.
// ✅ Tema değişiminde ilgili UI bileşenleri otomatik güncellenir.
// ✅ Kod sade ve anlaşılır kalır.
// ✅ Widget'lar arasında tema bilgisi kolayca paylaşılır.
// ✅ GetX bağımlılığına ihtiyaç duyulmaz.
//
// ---------------------------------------------------------------------------
// 🧩 Provider Reactive State
// ---------------------------------------------------------------------------
//
// GetX kullanımında:
//
//   var isDarkMode = false.obs;
//
// Provider kullanımında:
//
//   bool _isDarkMode = false;
//
// GetX, .obs üzerinden değişiklikleri takip ederken Provider,
// ChangeNotifier ve notifyListeners() mekanizmasını kullanır.
//
// Bu şu anlama gelir:
//
// • Tema değeri değiştiğinde,
// • notifyListeners() çağrılır,
// • Provider'ı dinleyen UI bileşenleri yeniden oluşturulur.
//
// ---------------------------------------------------------------------------
// 🔄 GetX → Provider Karşılaştırması
// ---------------------------------------------------------------------------
//
// GetxController     → ChangeNotifier
// .obs               → Normal private değişken
// .value             → Getter üzerinden erişim
// Get.find()         → context.read()
// Obx()              → Consumer veya context.watch()
// Get.changeThemeMode() → MaterialApp.themeMode
//
// ============================================================================

// ---------------------------------------------------------------------------
// 📌 Flutter hazır paketleri
// ---------------------------------------------------------------------------
//
// ChangeNotifier sınıfına erişmek için kullanılır.
//
// ---------------------------------------------------------------------------

import 'package:flutter/foundation.dart';

// ---------------------------------------------------------------------------
// 📌 Harici paketler
// ---------------------------------------------------------------------------
//
// ThemeMode veri tipine erişmek için Material UI paketi kullanılır.
//
// ---------------------------------------------------------------------------

import 'package:material_ui/material_ui.dart' show ThemeMode;

/// ============================================================================
/// 🎨 ThemeProvider
/// ============================================================================
///
/// Uygulamanın açık (light) ve koyu (dark) tema modlarını yöneten
/// ChangeNotifier tabanlı Provider sınıfıdır.
///
/// Bu provider:
///
/// • Mevcut tema durumunu tutar.
/// • Tema değiştirme işlemini gerçekleştirir.
/// • Tema modunu MaterialApp bileşenine iletir.
/// • Tema değişiminde dinleyicileri bilgilendirir.
///
/// State:
///
/// • `_isDarkMode` → Private boolean değişken.
/// • `isDarkMode`  → Mevcut tema durumunu döndüren getter.
/// • `themeMode`   → Aktif ThemeMode değerini döndüren getter.
///
/// Kullanım:
///
/// Tema durumunu okumak:
///
/// `context.watch<ThemeProvider>().isDarkMode`
///
/// Tema modunu okumak:
///
/// `context.watch<ThemeProvider>().themeMode`
///
/// Tema değiştirmek:
///
/// `context.read<ThemeProvider>().toggleTheme()`
///
/// ============================================================================
class ThemeProvider extends ChangeNotifier {
  // ==========================================================================
  // 🌙 1️⃣ _isDarkMode
  // ==========================================================================
  //
  // Uygulamanın mevcut tema durumunu tutan private boolean değişkendir.
  //
  // false:
  //   → Açık tema (ThemeMode.light)
  //
  // true:
  //   → Koyu tema (ThemeMode.dark)
  //
  // Başlangıç değeri false olarak belirlenmiştir.
  //
  // Böylece uygulama ilk açıldığında açık tema kullanılır.
  //
  // Değişkenin başındaki "_" karakteri, değişkenin private
  // olduğunu ifade eder.
  //
  // Bu sayede diğer sınıflar tema durumunu doğrudan değiştiremez.
  // Tema değişiklikleri yalnızca bu provider üzerinden yapılır.
  //
  // ==========================================================================

  bool _isDarkMode = false;

  // ==========================================================================
  // 🔍 2️⃣ isDarkMode Getter
  // ==========================================================================
  //
  // Mevcut tema durumunu dışarıya salt okunur olarak sunar.
  //
  // true:
  //   → Koyu tema aktif.
  //
  // false:
  //   → Açık tema aktif.
  //
  // GetX kullanımında:
  //
  //   themeController.isDarkMode.value
  //
  // Provider kullanımında:
  //
  //   themeProvider.isDarkMode
  //
  // Widget içerisinde kullanım:
  //
  //   final isDarkMode =
  //       context.watch<ThemeProvider>().isDarkMode;
  //
  // ==========================================================================

  bool get isDarkMode => _isDarkMode;

  // ==========================================================================
  // 🎨 3️⃣ themeMode Getter
  // ==========================================================================
  //
  // Mevcut boolean tema durumunu ThemeMode veri tipine dönüştürür.
  //
  // Eğer:
  //
  //   _isDarkMode == true
  //
  // ise:
  //
  //   ThemeMode.dark
  //
  // döndürülür.
  //
  // Eğer:
  //
  //   _isDarkMode == false
  //
  // ise:
  //
  //   ThemeMode.light
  //
  // döndürülür.
  //
  // Bu getter doğrudan MaterialApp içerisindeki themeMode
  // parametresine aktarılacaktır.
  //
  // Örnek:
  //
  //   themeMode: themeProvider.themeMode,
  //
  // ==========================================================================

  ThemeMode get themeMode {
    return _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  // ==========================================================================
  // 🔄 4️⃣ toggleTheme()
  // ==========================================================================
  //
  // Uygulamanın mevcut temasını tersine çevirir.
  //
  // İşleyiş:
  //
  // 1️⃣ Mevcut _isDarkMode değerini tersine çevirir.
  //
  // 2️⃣ notifyListeners() metodunu çağırır.
  //
  // 3️⃣ ThemeProvider'ı dinleyen widget'lar bilgilendirilir.
  //
  // 4️⃣ MaterialApp yeni themeMode değerini alır.
  //
  // 5️⃣ Uygulama yeni tema ile güncellenir.
  //
  // Örnek:
  //
  // Açık tema aktifse:
  //
  //   false → true
  //
  // Koyu tema aktifse:
  //
  //   true → false
  //
  // --------------------------------------------------------------------------
  // GetX kullanımında:
  // --------------------------------------------------------------------------
  //
  //   themeController.toggleTheme();
  //
  // --------------------------------------------------------------------------
  // Provider kullanımında:
  // --------------------------------------------------------------------------
  //
  //   context.read<ThemeProvider>().toggleTheme();
  //
  // ==========================================================================
  void toggleTheme() {
    // ------------------------------------------------------------------------
    // 1️⃣ Mevcut tema durumunu tersine çevir.
    // ------------------------------------------------------------------------

    _isDarkMode = !_isDarkMode;

    // ------------------------------------------------------------------------
    // 2️⃣ Tema değişikliğini dinleyicilere bildir.
    // ------------------------------------------------------------------------
    //
    // notifyListeners() çağrıldığında ThemeProvider'ı dinleyen
    // Consumer, context.watch() ve Selector gibi yapılar,
    // kendi dinleme kurallarına göre güncellenir.
    //
    // ------------------------------------------------------------------------

    notifyListeners();
  }
}
