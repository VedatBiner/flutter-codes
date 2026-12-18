// 📁 lib/widgets/custom_app_bar.dart
//
// ============================================================================
// 🧩 CustomAppBar – Uygulamanın Üst AppBar Bileşeni
// ============================================================================
//
// Bu dosya, HomePage üzerinde kullanılan üst AppBar bileşenini
// tek bir yerde toplar.
//
// Uygulama başlığı, arama işlemleri, istatistik sayfasına geçiş ve
// tema değiştirme işlemleri bu widget üzerinden gerçekleştirilir.
//
// Amaç, HomePage içerisindeki AppBar kodunun karmaşıklığını azaltmak,
// tekrar kullanılabilir ve kolay yönetilebilir bir üst bar oluşturmaktır.
//
// ---------------------------------------------------------------------------
// 🔹 Bu AppBar neleri yapar?
// ---------------------------------------------------------------------------
// 1️⃣ Uygulama başlığını gösterir (“Netflix Watchlist”).
//
// 2️⃣ Arama ikonuna basıldığında arama alanının açılmasını veya
//    kapatılmasını sağlar.
//
// 3️⃣ İstatistik ikonuna basıldığında StatsPage sayfasına geçişi
//    tetikler.
//
// 4️⃣ Tema ikonuna basıldığında ThemeProvider üzerinden açık ve
//    karanlık tema arasında geçiş yapılmasını sağlar.
//
// 5️⃣ Arama alanı açıkken kullanıcının yazdığı metni HomePage
//    widget'ına callback aracılığıyla iletir.
//
// 6️⃣ Aktif temaya göre arama alanının arka plan rengini,
//    yazı rengini ve tema değiştirme ikonunu belirler.
//
// ---------------------------------------------------------------------------
// 🧠 Mimari Yapı
// ---------------------------------------------------------------------------
// Bu widget içerisinde doğrudan veri filtreleme veya sayfa yönlendirme
// işlemleri gerçekleştirilmez.
//
// Sorumluluklar aşağıdaki şekilde dağıtılmıştır.
//
// • CustomAppBar
//   Kullanıcı arayüzünü oluşturur ve etkileşimleri algılar.
//
// • HomePage
//   Arama alanının görünürlüğünü, arama metnini, filtreleme işlemlerini
//   ve istatistik sayfasına yönlendirmeyi yönetir.
//
// • ThemeProvider
//   Uygulamanın açık ve karanlık tema bilgisini yönetir.
//
// • main.dart
//   ThemeProvider tarafından bildirilen tema değişikliğini MaterialApp
//   üzerinden uygulamanın tamamına yansıtır.
//
// ---------------------------------------------------------------------------
// 🎨 Provider ile Tema Yönetimi
// ---------------------------------------------------------------------------
// Uygulamanın tema yönetimi Provider paketi ile gerçekleştirilmektedir.
//
// ThemeProvider nesnesi main.dart içerisinde ChangeNotifierProvider
// aracılığıyla uygulamanın kullanımına sunulur.
//
// CustomAppBar içindeki tema değiştirme butonuna basıldığında:
//
// 1️⃣ context.read<ThemeProvider>() ile mevcut Provider nesnesine erişilir.
//
// 2️⃣ ThemeProvider içerisindeki toggleTheme() metodu çağrılır.
//
// 3️⃣ ThemeProvider mevcut tema bilgisini değiştirir.
//
// 4️⃣ notifyListeners() ile değişiklik dinleyicilere bildirilir.
//
// 5️⃣ main.dart içerisindeki Consumer güncellenir.
//
// 6️⃣ MaterialApp yeni tema modunu uygular.
//
// 7️⃣ Theme.of(context) kullanan widget'lar yeni temaya göre güncellenir.
//
// ---------------------------------------------------------------------------
// 🔹 Neden StatelessWidget + PreferredSizeWidget?
// ---------------------------------------------------------------------------
// • Scaffold.appBar, kendisine verilen widget'ın tercih edilen yüksekliğini
//   bilmek ister.
//
// • PreferredSizeWidget sayesinde arama alanı açıldığında ihtiyaç duyulan
//   ek yükseklik Scaffold'a bildirilir.
//
// • CustomAppBar kendi içerisinde değişken bir durum saklamaz.
//
// • Arama alanının görünürlüğü HomePage tarafından yönetilir.
//
// • Tema bilgisi ThemeProvider tarafından yönetilir.
//
// • Bu nedenle StatefulWidget kullanılmasına ihtiyaç yoktur.
//
// ---------------------------------------------------------------------------
// 🔹 Dışarıdan beklediği parametreler
// ---------------------------------------------------------------------------
// • isSearchVisible
//   Arama alanının açık veya kapalı olduğunu belirtir.
//
// • onSearchPressed
//   Arama ikonuna basıldığında çalıştırılacak metottur.
//
// • onStatsPressed
//   İstatistik ikonuna basıldığında çalıştırılacak metottur.
//
// • searchController
//   Arama alanındaki metni kontrol eden TextEditingController nesnesidir.
//
// • onSearchChanged
//   Kullanıcı arama metnini değiştirdiğinde çalıştırılacak metottur.
//
// ---------------------------------------------------------------------------
// 📌 Kullanım Alanı
// ---------------------------------------------------------------------------
// lib/screens/home_page.dart
//
// appBar: CustomAppBar(
//   isSearchVisible: _isSearchVisible,
//   onSearchPressed: _toggleSearch,
//   onStatsPressed: _openStatsPage,
//   searchController: _searchController,
//   onSearchChanged: _onSearchChanged,
// ),
//
// ============================================================================


// 📌 Flutter ve Provider paketleri
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// 📌 Uygulama sabitleri
import '../constants/color_constants.dart';
import '../constants/text_constants.dart';

// 📌 Tema yönetimi
import '../providers/theme_provider.dart';


// ============================================================================
// 🧩 CustomAppBar
// ============================================================================
//
// Uygulamanın ana ekranında kullanılan özel AppBar bileşenidir.
//
// StatelessWidget sınıfından türetilmiştir.
//
// PreferredSizeWidget arayüzünü uygulayarak Scaffold içerisinde doğrudan
// appBar olarak kullanılabilmesini sağlar.
//
// Arama alanının açık veya kapalı olmasına göre yüksekliğini
// dinamik olarak hesaplar.
//
// ============================================================================

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// =========================================================================
  /// 📏 Arama alanı yüksekliği
  /// =========================================================================
  ///
  /// AppBar altında gösterilen arama bölümünün toplam yüksekliğidir.
  ///
  /// Bu değer hem bottom içerisindeki PreferredSize widget'ında hem de
  /// preferredSize getter'ında kullanılmaktadır.
  ///
  /// Aynı değerin iki farklı yerde sabit olarak yazılması yerine tek bir
  /// sabit üzerinden yönetilmesi sağlanmıştır.
  ///
  /// Böylece ileride arama alanının yüksekliği değiştirilmek istendiğinde
  /// yalnızca bu değerin değiştirilmesi yeterli olacaktır.
  ///
  /// =========================================================================
  static const double _searchBarHeight = 56.0;

  /// =========================================================================
  /// 🔎 Arama alanının açık veya kapalı olma durumu
  /// =========================================================================
  ///
  /// Bu değer HomePage içerisinde tutulur.
  ///
  /// true olması durumunda AppBar altında arama TextField widget'ı
  /// görüntülenir.
  ///
  /// false olması durumunda arama alanı gizlenir ve AppBar normal
  /// yüksekliğine döner.
  ///
  /// CustomAppBar yalnızca kendisine gönderilen bu değere göre
  /// görünürlük kararı verir.
  ///
  /// =========================================================================
  final bool isSearchVisible;

  /// =========================================================================
  /// 🔍 onSearchPressed
  /// =========================================================================
  ///
  /// Kullanıcı arama ikonuna dokunduğunda çağrılacak callback metodudur.
  ///
  /// HomePage içerisindeki _toggleSearch() metoduna bağlanır.
  ///
  /// Bu callback aracılığıyla:
  ///
  /// • Arama alanı açılır.
  /// • Arama alanı kapatılır.
  /// • Gerektiğinde arama metni temizlenir.
  /// • Filtrelenmiş sonuçlar yeniden hesaplanır.
  ///
  /// Arama alanının durum yönetimi HomePage tarafından gerçekleştirilir.
  ///
  /// =========================================================================
  final VoidCallback onSearchPressed;

  /// =========================================================================
  /// 📊 onStatsPressed
  /// =========================================================================
  ///
  /// Kullanıcı istatistik ikonuna dokunduğunda çağrılacak callback
  /// metodudur.
  ///
  /// HomePage içerisindeki _openStatsPage() metoduna bağlanır.
  ///
  /// İstatistik sayfasına yönlendirme işlemi Navigator kullanılarak
  /// HomePage içerisinde gerçekleştirilir.
  ///
  /// Böylece CustomAppBar'ın film ve dizi listelerine veya sayfa
  /// yönlendirme detaylarına erişmesine gerek kalmaz.
  ///
  /// =========================================================================
  final VoidCallback onStatsPressed;

  /// =========================================================================
  /// ⌨️ searchController
  /// =========================================================================
  ///
  /// Arama alanında kullanılan TextEditingController nesnesidir.
  ///
  /// HomePage tarafından oluşturulur ve CustomAppBar'a parametre olarak
  /// gönderilir.
  ///
  /// Kullanım amaçları:
  ///
  /// • Arama alanındaki metni kontrol etmek.
  /// • Arama kapatıldığında metni temizlemek.
  /// • Gerektiğinde arama metnine programatik olarak erişmek.
  ///
  /// Controller HomePage içerisinde oluşturulduğu için dispose()
  /// işlemi de HomePage tarafından gerçekleştirilir.
  ///
  /// =========================================================================
  final TextEditingController searchController;

  /// =========================================================================
  /// ✍️ onSearchChanged
  /// =========================================================================
  ///
  /// Kullanıcı arama alanına karakter yazdığında veya karakter
  /// sildiğinde çağrılır.
  ///
  /// Güncel arama metni String olarak HomePage'e gönderilir.
  ///
  /// HomePage içerisindeki _onSearchChanged() metodu gelen değeri
  /// searchQuery değişkenine aktarır ve filtreleme işlemini başlatır.
  ///
  /// Filtreleme işlemi WatchlistFilterEngine tarafından gerçekleştirilir.
  ///
  /// =========================================================================
  final ValueChanged<String> onSearchChanged;

  /// =========================================================================
  /// 🏗 CustomAppBar Constructor
  /// =========================================================================
  ///
  /// CustomAppBar widget'ını oluşturmak için gerekli parametreleri alır.
  ///
  /// Tüm parametreler required olarak tanımlanmıştır.
  ///
  /// Böylece widget oluşturulurken gerekli callback veya controller
  /// nesnelerinden herhangi birinin unutulması engellenir.
  ///
  /// Tema bilgisi ayrıca constructor üzerinden alınmaz.
  /// Aktif tema Theme.of(context) üzerinden okunur.
  ///
  /// =========================================================================
  const CustomAppBar({
    super.key,
    required this.isSearchVisible,
    required this.onSearchPressed,
    required this.onStatsPressed,
    required this.searchController,
    required this.onSearchChanged,
  });

  // ==========================================================================
  // 🎨 _toggleTheme()
  // ==========================================================================

  /// Kullanıcı tema değiştirme ikonuna dokunduğunda çalışır.
  ///
  /// Provider paketi aracılığıyla uygulamanın mevcut ThemeProvider
  /// nesnesine erişir ve toggleTheme() metodunu çağırır.
  ///
  /// İşlem sırası:
  ///
  /// 1️⃣ Widget ağacındaki ThemeProvider nesnesi bulunur.
  ///
  /// 2️⃣ ThemeProvider içerisindeki toggleTheme() metodu çalıştırılır.
  ///
  /// 3️⃣ Açık tema aktifse karanlık temaya geçilir.
  ///
  /// 4️⃣ Karanlık tema aktifse açık temaya geçilir.
  ///
  /// 5️⃣ notifyListeners() aracılığıyla tema değişikliği bildirilir.
  ///
  /// Neden `context.read<ThemeProvider>()` kullanıyoruz?
  ///
  /// Bu metot yalnızca tema değiştirme komutunu göndermek için kullanılır.
  /// Provider içerisindeki değişiklikleri doğrudan dinlemesine gerek yoktur.
  ///
  /// Aktif temanın görünüm üzerindeki etkisi Theme.of(context)
  /// aracılığıyla takip edilmektedir.
  ///
  /// Bu nedenle burada ayrıca Consumer, context.watch() veya setState()
  /// kullanılmasına ihtiyaç duyulmaz.
  ///
  /// =========================================================================
  void _toggleTheme(BuildContext context) {
    context.read<ThemeProvider>().toggleTheme();
  }

  // ==========================================================================
  // 🔍 _buildSearchField()
  // ==========================================================================

  /// AppBar altında gösterilecek arama alanını oluşturur.
  ///
  /// Bu metot arama TextField widget'ının görünümünü ve yerleşimini
  /// tek bir noktada yönetmek amacıyla oluşturulmuştur.
  ///
  /// Parametre:
  ///
  /// • isDarkMode → Uygulamanın karanlık temada çalışıp çalışmadığı.
  ///
  /// Arama alanının özellikleri:
  ///
  /// • autofocus
  ///   Arama alanı açıldığında otomatik olarak odaklanmasını sağlar.
  ///
  /// • controller
  ///   HomePage tarafından yönetilen arama kontrolcüsünü kullanır.
  ///
  /// • onChanged
  ///   Kullanıcının yazdığı metni HomePage'e iletir.
  ///
  /// • textInputAction
  ///   Sanal klavyede arama aksiyonunun gösterilmesini sağlar.
  ///
  /// • enabledBorder
  ///   Arama alanı odakta değilken kullanılacak çerçeveyi belirler.
  ///
  /// • focusedBorder
  ///   Arama alanı odaktayken kullanılacak çerçeveyi belirler.
  ///
  /// Tema uyumluluğu:
  ///
  /// Aydınlık modda beyaz arka plan ve siyah yazı kullanılır.
  ///
  /// Karanlık modda koyu arka plan ve beyaz yazı kullanılır.
  ///
  /// Böylece her iki tema modunda da arama metninin ve yönlendirme
  /// yazısının okunabilir olması sağlanır.
  ///
  /// Dönen değer:
  ///
  /// PreferredSizeWidget olarak AppBar'ın bottom alanına yerleştirilen
  /// arama bileşenini döndürür.
  ///
  /// =========================================================================
  PreferredSizeWidget _buildSearchField(bool isDarkMode) {
    // ------------------------------------------------------------------------
    // 🎨 Aktif temaya göre arama alanı renklerini belirle
    // ------------------------------------------------------------------------

    final backgroundColor = isDarkMode
        ? const Color(0xFF303030)
        : Colors.white;

    final textColor = isDarkMode
        ? Colors.white
        : Colors.black;

    final hintColor = isDarkMode
        ? Colors.white70
        : Colors.black54;

    final searchIconColor = isDarkMode
        ? Colors.white70
        : Colors.black54;

    // ------------------------------------------------------------------------
    // 🔲 Arama alanının ortak çerçeve tasarımı
    // ------------------------------------------------------------------------
    //
    // enabledBorder ve focusedBorder aynı tasarıma sahip olduğu için
    // ortak bir OutlineInputBorder nesnesi kullanılmaktadır.
    //

    final searchBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: menuColor,
        width: 2.0,
      ),
    );

    return PreferredSize(
      preferredSize: const Size.fromHeight(_searchBarHeight),

      child: SizedBox(
        height: _searchBarHeight,

        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 4,
          ),

          child: TextField(
            // HomePage tarafından yönetilen controller.
            controller: searchController,

            // Arama alanı açıldığında otomatik odaklan.
            autofocus: true,

            // Klavyede arama aksiyonunu göster.
            textInputAction: TextInputAction.search,

            // Kullanıcının yazdığı metnin görünümü.
            style: TextStyle(
              color: textColor,
              fontSize: 16,
            ),

            // Metin imlecinin rengi.
            cursorColor: textColor,

            // ----------------------------------------------------------------
            // 🎨 Arama alanının görsel özellikleri
            // ----------------------------------------------------------------
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 10.0,
              ),

              // Arka plan rengini aktif hale getir.
              filled: true,

              // Temaya uygun arka plan rengi.
              fillColor: backgroundColor,

              // Kullanıcıya gösterilecek yönlendirme metni.
              hintText: "Ara (Dizi, Film, Bölüm)...",

              // Yönlendirme metninin rengi.
              hintStyle: TextStyle(
                color: hintColor,
              ),

              // Arama alanının sol tarafındaki ikon.
              prefixIcon: Icon(
                Icons.search,
                color: searchIconColor,
              ),

              // Normal durumdaki çerçeve.
              enabledBorder: searchBorder,

              // Odaklanılan durumdaki çerçeve.
              focusedBorder: searchBorder,
            ),

            // Kullanıcının yazdığı metni HomePage'e gönder.
            onChanged: onSearchChanged,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 🏗 build()
  // ==========================================================================

  /// CustomAppBar widget'ının kullanıcı arayüzünü oluşturur.
  ///
  /// AppBar içerisinde aşağıdaki bileşenler bulunmaktadır.
  ///
  /// 1️⃣ Drawer ikonu
  ///
  ///    Scaffold tarafından otomatik olarak eklenen Drawer ikonunun
  ///    rengi iconTheme üzerinden belirlenir.
  ///
  /// 2️⃣ Uygulama başlığı
  ///
  ///    "Netflix Watchlist" metnini appBarTitleText stilini kullanarak
  ///    görüntüler.
  ///
  /// 3️⃣ Arama butonu
  ///
  ///    Kullanıcının arama alanını açmasını veya kapatmasını sağlar.
  ///
  /// 4️⃣ İstatistik butonu
  ///
  ///    HomePage içerisindeki istatistik sayfasına geçiş metodunu
  ///    tetikler.
  ///
  /// 5️⃣ Tema değiştirme butonu
  ///
  ///    ThemeProvider üzerinden açık ve karanlık tema arasında
  ///    geçiş yapılmasını sağlar.
  ///
  /// 6️⃣ Arama alanı
  ///
  ///    isSearchVisible değeri true olduğunda AppBar altında ikinci
  ///    bir satır olarak görüntülenir.
  ///
  /// Tema değişiklikleri:
  ///
  /// Theme.of(context).brightness ile uygulamanın aktif tema modu
  /// belirlenir.
  ///
  /// Tema değiştirildiğinde Flutter, tema bilgisine bağımlı olan bu
  /// widget'ı yeniden oluşturarak renklerin ve ikonların güncellenmesini
  /// sağlar.
  ///
  /// =========================================================================
  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // 🎨 Aktif tema bilgisini al
    // ------------------------------------------------------------------------

    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      // ----------------------------------------------------------------------
      // ☰ Drawer (hamburger menü) ikon rengi
      // ----------------------------------------------------------------------

      iconTheme: IconThemeData(
        color: drawerMenuTitleText.color,
      ),

      // ----------------------------------------------------------------------
      // 🎬 Uygulama başlığı
      // ----------------------------------------------------------------------

      title: Text(
        "Netflix Watchlist",
        style: appBarTitleText,
      ),

      // ----------------------------------------------------------------------
      // 🔘 AppBar sağ tarafındaki işlem butonları
      // ----------------------------------------------------------------------

      actions: [
        // --------------------------------------------------------------------
        // 🔍 ARAMA BUTONU
        // --------------------------------------------------------------------
        //
        // Arama alanı kapalıysa büyüteç ikonu gösterilir.
        // Arama alanı açıksa kapatma ikonu gösterilir.
        //
        // Kullanıcı butona dokunduğunda HomePage içerisindeki
        // _toggleSearch() metodu çalıştırılır.
        //

        IconButton(
          icon: Icon(
            isSearchVisible ? Icons.close : Icons.search,
            color: drawerMenuTitleText.color,
          ),
          tooltip: isSearchVisible ? "Aramayı Kapat" : "Ara",
          onPressed: onSearchPressed,
        ),

        // --------------------------------------------------------------------
        // 📊 İSTATİSTİK SAYFASI BUTONU
        // --------------------------------------------------------------------
        //
        // Kullanıcı bu butona dokunduğunda HomePage içerisindeki
        // _openStatsPage() metodu çalıştırılır.
        //
        // Film ve dizi listeleri HomePage tarafından Navigator
        // aracılığıyla StatsPage sayfasına gönderilir.
        //

        IconButton(
          icon: Icon(
            Icons.bar_chart,
            color: drawerMenuTitleText.color,
          ),
          tooltip: "İstatistikler",
          onPressed: onStatsPressed,
        ),

        // --------------------------------------------------------------------
        // 🌙 TEMA DEĞİŞTİRME BUTONU
        // --------------------------------------------------------------------
        //
        // Aktif tema aydınlıksa:
        // • Ay ikonu gösterilir.
        // • Kullanıcı karanlık temaya geçebilir.
        //
        // Aktif tema karanlıksa:
        // • Güneş ikonu gösterilir.
        // • Kullanıcı aydınlık temaya geçebilir.
        //
        // Butona dokunulduğunda _toggleTheme() metodu çalıştırılır.
        // Bu metot Provider üzerinden tema değişikliğini gerçekleştirir.
        //

        IconButton(
          icon: Icon(
            isDarkMode ? Icons.light_mode : Icons.dark_mode,
            color: drawerMenuTitleText.color,
          ),

          tooltip: isDarkMode
              ? "Aydınlık Temaya Geç"
              : "Karanlık Temaya Geç",

          onPressed: () => _toggleTheme(context),
        ),
      ],

      // ----------------------------------------------------------------------
      // 🔽 AppBar altındaki arama alanı
      // ----------------------------------------------------------------------
      //
      // isSearchVisible true olduğunda _buildSearchField() çağrılarak
      // arama alanı oluşturulur.
      //
      // false olduğunda bottom alanına null gönderilir ve arama alanı
      // tamamen kaldırılır.
      //

      bottom: isSearchVisible
          ? _buildSearchField(isDarkMode)
          : null,
    );
  }

  // ==========================================================================
  // 📏 preferredSize
  // ==========================================================================

  /// Scaffold içerisinde kullanılacak AppBar'ın tercih edilen toplam
  /// yüksekliğini hesaplar.
  ///
  /// PreferredSizeWidget arayüzünün uygulanması nedeniyle bu getter'ın
  /// tanımlanması gerekmektedir.
  ///
  /// İki farklı durum bulunmaktadır.
  ///
  /// 1️⃣ Arama alanı kapalı olduğunda
  ///
  ///    AppBar standart toolbar yüksekliğini kullanır.
  ///
  ///    kToolbarHeight = 56.0
  ///
  /// 2️⃣ Arama alanı açık olduğunda
  ///
  ///    Standart toolbar yüksekliğine arama alanının yüksekliği eklenir.
  ///
  ///    kToolbarHeight + _searchBarHeight
  ///
  ///    56.0 + 56.0 = 112.0
  ///
  /// Arama alanının yüksekliği _searchBarHeight sabiti üzerinden
  /// yönetildiği için bottom alanı ile toplam AppBar yüksekliği
  /// birbiriyle uyumlu kalır.
  ///
  /// Bu yükseklik değerleri sistem durum çubuğu için ayrılan alanı
  /// içermez.
  ///
  /// =========================================================================
  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight +
        (isSearchVisible ? _searchBarHeight : 0.0),
  );
}