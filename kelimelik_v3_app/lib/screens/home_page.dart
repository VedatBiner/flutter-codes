// 📃 <----- home_page.dart ----->
//
//  Ana ekran.  Fihrist / klasik liste, arama, çekmece menü, FAB
//  ve JSON-dan veritabanı yenileme işlemlerini içerir.
//

// 📌 Dart hazır paketleri
import 'dart:async';

/// 📌 Flutter hazır paketleri
import 'package:material_ui/material_ui.dart';

/// 📌 Yardımcı yüklemeler burada
import '../models/item_model.dart';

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
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
