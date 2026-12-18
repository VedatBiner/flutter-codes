// <----- lib/screens/home_page.dart ----->
//
// ============================================================================
// 🏠 HomePage – Ana Ekran (Film & Dizi Listeleme Merkezi)
// ============================================================================
//
// Bu dosya uygulamanın ana ekranıdır.
//
// Netflix izleme geçmişinden oluşturulan film ve dizi listelerini
// yükler, filtreler, arama yapar ve kullanıcıya sunar.
//
// ---------------------------------------------------------------------------
// 🔹 Sorumlulukları
// ---------------------------------------------------------------------------
// 1️⃣ CSV verisini parse ederek film ve dizileri oluşturur.
// 2️⃣ Film ve dizileri ayrı listelerde tutar (movies / series).
// 3️⃣ Arama (search) ve filtre (FilterOption) işlemlerini yönetir.
// 4️⃣ Film OMDb bilgilerini lazy-loading mantığıyla yükler.
// 5️⃣ İstatistik sayfasına film ve dizi listelerini gönderir.
// 6️⃣ Download klasörü hazırlığını başlatır.
// 7️⃣ Uygulama versiyon bilgisini alır.
// 8️⃣ Cihaz bilgilerini loglar.
// 9️⃣ Aktif temaya göre ekranın arka plan rengini belirler.
//
// ---------------------------------------------------------------------------
// 🧠 Mimari Rolü
// ---------------------------------------------------------------------------
// • Ana ekranın kullanıcı arayüzünü yönetir.
// • Veri işleme (parse, filtreleme) burada başlatılır.
// • Görsel bileşenler CustomBody, CustomAppBar ve CustomDrawer
//   widget'larına ayrılmıştır.
// • İş mantığı yardımcı utils dosyalarına dağıtılmıştır.
// • Tema yönetimi Provider üzerinden gerçekleştirilir.
// • Sayfa yönlendirmeleri Flutter Navigator ile gerçekleştirilir.
//
// ---------------------------------------------------------------------------
// 🎨 Provider ile Tema Yönetimi
// ---------------------------------------------------------------------------
// Uygulamanın genel tema yönetimi ThemeProvider tarafından yapılır.
//
// ThemeProvider, main.dart içerisinde ChangeNotifierProvider ile
// uygulamanın kullanımına sunulur.
//
// Kullanıcı tema değiştirdiğinde:
//
// 1️⃣ ThemeProvider içerisindeki tema bilgisi değiştirilir.
// 2️⃣ notifyListeners() çağrılır.
// 3️⃣ main.dart içerisindeki Consumer güncellenir.
// 4️⃣ MaterialApp yeni tema modunu uygulamaya başlar.
// 5️⃣ Theme.of(context) kullanan widget'lar güncellenir.
//
// HomePage içerisinde ayrıca ThemeProvider nesnesi oluşturmaya veya
// tema bilgisini ayrı bir değişkende saklamaya gerek yoktur.
//
// ---------------------------------------------------------------------------
// 🧭 Sayfa Yönlendirme Sistemi
// ---------------------------------------------------------------------------
// Sayfa geçişleri Flutter'ın Navigator mekanizması ile gerçekleştirilir.
//
// Kullanılan route'lar:
//
// '/'       → HomePage
// '/stats'  → StatsPage
//
// İstatistik sayfasına geçilirken aşağıdaki veriler gönderilir:
//
// • allMovies → Tüm film kayıtları
// • allSeries → Tüm dizi kayıtları
//
// Böylece kullanıcı herhangi bir filtre uygulamış olsa bile
// istatistikler tüm izleme geçmişi üzerinden hesaplanır.
//
// ---------------------------------------------------------------------------
// ⚙️ Önemli Açılış Akışı
// ---------------------------------------------------------------------------
// initState() içerisinde aşağıdaki işlemler başlatılır.
//
// • Cihaz bilgileri loglanır.
// • Uygulama versiyonu alınır.
// • Download klasörü hazırlanır.
// • CSV dosyası okunur ve ayrıştırılır.
// • İlk filtreleme sonuçları oluşturulur.
//
// Birbirinden bağımsız asenkron işlemler başlatılır.
// Tamamlanma sıraları cihazın çalışma koşullarına göre değişebilir.
//
// ---------------------------------------------------------------------------
// 🔍 Arama ve Filtreleme Sistemi
// ---------------------------------------------------------------------------
// Filtreleme işlemleri WatchlistFilterEngine tarafından yapılır.
//
// HomePage yalnızca aşağıdaki bilgileri filtreleme motoruna gönderir.
//
// • searchQuery → Kullanıcının yazdığı arama metni
// • filter      → Seçili filtre
// • allMovies   → Tüm filmler
// • allSeries   → Tüm diziler
//
// Filtreleme sonucunda dönen movies ve series listeleri
// CustomBody widget'ına gönderilir.
//
// ---------------------------------------------------------------------------
// 📦 Durum Yönetimi
// ---------------------------------------------------------------------------
// Uygulama genelinde kullanılan tema bilgisi Provider ile yönetilir.
//
// Yalnızca bu ekrana ait olan aşağıdaki bilgiler ise StatefulWidget
// ve setState() kullanılarak yönetilir.
//
// • Arama alanının görünürlüğü
// • Arama metni
// • Seçili filtre
// • Yükleme durumu
// • Film ve dizi listeleri
// • Uygulama versiyon bilgisi
//
// ============================================================================

import 'dart:developer';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../constants/color_constants.dart';
import '../constants/file_info.dart';

import '../models/filter_option.dart';
import '../models/netflix_item.dart';
import '../models/series_models.dart';

import '../utils/csv_parser.dart';
import '../utils/download_directory_helper.dart';
import '../utils/omdb_lazy_loader.dart';
import '../utils/watchlist_filter_engine.dart';

import '../widgets/custom_app_bar.dart';
import '../widgets/custom_body.dart';
import '../widgets/custom_drawer.dart';


// ============================================================================
// 🏠 HomePage
// ============================================================================
//
// Uygulamanın ana ekranını temsil eden StatefulWidget sınıfıdır.
//
// StatefulWidget kullanılmasının nedeni, kullanıcı etkileşimlerine ve
// asenkron işlemlere bağlı olarak ekran içeriğinin değişmesidir.
//
// Örneğin:
//
// • CSV verisinin yüklenmesi
// • Arama alanının açılması veya kapatılması
// • Filtre seçiminin değiştirilmesi
// • Film posterinin yüklenmesi
// • IMDb bilgilerinin güncellenmesi
//
// Bu işlemler sonucunda ekranın ilgili bölümleri yeniden oluşturulur.
//
// ============================================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  /// =========================================================================
  /// 🏗 createState()
  /// =========================================================================
  ///
  /// HomePage widget'ına ait durum nesnesini oluşturur.
  ///
  /// Ekranın yaşam döngüsü boyunca kullanılacak değişkenler, controller
  /// nesneleri ve yardımcı metotlar _HomePageState içerisinde tutulur.
  ///
  /// Flutter, oluşturulan State nesnesinin yaşam döngüsünü yönetir.
  ///
  /// =========================================================================
  @override
  State<HomePage> createState() => _HomePageState();
}


// ============================================================================
// 🧠 _HomePageState
// ============================================================================
//
// Ana ekranın değişebilen verilerini ve kullanıcı etkileşimlerini yönetir.
//
// Bu sınıf içerisinde:
//
// • Arama kontrolcüsü
// • Ham veri listeleri
// • Filtrelenmiş veri listeleri
// • Yükleme durumu
// • Filtre bilgileri
// • Asenkron veri yükleme metotları
// • Sayfa yönlendirme işlemleri
//
// bulunmaktadır.
//
// ============================================================================

class _HomePageState extends State<HomePage> {
  // ==========================================================================
  // 🏷 Log etiketi
  // ==========================================================================
  //
  // Bu dosya içerisinden üretilen log kayıtlarının konsolda kolayca
  // ayırt edilebilmesini sağlar.
  //
  // Örnek konsol çıktısı:
  // [home_page] 📜 CSV dosyası yüklendi.
  //
  static const String tag = "home_page";

  // ==========================================================================
  // 🔎 Arama kontrolcüsü
  // ==========================================================================
  //
  // CustomAppBar içerisindeki arama TextField widget'ını kontrol eder.
  //
  // Kullanım amaçları:
  //
  // • Arama alanındaki metne erişmek
  // • Arama alanını programatik olarak temizlemek
  // • Arama alanının içeriğini kontrol etmek
  //
  // Bu controller, sayfa kapatıldığında dispose() içerisinde temizlenir.
  //
  final TextEditingController _searchController = TextEditingController();

  // ==========================================================================
  // 📦 Ham veri listeleri
  // ==========================================================================
  //
  // CSV dosyasından ayrıştırılan tüm kayıtlar burada tutulur.
  //
  // Arama ve filtreleme işlemleri sırasında bu listelerin içerikleri
  // filtrelenerek eksiltilmez.
  //
  // Böylece kullanıcı filtre değiştirdiğinde veya arama alanını
  // temizlediğinde tüm verilere tekrar erişilebilir.
  //

  /// CSV dosyasından okunan tüm filmler.
  List<NetflixItem> allMovies = [];

  /// CSV dosyasından oluşturulan tüm dizi, sezon ve bölüm grupları.
  List<SeriesGroup> allSeries = [];

  // ==========================================================================
  // 🎯 Filtrelenmiş veri listeleri
  // ==========================================================================
  //
  // Arama ve filtreleme işlemleri sonucunda ekranda gösterilecek
  // kayıtlar burada tutulur.
  //
  // Bu listeler WatchlistFilterEngine tarafından üretilir ve
  // CustomBody widget'ına gönderilir.
  //

  /// Ekranda gösterilecek film listesi.
  List<NetflixItem> movies = [];

  /// Ekranda gösterilecek dizi listesi.
  List<SeriesGroup> series = [];

  // ==========================================================================
  // ⏳ Kullanıcı arayüzü durum değişkenleri
  // ==========================================================================

  /// CSV verisinin yüklenme durumunu belirtir.
  ///
  /// true  → Yükleme göstergesi görünür.
  /// false → Film ve dizi listeleri gösterilir.
  bool loading = true;

  /// AppBar içerisindeki arama alanının görünürlüğünü kontrol eder.
  bool _isSearchVisible = false;

  /// Kullanıcının arama alanına yazdığı güncel metni saklar.
  String searchQuery = "";

  /// Kullanıcı tarafından seçilen aktif filtreyi saklar.
  ///
  /// Uygulama ilk açıldığında tüm kayıtlar gösterilir.
  FilterOption filter = FilterOption.all;

  /// Uygulamanın versiyon bilgisini saklar.
  ///
  /// PackageInfo üzerinden alınır ve CustomDrawer içerisinde gösterilir.
  String appVersion = '';

  // ==========================================================================
  // 🚀 initState()
  // ==========================================================================
  //
  // HomePage ilk kez oluşturulduğunda Flutter tarafından çağrılır.
  //
  // Bu metot içerisinde uygulamanın başlangıç işlemleri gerçekleştirilir.
  //
  // Başlatılan işlemler:
  //
  // 1️⃣ _logDeviceInfo()
  //    Android cihaz bilgilerini konsola yazar.
  //
  // 2️⃣ _getAppVersion()
  //    Uygulamanın mevcut versiyon bilgisini alır.
  //
  // 3️⃣ _prepareDownloadDirectory()
  //    Yedekleme ve paylaşım için Download klasörünü hazırlar.
  //
  // 4️⃣ loadData()
  //    Netflix CSV dosyasını okuyarak film ve dizileri oluşturur.
  //
  // Önemli:
  // initState() metodu async olarak tanımlanmaz.
  // Asenkron işlemler ilgili yardımcı metotlar üzerinden başlatılır.
  //
  // Tema yönetimi main.dart içerisinde Provider tarafından yapıldığı için
  // burada ayrıca tema başlatma işlemi yapılmaz.
  //
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _logDeviceInfo();
    _getAppVersion();
    _prepareDownloadDirectory();
    loadData();
  }

  // ==========================================================================
  // 🧹 dispose()
  // ==========================================================================
  //
  // HomePage widget'ı kalıcı olarak widget ağacından kaldırıldığında
  // Flutter tarafından çağrılır.
  //
  // TextEditingController tarafından kullanılan kaynakların serbest
  // bırakılmasını sağlar.
  //
  // Bu işlem:
  //
  // • Gereksiz bellek kullanımını önler.
  // • Controller'a bağlı dinleyicilerin temizlenmesini sağlar.
  // • Kullanılmayan kaynakların tutulmasını engeller.
  //
  // ThemeProvider burada dispose edilmez.
  // ThemeProvider'ın yaşam döngüsünü main.dart içerisindeki
  // ChangeNotifierProvider yönetir.
  //
  // ==========================================================================

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  // ==========================================================================
  // 📦 _getAppVersion()
  // ==========================================================================
  //
  // package_info_plus paketini kullanarak uygulamanın cihaz üzerinde
  // yüklü olan versiyon bilgisini alır.
  //
  // Örneğin pubspec.yaml içerisinde:
  //
  // version: 2.7.0+1
  //
  // şeklinde bir tanım varsa info.version değeri "2.7.0" olacaktır.
  //
  // Elde edilen bilgi appVersion değişkenine atanarak CustomDrawer
  // içerisindeki versiyon alanında gösterilir.
  //
  // mounted kontrolü:
  //
  // Versiyon bilgisi asenkron olarak alındığı için işlem tamamlanmadan
  // sayfa kapatılmış olabilir.
  //
  // Bu durumda setState() çağrılmasını önlemek amacıyla mounted
  // kontrolü yapılır.
  //
  // ==========================================================================

  Future<void> _getAppVersion() async {
    final info = await PackageInfo.fromPlatform();

    if (!mounted) return;

    setState(() {
      appVersion = 'Versiyon: ${info.version}';
    });
  }

  // ==========================================================================
  // 📱 _logDeviceInfo()
  // ==========================================================================
  //
  // device_info_plus paketini kullanarak Android cihazına ait
  // teknik bilgileri alır ve konsola yazar.
  //
  // Alınan bilgiler:
  //
  // • Cihaz modeli
  // • Android işletim sistemi sürümü
  // • Android API seviyesi
  //
  // Bu bilgiler özellikle aşağıdaki durumlarda faydalıdır.
  //
  // • Gerçek cihaz ile emülatör arasındaki farklılıkları incelemek
  // • Android sürümüne bağlı izin sorunlarını araştırmak
  // • Depolama erişimi problemlerini analiz etmek
  // • Cihaza özgü hataları tespit etmek
  //
  // logLine sabiti, konsol çıktılarının daha kolay okunabilmesi
  // amacıyla ayırıcı çizgi olarak kullanılır.
  //
  // ==========================================================================

  Future<void> _logDeviceInfo() async {
    final plugin = DeviceInfoPlugin();
    final android = await plugin.androidInfo;

    log(logLine, name: tag);

    log("📱 Cihaz: ${android.model}", name: tag);

    log(
      "🧩 Android Sürüm: ${android.version.release}",
      name: tag,
    );

    log(
      "🛠 API: ${android.version.sdkInt}",
      name: tag,
    );

    log(logLine, name: tag);
  }

  // ==========================================================================
  // 📂 _prepareDownloadDirectory()
  // ==========================================================================
  //
  // Uygulamanın yedekleme ve paylaşım işlemlerinde kullanacağı
  // Download/{appName} klasörünü hazırlamaya çalışır.
  //
  // Klasör oluşturma ve izin kontrolü işlemleri
  // download_directory_helper.dart içerisindeki
  // prepareDownloadDirectory() fonksiyonu tarafından yönetilir.
  //
  // İşlem sonucunda:
  //
  // • Directory nesnesi dönerse klasör hazırdır.
  // • null dönerse klasör hazırlanamamıştır.
  //
  // Bu metot yalnızca klasör hazırlığını başlatır.
  // Uygulama açılışında otomatik yedek oluşturmaz.
  //
  // Yedek oluşturma işlemi kullanıcı Drawer içerisindeki
  // "Yedek Oluştur" seçeneğine dokunduğunda gerçekleştirilir.
  //
  // ==========================================================================

  Future<void> _prepareDownloadDirectory() async {
    final dir = await prepareDownloadDirectory(tag: tag);

    if (dir != null) {
      log(
        "📂 Download klasörü hazır: ${dir.path}",
        name: tag,
      );
    } else {
      log(
        "⚠️ Download klasörü hazırlanamadı.",
        name: tag,
      );
    }

    log(logLine, name: tag);
  }

  // ==========================================================================
  // 📜 loadData()
  // ==========================================================================
  //
  // Netflix izleme geçmişini içeren CSV dosyasını okur ve uygulamanın
  // kullanabileceği film ve dizi listelerini oluşturur.
  //
  // İşlem adımları:
  //
  // 1️⃣ CsvParser.parseCsvFast() çağrılır.
  //
  //    CSV dosyasının okunması ve ayrıştırılması CsvParser
  //    tarafından gerçekleştirilir.
  //
  // 2️⃣ Ayrıştırılan kayıtlar alınır.
  //
  //    parsed.movies → Film kayıtları
  //    parsed.series → Dizi, sezon ve bölüm kayıtları
  //
  // 3️⃣ Ham veriler allMovies ve allSeries listelerinde saklanır.
  //
  // 4️⃣ WatchlistFilterEngine kullanılarak mevcut arama metnine
  //    ve seçili filtreye uygun sonuçlar oluşturulur.
  //
  // 5️⃣ loading değeri false yapılır.
  //
  // 6️⃣ setState() ile kullanıcı arayüzü güncellenir.
  //
  // mounted kontrolü sayesinde CSV okunurken sayfa kapatılmışsa
  // kullanımdan kaldırılan State nesnesi güncellenmez.
  //
  // ==========================================================================

  Future<void> loadData() async {
    final parsed = await CsvParser.parseCsvFast();

    if (!mounted) return;

    log("📜 CSV dosyası yüklendi.", name: tag);
    log(logLine, name: tag);

    setState(() {
      // Tüm film ve dizi kayıtlarını sakla.
      allMovies = parsed.movies;
      allSeries = parsed.series;

      // İlk filtreleme sonuçlarını oluştur.
      _updateFilteredResults();

      // Yükleme göstergesini kapat.
      loading = false;
    });
  }

  // ==========================================================================
  // 🔄 _updateFilteredResults()
  // ==========================================================================
  //
  // Mevcut arama metni ve aktif filtreye göre ekranda gösterilecek
  // film ve dizi listelerini yeniden hesaplar.
  //
  // Filtreleme kuralları WatchlistFilterEngine içerisinde tutulur.
  //
  // Filtreleme motoruna gönderilen bilgiler:
  //
  // • searchQuery → Kullanıcının arama metni
  // • filter      → Seçilen filtre seçeneği
  // • allMovies   → Tüm filmler
  // • allSeries   → Tüm diziler
  //
  // Desteklenen filtreler:
  //
  // • FilterOption.all        → Tümü
  // • FilterOption.movies     → Filmler
  // • FilterOption.series     → Diziler
  // • FilterOption.last30days → Son 30 Gün
  //
  // Bu metot aşağıdaki işlemler sırasında çağrılır.
  //
  // • CSV verisi ilk kez yüklendiğinde
  // • Kullanıcı arama yaptığında
  // • Arama alanı kapatıldığında
  // • Kullanıcı filtre değiştirdiğinde
  //
  // ÖNEMLİ:
  //
  // Bu metodun içerisinde ayrıca setState() kullanılmaz.
  //
  // Metodu çağıran bölümler gerekli setState() işlemini gerçekleştirir.
  // Böylece iç içe setState() çağrıları önlenir ve ekran güncellemesi
  // tek noktadan gerçekleştirilir.
  //
  // ==========================================================================

  void _updateFilteredResults() {
    final result = WatchlistFilterEngine.apply(
      searchQuery: searchQuery,
      filter: filter,
      allMovies: allMovies,
      allSeries: allSeries,
    );

    movies = result.movies;
    series = result.series;
  }

  // ==========================================================================
  // 🔍 _toggleSearch()
  // ==========================================================================
  //
  // AppBar içerisindeki arama butonuna basıldığında çalışır.
  //
  // Arama alanı kapalıysa:
  //
  // • Arama alanını görünür hale getirir.
  //
  // Arama alanı açıksa:
  //
  // • Arama alanını kapatır.
  // • TextEditingController içerisindeki metni temizler.
  // • searchQuery değişkenini sıfırlar.
  // • Mevcut filtreye göre sonuçları yeniden hesaplar.
  //
  // Arama alanı kapatıldığında seçili filtre korunur.
  //
  // Örneğin kullanıcı "Filmler" filtresini seçmişse arama alanını
  // kapattığında yalnızca filmler gösterilmeye devam eder.
  //
  // ==========================================================================

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;

      if (!_isSearchVisible) {
        _searchController.clear();

        searchQuery = "";

        _updateFilteredResults();
      }
    });
  }

  // ==========================================================================
  // 🔎 _onSearchChanged()
  // ==========================================================================
  //
  // Kullanıcı arama alanına karakter yazdığında veya mevcut karakterleri
  // sildiğinde çağrılır.
  //
  // Parametre:
  //
  // • value → Arama alanındaki güncel metin
  //
  // İşlem sırası:
  //
  // 1️⃣ Yeni arama metni searchQuery değişkenine atanır.
  // 2️⃣ Filtreleme motoru yeniden çalıştırılır.
  // 3️⃣ Film ve dizi listeleri güncellenir.
  // 4️⃣ Güncel sonuçlar ekranda gösterilir.
  //
  // Arama işlemi mevcut filtre seçimiyle birlikte uygulanır.
  //
  // ==========================================================================

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;

      _updateFilteredResults();
    });
  }

  // ==========================================================================
  // 🎯 _onFilterSelected()
  // ==========================================================================
  //
  // Kullanıcının FilterChips içerisindeki filtre seçeneklerinden
  // birine dokunması sonucunda çağrılır.
  //
  // Parametre:
  //
  // • newFilter → Kullanıcının seçtiği yeni FilterOption değeri
  //
  // İşlem sırası:
  //
  // 1️⃣ Aktif filtre değiştirilir.
  // 2️⃣ Mevcut arama metni korunur.
  // 3️⃣ WatchlistFilterEngine yeniden çalıştırılır.
  // 4️⃣ Filtrelenmiş sonuçlar ekrana yansıtılır.
  //
  // Aktif olan filtre tekrar seçilirse gereksiz filtreleme ve
  // ekran güncellemesi yapılmaz.
  //
  // ==========================================================================

  void _onFilterSelected(FilterOption newFilter) {
    if (filter == newFilter) return;

    setState(() {
      filter = newFilter;

      _updateFilteredResults();
    });
  }

  // ==========================================================================
  // 📊 _openStatsPage()
  // ==========================================================================
  //
  // Kullanıcı AppBar içerisindeki istatistik ikonuna dokunduğunda
  // istatistik sayfasını açar.
  //
  // Sayfa yönlendirmesi Flutter'ın Navigator mekanizması üzerinden
  // gerçekleştirilir.
  //
  // Navigator.of(context).pushNamed() metodu main.dart içerisinde
  // tanımlanan '/stats' route'unu kullanır.
  //
  // Gönderilen parametreler:
  //
  // • movies → allMovies
  // • series → allSeries
  //
  // main.dart içerisindeki onGenerateRoute metodu bu parametreleri
  // RouteSettings.arguments üzerinden alarak StatsPage widget'ına
  // aktarır.
  //
  // Neden allMovies ve allSeries kullanılıyor?
  //
  // Kullanıcı ana ekranda arama yapmış veya filtre uygulamış olabilir.
  // İstatistiklerin tüm izleme geçmişini temsil etmesi için
  // filtrelenmemiş listeler gönderilir.
  //
  // Kullanıcı geri tuşuna bastığında HomePage mevcut arama ve
  // filtre durumuyla kullanılmaya devam eder.
  //
  // ==========================================================================

  void _openStatsPage() {
    Navigator.of(context).pushNamed<void>(
      '/stats',
      arguments: <String, dynamic>{
        'movies': allMovies,
        'series': allSeries,
      },
    );
  }

  // ==========================================================================
  // 🌐 loadOmdb()
  // ==========================================================================
  //
  // Kullanıcı bir filme dokunduğunda ilgili filmin OMDb bilgilerini
  // ihtiyaç halinde yükler.
  //
  // Parametre:
  //
  // • movie → Kullanıcının seçtiği NetflixItem nesnesi
  //
  // OMDb üzerinden alınabilen bilgiler:
  //
  // • originalTitle → Orijinal film adı
  // • year          → Yapım yılı
  // • genre         → Film türü
  // • rating        → IMDb puanı
  // • poster        → Film afişinin internet adresi
  // • type          → İçerik türü
  // • imdbId        → IMDb kimlik bilgisi
  //
  // Lazy loading yaklaşımı sayesinde uygulama açıldığında bütün
  // filmler için aynı anda API isteği gönderilmez.
  //
  // Verinin daha önce yüklenip yüklenmediğine OmdbLazyLoader
  // tarafından karar verilir.
  //
  // OMDb işlemi tamamlandığında ilgili NetflixItem nesnesinin
  // güncel bilgilerinin gösterilmesi için setState() çağrılır.
  //
  // Dizi OMDb işlemleri SeriesTile ve OmdbSeriesLoader tarafından
  // ayrıca yönetilmektedir.
  //
  // ==========================================================================

  Future<void> loadOmdb(NetflixItem movie) async {
    await OmdbLazyLoader.loadOmdbIfNeeded(movie);

    if (!mounted) return;

    setState(() {});
  }

  // ==========================================================================
  // 🏗 build()
  // ==========================================================================
  //
  // Ana ekranın kullanıcı arayüzünü oluşturur.
  //
  // Ana bileşenler:
  //
  // 1️⃣ SafeArea
  //    İçeriğin cihazın sistem çubukları ve ekran kesitleriyle
  //    çakışmasını önlemeye yardımcı olur.
  //
  // 2️⃣ Scaffold
  //    Ana sayfanın temel ekran yerleşimini oluşturur.
  //
  // 3️⃣ CustomAppBar
  //    Arama, istatistik ve tema değiştirme işlemlerini içerir.
  //
  // 4️⃣ CustomDrawer
  //    Yedekleme, paylaşım ve uygulama bilgilerini içerir.
  //
  // 5️⃣ CustomBody
  //    Filtre seçeneklerini, film ve dizi listelerini gösterir.
  //
  // --------------------------------------------------------------------------
  // 🎨 Tema kontrolü
  // --------------------------------------------------------------------------
  //
  // Theme.of(context).brightness kullanılarak uygulamanın aktif
  // tema modu belirlenir.
  //
  // Aydınlık mod:
  // • cardLightColor arka plan rengi kullanılır.
  //
  // Karanlık mod:
  // • Scaffold aktif temanın varsayılan arka plan rengini kullanır.
  //
  // Provider üzerinden tema değiştirildiğinde Theme.of(context)
  // bağımlılığı sayesinde bu widget da güncellenir.
  //
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // Aktif tema aydınlık mı?
    final isLightTheme =
        Theme.of(context).brightness == Brightness.light;

    return SafeArea(
      child: Scaffold(
        // --------------------------------------------------------------------
        // 🎨 Ana ekran arka plan rengi
        // --------------------------------------------------------------------
        backgroundColor: isLightTheme ? cardLightColor : null,

        // --------------------------------------------------------------------
        // 🔵 CustomAppBar
        // --------------------------------------------------------------------
        //
        // Arama alanının görünürlüğünü ve kullanıcı etkileşimlerini
        // ilgili metotlara yönlendirir.
        //
        // Tema değiştirme işlemi CustomAppBar içerisinden
        // ThemeProvider kullanılarak gerçekleştirilir.
        //
        appBar: CustomAppBar(
          isSearchVisible: _isSearchVisible,
          onSearchPressed: _toggleSearch,
          onStatsPressed: _openStatsPage,
          searchController: _searchController,
          onSearchChanged: _onSearchChanged,
        ),

        // --------------------------------------------------------------------
        // 🔵 CustomDrawer
        // --------------------------------------------------------------------
        //
        // Drawer içerisindeki işlemlerde kullanılmak üzere uygulama
        // versiyonu ve filtrelenmemiş veri listeleri gönderilir.
        //
        drawer: CustomDrawer(
          appVersion: appVersion,
          allMovies: allMovies,
          allSeries: allSeries,
        ),

        // --------------------------------------------------------------------
        // 🔵 CustomBody
        // --------------------------------------------------------------------
        //
        // Kullanıcıya gösterilecek film ve dizi listelerini içerir.
        //
        // Buraya filtreleme sonucunda elde edilen movies ve series
        // listeleri gönderilir.
        //
        // Kullanıcı filtre değiştirdiğinde _onFilterSelected(),
        // filme dokunduğunda ise loadOmdb() çalıştırılır.
        //
        body: CustomBody(
          loading: loading,
          movies: movies,
          series: series,
          filter: filter,
          onFilterSelected: _onFilterSelected,
          onMovieTap: loadOmdb,
        ),
      ),
    );
  }
}