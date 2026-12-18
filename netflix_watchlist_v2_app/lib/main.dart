// 📁 <----- lib/main.dart ----->
//
// ============================================================================
// 🎬 Netflix Watchlist Uygulaması – Ana Giriş Noktası
// ============================================================================
//
// Bu dosya uygulamanın başlangıç noktasıdır (entry point).
// Flutter uygulaması burada başlatılır ve tüm global yapılandırmalar
// bu dosya üzerinden yapılır.
//
// ---------------------------------------------------------------------------
// 🔹 Sorumlulukları
// ---------------------------------------------------------------------------
// 1️⃣ Uygulamayı başlatmak (runApp).
// 2️⃣ Provider ile merkezi state management yapılandırmasını oluşturmak.
// 3️⃣ Tema yönetimini merkezi olarak kontrol etmek (Light / Dark Mode).
// 4️⃣ Navigator ile route (sayfa yönlendirme) sistemini tanımlamak.
// 5️⃣ Stats sayfasına film ve dizi listelerini parametre olarak aktarmak.
//
// ---------------------------------------------------------------------------
// 🧠 Mimari Yapı
// ---------------------------------------------------------------------------
// • State management için Provider kullanılır.
// • Uygulama iskeleti MaterialApp ile oluşturulur.
// • ThemeProvider → Light/Dark mod kontrolünü sağlar.
// • CustomTheme → Uygulamanın açık ve koyu temalarını içerir.
// • ChangeNotifierProvider → ThemeProvider nesnesini widget ağacına sunar.
// • Consumer → Tema değişikliklerini dinler.
// • Route yönetimi routes ve onGenerateRoute ile merkezi olarak tanımlanır.
// • Stats sayfasına veri aktarımı RouteSettings.arguments ile yapılır.
//
// ---------------------------------------------------------------------------
// 📌 Route Akışı
// ---------------------------------------------------------------------------
// '/'       → HomePage (ana ekran)
// '/stats'  → StatsPage (film + dizi istatistik ekranı)
//
// Stats route'u parametreli çalışır:
//
//   Navigator.pushNamed(
//     context,
//     '/stats',
//     arguments: {
//       'movies': movies,
//       'series': series,
//     },
//   );
//
// Bu parametreler onGenerateRoute içerisinde alınır
// ve StatsPage'e aktarılır.
//
// ---------------------------------------------------------------------------
// 🎨 Tema Yönetimi
// ---------------------------------------------------------------------------
//
// ThemeProvider üzerinden anlık tema değişimi yapılır.
//
// ThemeProvider içerisindeki notifyListeners() metodu çağrıldığında,
// Consumer widget'ı tema değişikliğinden haberdar olur.
//
// MaterialApp yeni themeMode değerini alır ve uygulama
// açık veya koyu tema ile güncellenir.
//
// ---------------------------------------------------------------------------
// 🔄 GetX → Provider Dönüşümü
// ---------------------------------------------------------------------------
//
// GetMaterialApp  → MaterialApp
// Get.put()       → ChangeNotifierProvider
// Get.find()      → context.read() / context.watch()
// Obx()           → Consumer
// GetPage()       → MaterialPageRoute
// Get.arguments   → RouteSettings.arguments
// Get.toNamed()   → Navigator.pushNamed()
// Get.back()      → Navigator.pop()
//
// ---------------------------------------------------------------------------
// ⚙️ Teknik Notlar
// ---------------------------------------------------------------------------
// • debugShowCheckedModeBanner kapalıdır.
// • GetX kullanılmaz.
// • Sayfa yönlendirmelerinde Navigator kullanılır.
// • Tema yönetimi Provider üzerinden gerçekleştirilir.
// • Material bileşenleri material_ui paketinden alınır.
// • Uygulamanın global yapılandırması burada tutulur.
// • Bu dosya iş mantığı içermez, sadece uygulama iskeletini kurar.
//
// ============================================================================
// Bu dosya uygulamanın "beyni" değil,
// uygulamanın "iskeletini ve yönlendirme sistemini" kuran merkezdir.
// ============================================================================

// ---------------------------------------------------------------------------
// 📌 Harici paketler
// ---------------------------------------------------------------------------

// Material UI bileşenleri.
import 'package:material_ui/material_ui.dart';

// Provider state management paketi.
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// 📌 Providers
// ---------------------------------------------------------------------------

import 'providers/theme_provider.dart';

// ---------------------------------------------------------------------------
// 📌 Models
// ---------------------------------------------------------------------------

import 'models/netflix_item.dart';
import 'models/series_models.dart';

// ---------------------------------------------------------------------------
// 📌 Screens
// ---------------------------------------------------------------------------

import 'screens/home_page.dart';
import 'screens/stats_page.dart';

// ---------------------------------------------------------------------------
// 📌 Theme
// ---------------------------------------------------------------------------

import 'theme.dart';

// ============================================================================
// 🚀 main()
// ============================================================================
//
// Flutter uygulamasının başlangıç fonksiyonudur.
//
// ChangeNotifierProvider kullanılarak ThemeProvider nesnesi oluşturulur
// ve MyApp widget'ının üst seviyesine yerleştirilir.
//
// Böylece uygulamanın altındaki widget'lar ThemeProvider'a erişebilir.
//
// Örnek:
//
//   context.read<ThemeProvider>()
//   context.watch<ThemeProvider>()
//
// ChangeNotifierProvider, oluşturduğu ThemeProvider nesnesinin
// yaşam döngüsünü de yönetir.
//
// ============================================================================

void main() {
  // Flutter binding sisteminin başlatılmasını garanti eder.
  WidgetsFlutterBinding.ensureInitialized();

  // ------------------------------------------------------------------------
  // 📦 Provider yapılandırması
  // ------------------------------------------------------------------------
  //
  // ThemeProvider uygulamanın en üst seviyesinde oluşturulur.
  //
  // Böylece HomePage, StatsPage, Drawer ve diğer alt widget'lar
  // aynı tema durumuna erişebilir.
  //
  // ------------------------------------------------------------------------

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

// ============================================================================
// 🎬 MyApp
// ============================================================================
//
// Uygulamanın ana widget sınıfıdır.
//
// Sorumlulukları:
//
// • MaterialApp oluşturmak.
// • Açık ve koyu tema tanımlarını bağlamak.
// • ThemeProvider değişikliklerini dinlemek.
// • Başlangıç ekranını belirlemek.
// • Route yönetimini gerçekleştirmek.
//
// ============================================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // 🎨 ThemeProvider değişikliklerini dinle
    // ------------------------------------------------------------------------
    //
    // Consumer, ThemeProvider içerisindeki notifyListeners()
    // çağrılarını dinler.
    //
    // Tema değiştiğinde builder yeniden çalışır ve MaterialApp
    // güncel tema modunu alır.
    //
    // GetX kullanımındaki Obx() yerine kullanılır.
    //
    // ------------------------------------------------------------------------

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          // ------------------------------------------------------------------
          // 🏷️ Uygulama bilgileri
          // ------------------------------------------------------------------

          debugShowCheckedModeBanner: false,

          title: 'Netflix Watchlist',

          // ------------------------------------------------------------------
          // 🎨 Açık tema
          // ------------------------------------------------------------------

          theme: CustomTheme.theme,

          // ------------------------------------------------------------------
          // 🌙 Koyu tema
          // ------------------------------------------------------------------

          darkTheme: CustomTheme.darkTheme,

          // ------------------------------------------------------------------
          // 🔄 Aktif tema modu
          // ------------------------------------------------------------------
          //
          // ThemeProvider içerisindeki themeMode getter'ı kullanılır.
          //
          // false → ThemeMode.light
          // true  → ThemeMode.dark
          //
          // ------------------------------------------------------------------

          themeMode: themeProvider.themeMode,

          // ------------------------------------------------------------------
          // 🏠 Başlangıç route'u
          // ------------------------------------------------------------------

          initialRoute: '/',

          // ------------------------------------------------------------------
          // 📌 Sabit route tanımları
          // ------------------------------------------------------------------
          //
          // Parametre gerektirmeyen sayfalar burada tanımlanır.
          //
          // ------------------------------------------------------------------

          routes: {
            '/': (context) => const HomePage(),
          },

          // ------------------------------------------------------------------
          // 📊 Dinamik ve parametreli route yönetimi
          // ------------------------------------------------------------------
          //
          // Parametre gerektiren sayfalar onGenerateRoute
          // içerisinde oluşturulur.
          //
          // ------------------------------------------------------------------

          onGenerateRoute: (settings) {
            // ================================================================
            // 📊 StatsPage route
            // ================================================================
            //
            // StatsPage ekranına film ve dizi listeleri aktarılır.
            //
            // Örnek kullanım:
            //
            // Navigator.pushNamed(
            //   context,
            //   '/stats',
            //   arguments: {
            //     'movies': movies,
            //     'series': series,
            //   },
            // );
            //
            // ================================================================

            if (settings.name == '/stats') {
              // --------------------------------------------------------------
              // 📦 Route parametrelerini al
              // --------------------------------------------------------------
              //
              // GetX kullanımındaki Get.arguments yerine
              // settings.arguments kullanılmaktadır.
              //
              // Parametre gönderilmemişse boş Map oluşturulur.
              //
              // --------------------------------------------------------------

              final args =
                  settings.arguments as Map<String, dynamic>? ??
                      <String, dynamic>{};

              // --------------------------------------------------------------
              // 🎬 Film listesini al
              // --------------------------------------------------------------
              //
              // Film listesi gönderilmemişse boş liste kullanılır.
              //
              // --------------------------------------------------------------

              final movies =
                  (args['movies'] as List<NetflixItem>?) ??
                      const <NetflixItem>[];

              // --------------------------------------------------------------
              // 📺 Dizi listesini al
              // --------------------------------------------------------------
              //
              // Dizi listesi gönderilmemişse boş liste kullanılır.
              //
              // --------------------------------------------------------------

              final series =
                  (args['series'] as List<SeriesGroup>?) ??
                      const <SeriesGroup>[];

              // --------------------------------------------------------------
              // 📊 StatsPage ekranını oluştur
              // --------------------------------------------------------------

              return MaterialPageRoute<void>(
                settings: settings,
                builder: (context) {
                  return StatsPage(
                    movies: movies,
                    series: series,
                  );
                },
              );
            }

            // ----------------------------------------------------------------
            // ⚠️ Tanımlanmamış route
            // ----------------------------------------------------------------
            //
            // Route burada tanımlanmamışsa null döndürülür.
            //
            // ----------------------------------------------------------------

            return null;
          },
        );
      },
    );
  }
}