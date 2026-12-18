// 📃 <----- lib/theme.dart ----->
//
// ============================================================================
// 🎨 CustomTheme – Uygulama Tema Tanımları
// ============================================================================
//
// Bu dosya Netflix Watchlist uygulamasının merkezi tema
// yapılandırmasını içerir.
//
// ---------------------------------------------------------------------------
// 🎯 Amaç
// ---------------------------------------------------------------------------
// • Açık tema (Light Mode) oluşturmak.
// • Koyu tema (Dark Mode) oluşturmak.
// • Uygulamanın renk paletlerini merkezi olarak yönetmek.
// • Uygulama genelinde Oswald yazı tipini kullanmak.
// • AppBar ve Drawer ikon renklerini yönetmek.
// • BottomSheet görünümünü yapılandırmak.
//
// ---------------------------------------------------------------------------
// 🧠 Mimari Yapı
// ---------------------------------------------------------------------------
//
// CustomTheme:
//   → Tema tasarımlarını ve renkleri tanımlar.
//
// ThemeProvider:
//   → Hangi temanın aktif olduğunu yönetir.
//
// MaterialApp:
//   → Aktif temayı uygulamaya uygular.
//
// ---------------------------------------------------------------------------
// 🔄 Tema Akışı
// ---------------------------------------------------------------------------
//
// ThemeProvider
//       ↓
// MaterialApp.themeMode
//       ↓
// CustomTheme.theme / CustomTheme.darkTheme
//       ↓
// Uygulama arayüzü
//
// ============================================================================

// ---------------------------------------------------------------------------
// 📌 Material UI paketi
// ---------------------------------------------------------------------------
//
// ThemeData, ColorScheme, MaterialColor, AppBarTheme,
// IconThemeData ve diğer Material bileşenleri için kullanılır.
//
// ---------------------------------------------------------------------------

import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// 📌 Uygulama sabitleri
// ---------------------------------------------------------------------------
//
// drawerMenuTitleText üzerinden Drawer ve AppBar
// ikon renklerine erişilir.
//
// ---------------------------------------------------------------------------

import 'constants/text_constants.dart';

/// ============================================================================
/// 🎨 CustomTheme
/// ============================================================================
///
/// Uygulamanın açık ve koyu tema tanımlarını içerir.
///
/// Bu sınıf state management işlemi gerçekleştirmez.
///
/// Aktif temanın belirlenmesi ThemeProvider tarafından yapılır.
///
/// ============================================================================
class CustomTheme {
  // --------------------------------------------------------------------------
  // 🔒 Private constructor
  // --------------------------------------------------------------------------
  //
  // CustomTheme sınıfından doğrudan nesne oluşturulmasını engeller.
  //
  // Tema tanımları static olarak kullanılır.
  //
  // Örnek:
  //
  //   CustomTheme.theme
  //   CustomTheme.darkTheme
  //
  // --------------------------------------------------------------------------

  const CustomTheme._();

  // ==========================================================================
  // ☀️ 1️⃣ AÇIK TEMA – LIGHT THEME
  // ==========================================================================

  static final theme = ThemeData(
    // ------------------------------------------------------------------------
    // 🔤 Yazı tipi
    // ------------------------------------------------------------------------
    //
    // pubspec.yaml içerisinde tanımlanan Oswald fontu
    // uygulama genelinde kullanılır.
    //
    // ------------------------------------------------------------------------

    fontFamily: 'Oswald',

    // ------------------------------------------------------------------------
    // 🎨 Material tasarım sürümü
    // ------------------------------------------------------------------------
    //
    // Mevcut uygulama görünümünü korumak için
    // Material 2 tasarım yaklaşımı kullanılmaktadır.
    //
    // ------------------------------------------------------------------------

    useMaterial3: false,

    // ------------------------------------------------------------------------
    // 🎨 RENK ŞEMASI
    // ------------------------------------------------------------------------
    //
    // seedColor:
    //   Renk şemasının temel rengidir.
    //
    // primary:
    //   Uygulamanın ana rengidir.
    //
    // secondary:
    //   Uygulamanın yardımcı / vurgu rengidir.
    //
    // ------------------------------------------------------------------------

    colorScheme: ColorScheme.fromSeed(
      seedColor: _blue,
      primary: _blue,
      secondary: _yellow,
    ),

    // ------------------------------------------------------------------------
    // 📌 APP BAR TEMASI
    // ------------------------------------------------------------------------
    //
    // AppBar üzerindeki Drawer (hamburger) ikonu
    // ve sağ taraftaki action ikonlarının renklerini yönetir.
    //
    // ------------------------------------------------------------------------

    appBarTheme: AppBarTheme(
      // ----------------------------------------------------------------------
      // ☰ Drawer (hamburger) ikon rengi
      // ----------------------------------------------------------------------

      iconTheme: IconThemeData(
        color: drawerMenuTitleText.color,
      ),

      // ----------------------------------------------------------------------
      // 🔘 AppBar action ikonlarının rengi
      // ----------------------------------------------------------------------

      actionsIconTheme: IconThemeData(
        color: drawerMenuTitleText.color,
      ),
    ),

    // ------------------------------------------------------------------------
    // 📌 BOTTOM SHEET TEMASI
    // ------------------------------------------------------------------------
    //
    // BottomSheet arka planı şeffaf olarak ayarlanmıştır.
    //
    // Böylece özel tasarlanmış BottomSheet bileşenleri
    // kendi arka plan ve köşe biçimlerini kullanabilir.
    //
    // ------------------------------------------------------------------------

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
    ),
  );

  // ==========================================================================
  // 🌙 2️⃣ KOYU TEMA – DARK THEME
  // ==========================================================================
  //
  // Material UI tarafından sağlanan varsayılan koyu tema
  // temel alınır ve uygulamaya özel ayarlar eklenir.
  //
  // Mevcut koyu tema davranışı korunmaktadır.
  //
  // ==========================================================================

  static final darkTheme = ThemeData.dark().copyWith(
    // ------------------------------------------------------------------------
    // 🔤 Koyu tema yazı tipi
    // ------------------------------------------------------------------------
    //
    // fontFamily doğrudan copyWith içerisinde kullanılmadığından
    // textTheme üzerinden apply() metodu kullanılır.
    //
    // Böylece koyu temada da Oswald yazı tipi korunur.
    //
    // ------------------------------------------------------------------------

    textTheme: ThemeData.dark().textTheme.apply(
      fontFamily: 'Oswald',
    ),

    // ------------------------------------------------------------------------
    // 📌 Koyu tema AppBar yapılandırması
    // ------------------------------------------------------------------------
    //
    // Varsayılan koyu tema AppBar ayarları korunur.
    //
    // Yalnızca Drawer ve action ikonlarının renkleri
    // uygulamanın mevcut renk sabitlerine göre değiştirilir.
    //
    // ------------------------------------------------------------------------

    appBarTheme: ThemeData.dark().appBarTheme.copyWith(
      // ----------------------------------------------------------------------
      // ☰ Drawer (hamburger) ikon rengi
      // ----------------------------------------------------------------------

      iconTheme: IconThemeData(
        color: drawerMenuTitleText.color,
      ),

      // ----------------------------------------------------------------------
      // 🔘 AppBar action ikonlarının rengi
      // ----------------------------------------------------------------------

      actionsIconTheme: IconThemeData(
        color: drawerMenuTitleText.color,
      ),
    ),
  );

  // ==========================================================================
  // 🔵 3️⃣ MAVİ RENK PALETİ
  // ==========================================================================
  //
  // Uygulamanın ana renk paletidir.
  //
  // 50  → En açık mavi tonu
  // 500 → Ana mavi renk
  // 900 → En koyu mavi tonu
  //
  // Mevcut renk değerleri değiştirilmemiştir.
  //
  // ==========================================================================

  static const MaterialColor _blue = MaterialColor(
    _bluePrimaryValue,
    <int, Color>{
      50: Color(0xFFE1F3FB),
      100: Color(0xFFB3E0F5),
      200: Color(0xFF81CCEF),
      300: Color(0xFF4FB8E9),
      400: Color(0xFF29A8E4),
      500: Color(_bluePrimaryValue),
      600: Color(0xFF026CAE),
      700: Color(0xFF025D9B),
      800: Color(0xFF024E88),
      900: Color(0xFF023C6E),
    },
  );

  // --------------------------------------------------------------------------
  // 🔵 Ana mavi renk değeri
  // --------------------------------------------------------------------------

  static const int _bluePrimaryValue = 0xFF0277BD;

  // ==========================================================================
  // 🟡 4️⃣ SARI RENK PALETİ
  // ==========================================================================
  //
  // Uygulamanın yardımcı ve vurgu renk paletidir.
  //
  // 50  → En açık sarı tonu
  // 500 → Ana sarı renk
  // 900 → En koyu sarı tonu
  //
  // Mevcut renk değerleri değiştirilmemiştir.
  //
  // ==========================================================================

  static const MaterialColor _yellow = MaterialColor(
    _yellowPrimaryValue,
    <int, Color>{
      50: Color(0xFFF8FBE7),
      100: Color(0xFFF1F8C9),
      200: Color(0xFFE7F29F),
      300: Color(0xFFDFED7C),
      400: Color(0xFFD9E961),
      500: Color(_yellowPrimaryValue),
      600: Color(0xFFCFD636),
      700: Color(0xFFBCC129),
      800: Color(0xFFA9AD1E),
      900: Color(0xFF8C8F0F),
    },
  );

  // --------------------------------------------------------------------------
  // 🟡 Ana sarı renk değeri
  // --------------------------------------------------------------------------

  static const int _yellowPrimaryValue = 0xFFDCE775;
}