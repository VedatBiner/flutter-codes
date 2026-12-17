// 📃 <----- home_page.dart ----->
//
// ============================================================================
// 🏠 HomePage – Kelimelik V3 Ana Ekranı
// ============================================================================
//
// Özellikler:
//
// • Alfabetik Accordion kelime listesi
// • Tarih bazlı kelime filtreleri
// • Tarih bazlı kelime istatistikleri
// • Debounce destekli arama
// • Provider ile kelime sayısı yönetimi
// • Provider ile aktif kelime kartı yönetimi
// • Drawer menüsü
// • Floating Action Button
// • JSON → SQLite veri aktarımı
// • Cihaz bilgileri
// • Uygulama versiyon bilgileri
// • Download klasörü yönetimi
//
// ============================================================================

// 📌 Dart hazır paketleri
import 'dart:async';
import 'dart:developer';

// 📌 Flutter hazır paketleri
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:provider/provider.dart';

// 📌 Yardımcı yüklemeler
import '../models/item_model.dart';
import '../constants/file_info.dart';
import '../utils/download_directory_helper.dart';
import '../db/db_helper.dart';
import '../providers/item_count_provider.dart';
import '../providers/active_word_card_provider.dart';
import '../utils/file_creator.dart';

// 📌 Widget'lar
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/custom_fab.dart';

// 📌 Ekranlar
import 'item_list.dart';

// ============================================================================
// 🏠 HOMEPAGE
// ============================================================================

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required String title,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

// ============================================================================
// 🧠 HOMEPAGE STATE
// ============================================================================

class _HomePageState extends State<HomePage> {

  // ==========================================================
  // 📌 SCAFFOLD KEY
  // ==========================================================

  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  // ==========================================================
  // 📚 VERİ LİSTELERİ
  // ==========================================================

  // Arama filtresi uygulanmış kelimeler
  List<Word> words = [];

  // SQLite veri tabanındaki bütün kelimeler
  List<Word> allWords = [];

  // ==========================================================
  // 🔎 ARAMA VE GÖRÜNÜM DURUMLARI
  // ==========================================================

  bool isSearching = false;

  bool isFihristMode = true;

  bool _suspendList = false;

  final TextEditingController searchController =
  TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  // Arama debounce timer
  Timer? _searchDebounce;

  // Arama başlatma timer
  Timer? _searchStartTimer;

  // ==========================================================
  // ℹ️ UYGULAMA BİLGİLERİ
  // ==========================================================

  String appVersion = '';

  static const tag = 'home_page';

  // ==========================================================
  // ⏳ JSON YÜKLEME DURUMLARI
  // ==========================================================

  bool isLoadingJson = false;

  double progress = 0.0;

  String? loadingWord;

  Duration elapsedTime = Duration.zero;

  // ==========================================================
  // 🚀 INIT STATE
  // ==========================================================

  @override
  void initState() {
    super.initState();

    // Download klasörünü hazırla
    _prepareDownloadDirectory();

    // Cihaz bilgilerini logla
    _logDeviceInfo();

    // Uygulama versiyonunu al
    _getAppVersion();

    // İlk verileri yükle
    loadData();
  }

  // ==========================================================
  // 🧹 DISPOSE
  // ==========================================================

  @override
  void dispose() {

    _searchDebounce?.cancel();

    _searchStartTimer?.cancel();

    _searchFocusNode.dispose();

    searchController.dispose();

    super.dispose();
  }

  // ==========================================================
  // ℹ️ UYGULAMA VERSİYONUNU AL
  // ==========================================================

  Future<void> _getAppVersion() async {
    final info = await PackageInfo.fromPlatform();

    if (!mounted) return;

    setState(() {
      appVersion = 'Versiyon: ${info.version}';
    });
  }

  // ==========================================================
  // 📱 CİHAZ BİLGİLERİ
  // ==========================================================

  Future<void> _logDeviceInfo() async {

    final plugin = DeviceInfoPlugin();

    final android = await plugin.androidInfo;

    log(logLine, name: tag);

    log(
      '📱 Cihaz: ${android.model}',
      name: tag,
    );

    log(
      '🧩 Android Sürüm: ${android.version.release}',
      name: tag,
    );

    log(
      '🛠 API: ${android.version.sdkInt}',
      name: tag,
    );

    log(logLine, name: tag);
  }

  // ==========================================================
  // 📂 DOWNLOAD DİZİNİNİ HAZIRLA
  // ==========================================================

  Future<void> _prepareDownloadDirectory() async {

    final dir = await prepareDownloadDirectory();

    log(logLine, name: tag);

    if (dir != null) {
      log(
        '📂 Download klasörü hazır: ${dir.path}',
        name: tag,
      );
    } else {
      log(
        '⚠️ Download klasörü hazırlanamadı.',
        name: tag,
      );
    }

    log(logLine, name: tag);
  }

  // ==========================================================
  // 📥 İLK VERİ YÜKLEMESİ
  // ==========================================================

  Future<void> loadData() async {

    if (!mounted) return;

    setState(() {
      isLoadingJson = true;
    });

    try {

      await initializeAppDataFlow(context);

      if (!mounted) return;

      await _loadWords();

    } catch (e, stackTrace) {

      log(
        '🚨 Veri yükleme hatası: $e',
        name: tag,
        error: e,
        stackTrace: stackTrace,
      );

    } finally {

      if (mounted) {
        setState(() {
          isLoadingJson = false;
        });
      }
    }
  }

  // ==========================================================
  // 📚 KELİMELERİ VERİTABANINDAN OKU
  // ==========================================================

  Future<void> _loadWords() async {

    final loadedWords =
    await DbHelper.instance.getRecords();

    if (!mounted) return;

    // Aktif kelime kartını kapat
    context.read<ActiveWordCardProvider>().close();

    setState(() {

      // Bütün SQLite kayıtları
      allWords = loadedWords;

      // Aktif arama varsa tekrar uygula
      words = isSearching
          ? _applySearch(searchController.text)
          : allWords;
    });

    // Provider toplam kelime sayısını güncelle
    context.read<WordCountProvider>().setCount(
      allWords.length,
    );

    log(
      '📦 Toplam kayıt sayısı: ${allWords.length}',
      name: tag,
    );

    log(logLine, name: tag);
  }

  // ==========================================================
  // 🔍 MERKEZİ ARAMA METODU
  // ==========================================================
  //
  // Hem normal arama sırasında hem de SQLite verileri
  // yeniden yüklendiğinde kullanılır.
  //
  // ==========================================================

  List<Word> _applySearch(String query) {

    final q = query.trim().toLowerCase();

    // Arama kutusu boşsa bütün kelimeleri döndür.
    if (q.isEmpty) {
      return allWords;
    }

    return allWords.where((word) {

      return word.word.toLowerCase().contains(q) ||
          word.meaning.toLowerCase().contains(q);

    }).toList();
  }

  // ==========================================================
  // 🔎 DEBOUNCE DESTEKLİ ARAMA
  // ==========================================================

  void _filterWords(String query) {

    // Önceki timer'ı iptal et
    _searchDebounce?.cancel();

    if (!mounted) return;

    // Arama boşsa hemen bütün kelimeleri göster.
    if (query.trim().isEmpty) {

      context.read<ActiveWordCardProvider>().close();

      setState(() {
        words = allWords;
      });

      return;
    }

    // 250 ms sonra aramayı çalıştır.
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
          () {

        if (!mounted || !isSearching) return;

        // Açık kelime kartını kapat
        context.read<ActiveWordCardProvider>().close();

        setState(() {
          words = _applySearch(query);
        });
      },
    );
  }

  // ==========================================================
  // 🔎 ARAMAYI BAŞLAT
  // ==========================================================

  void _startSearch() {

    _searchStartTimer?.cancel();

    // Açık kelime kartlarını kapat
    context.read<ActiveWordCardProvider>().close();

    setState(() {
      isSearching = true;
      _suspendList = true;
    });

    // Klavye açılmadan önce kısa süre bekle.
    _searchStartTimer = Timer(
      const Duration(milliseconds: 120),
          () {

        if (!mounted || !isSearching) return;

        _searchFocusNode.requestFocus();

        setState(() {
          _suspendList = false;
        });
      },
    );
  }

  // ==========================================================
  // ❌ ARAMAYI TEMİZLE
  // ==========================================================

  void _clearSearch() {

    // Bekleyen arama işlemlerini iptal et.
    _searchDebounce?.cancel();

    _searchStartTimer?.cancel();

    // Klavyeyi kapat.
    _searchFocusNode.unfocus();

    // Arama kutusunu temizle.
    searchController.clear();

    // Aktif kelime kartını kapat.
    context.read<ActiveWordCardProvider>().close();

    setState(() {

      isSearching = false;

      _suspendList = false;

      // Arama filtresini kaldır.
      words = allWords;
    });
  }

  // ==========================================================
  // 🏗 ANA ARAYÜZ
  // ==========================================================

  @override
  Widget build(BuildContext context) {

    return Stack(
      children: [

        SafeArea(

          child: Scaffold(

            key: _scaffoldKey,

            // ==================================================
            // 📂 DRAWER DURUMU
            // ==================================================

            onDrawerChanged: (isOpen) {

              if (isOpen) {

                // Açık kelime kartlarını kapat.
                context
                    .read<ActiveWordCardProvider>()
                    .close();

                // Arama açıksa kapat.
                if (isSearching) {
                  _clearSearch();
                }
              }
            },

            // ==================================================
            // 📜 APPBAR
            // ==================================================

            appBar: PreferredSize(

              preferredSize:
              const Size.fromHeight(64),

              child: CustomAppBar(

                isSearching: isSearching,

                searchController: searchController,

                searchFocusNode: _searchFocusNode,

                onSearchChanged: _filterWords,

                onClearSearch: _clearSearch,

                onStartSearch: _startSearch,

                itemCount: words.length,

                onDrawerPressed: () {

                  if (isSearching) {
                    _clearSearch();
                  }

                  _scaffoldKey
                      .currentState
                      ?.openDrawer();
                },
              ),
            ),

            // ==================================================
            // 📁 CUSTOM DRAWER
            // ==================================================

            drawer: CustomDrawer(

              onDatabaseUpdated: _loadWords,

              appVersion: appVersion,

              isFihristMode: isFihristMode,

              onToggleViewMode: () {

                setState(() {
                  isFihristMode = !isFihristMode;
                });
              },

              onCloseSearch: _clearSearch,

              // 📌 JSON veri yükleme

              onLoadJsonData: ({
                required BuildContext ctx,
                required void Function(
                    bool loading,
                    double prog,
                    String? currentWord,
                    Duration elapsedTime,
                    ) onStatus,
              }) async {

                onStatus(
                  true,
                  0,
                  'Veriler hazırlanıyor...',
                  Duration.zero,
                );

                await initializeAppDataFlow(context);

                if (!mounted) return;

                await _loadWords();

                onStatus(
                  false,
                  1,
                  'Tamamlandı',
                  Duration.zero,
                );
              },
            ),

            // ==================================================
            // 📚 ANA LİSTE GÖVDESİ
            // ==================================================
            //
            // Visibility kullanarak ItemList State nesnesinin
            // korunmasını sağlıyoruz.
            //
            // Böylece arama başladığında seçili tarih filtresi
            // sıfırlanmaz.
            //
            // ==================================================

            body: Visibility(

              visible: !_suspendList,

              maintainState: true,

              child: ItemList(

                // Arama sonuçları
                words: words,

                // Tarih istatistikleri için tüm kelimeler
                allWords: allWords,

                // Veri tabanı güncelleme
                onUpdated: _loadWords,
              ),
            ),

            // ==================================================
            // ➕ FLOATING ACTION BUTTON
            // ==================================================

            floatingActionButton: CustomFAB(

              refreshWords: _loadWords,

              clearSearch: _clearSearch,
            ),
          ),
        ),
      ],
    );
  }
}