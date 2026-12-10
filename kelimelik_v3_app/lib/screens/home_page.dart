// 📃 <----- home_page.dart ----->
//
//  Ana ekran.  Fihrist / klasik liste, arama, çekmece menü, FAB
//  ve JSON-dan veritabanı yenileme işlemlerini içerir.
//

// 📌 Dart hazır paketleri
import 'dart:async';
import 'dart:developer';

/// 📌 Flutter hazır paketleri
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:provider/provider.dart';

/// 📌 Yardımcı yüklemeler burada
import '../models/item_model.dart';
import '../constants/file_info.dart';
import '../utils/download_directory_helper.dart';
import '../db/db_helper.dart';
import '../providers/item_count_provider.dart';
import '../utils/file_creator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required String title});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // 🔢  Veri listeleri
  List<Word> words = [];
  List<Word> allWords = [];

  // 🔎  Arama & görünüm durumları
  bool isSearching = false;
  bool isFihristMode = true;
  bool _suspendList = false;
  final TextEditingController searchController = TextEditingController();

  // 🔁 Arama için debounce (klavye takılmasını engeller)
  Timer? _searchDebounce;

  // ℹ️  Uygulama versiyonu
  String appVersion = '';

  // ⏳  Yükleme ekranı durumları
  bool isLoadingJson = false;
  double progress = 0.0;
  String? loadingWord;
  Duration elapsedTime = Duration.zero;
  static const tag = 'home_page';

  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    /// 🔹 Download klasörü hazırlığı (1 kez)
    _prepareDownloadDirectory();

    /// 🔹 Cihaz bilgisi log
    _logDeviceInfo();

    /// 🔹 Uygulama versiyon bilgisi
    _getAppVersion();

    /// 🔹 İlk veri yüklemesi
    loadData();
  }

  @override
  void dispose() {
    // Debounce timer ’ı ve controller ’ı düzgün kapat
    _searchFocusNode.dispose();
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  /// 📌 Versiyonu al
  void _getAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => appVersion = 'Versiyon: ${info.version}');
  }

  /// 📌 Cihaz bilgilerini log 'a yazar
  Future<void> _logDeviceInfo() async {
    final plugin = DeviceInfoPlugin();
    final android = await plugin.androidInfo;
    log(logLine, name: tag);
    log("📱 Cihaz: ${android.model}", name: tag);
    log("🧩 Android Sürüm: ${android.version.release}", name: tag);
    log("🛠 API: ${android.version.sdkInt}", name: tag);
    log(logLine, name: tag);
  }

  /// 📌 Download dizinini kontrol eder ve gerekirse oluşturur.
  Future<void> _prepareDownloadDirectory() async {
    final dir = await prepareDownloadDirectory();

    log(logLine, name: tag);
    if (dir != null) {
      log("📂 Download klasörü hazır: ${dir.path}", name: tag);
    } else {
      log("⚠️ Download klasörü hazırlanamadı.", name: tag);
    }
    log(logLine, name: tag);
  }

  /// 📌 İlk açılışta ve menüden tetiklendiğinde veri akışını başlatır.
  Future<void> loadData() async {
    setState(() => isLoadingJson = true);
    await initializeAppDataFlow(context);
    await _loadWords(); // Veritabanından kelimeleri yükle
    if (!mounted) return;
    setState(() => isLoadingJson = false);
  }

  /// 🔄  Kelimeleri veritabanından yeniden oku
  Future<void> _loadWords() async {
    allWords = await DbHelper.instance.getRecords();
    final count = await DbHelper.instance.countRecords();

    if (!mounted) return;
    setState(() => words = allWords);

    // 🔥 Provider sayacı
    Provider.of<WordCountProvider>(context, listen: false).setCount(count);

    log('📦 Toplam kayıt sayısı: $count', name: tag);
    log(logLine, name: tag);
  }

  /// 🔍  Arama filtreleme (DEBOUNCE ’LU)
  ///
  /// Her tuşta hemen filtre yapmak yerine 250 ms bekler.
  /// Böylece klavye animasyonu akıcı olur, liste kasmaz.
  void _filterWords(String query) {
    // Boş arama → direkt tüm listeyi göster
    if (query.trim().isEmpty) {
      _searchDebounce?.cancel();
      if (!mounted) return;
      setState(() => words = allWords);
      return;
    }

    // Önceki timer ’ı iptal et
    if (_searchDebounce?.isActive ?? false) {
      _searchDebounce!.cancel();
    }

    // 250 ms sonra aramayı çalıştır
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      final q = query.toLowerCase();

      final filtered = allWords.where((word) {
        return word.word.toLowerCase().contains(q) ||
            word.meaning.toLowerCase().contains(q);
      }).toList();

      if (!mounted) return;
      setState(() => words = filtered);
    });
  }

  /// ❌  Aramayı temizle
  void _clearSearch() {
    searchController.clear();
    _searchDebounce?.cancel();
    setState(() {
      isSearching = false;
      words = allWords;
    });
  }



  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
