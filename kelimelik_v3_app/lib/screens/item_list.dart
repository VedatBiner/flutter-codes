// 📃 <----- item_list.dart ----->
//
// ============================================================================
// 📚 ItemList – Alfabetik Kelime Listesi
// ============================================================================
//
// Kelimeleri Türk alfabesine ve eklenme tarihine göre gruplandırır.
//
// Özellikler:
//
// - Accordion harf çerçeveleri
// - Aynı anda yalnızca bir açık harf
// - Gerçek SQLite kelimeleri
// - Mevcut WordCard desteği
// - Düzenleme ve silme işlemleri
// - Provider ile aktif kart kontrolü
// - Tarih bazlı filtreleme
// - Otomatik kelime istatistikleri
// - Netflix Watchlist tarzı filtre butonları
// - Sabit filtre alanı
//
// ============================================================================


import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// 📌 Modeller
import '../models/item_model.dart';
import '../models/word_filter_options.dart';

// 📌 Provider
import '../providers/active_word_card_provider.dart';

// 📌 Yardımcı işlemler
import '../utils/word_date_helper.dart';

// 📌 Widget 'lar
import '../widgets/item_actions.dart';
import '../widgets/item_card.dart';
import '../widgets/letter_expansion_card.dart';
import '../widgets/word_filter_chips.dart';

class ItemList extends StatefulWidget {

  // Arama uygulanmış kelime listesi
  final List<Word> words;

  // İstatistikler için bütün kelimeler
  final List<Word>? allWords;

  // Veri tabanı güncelleme callback
  final VoidCallback onUpdated;

  const ItemList({
    super.key,
    required this.words,
    this.allWords,
    required this.onUpdated,
  });

  @override
  State<ItemList> createState() => _ItemListState();
}

class _ItemListState extends State<ItemList>
    with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  // ==========================================================
  // TÜRK ALFABESİ
  // ==========================================================

  static const List<String> turkishAlphabet = [
    'A', 'B', 'C', 'Ç', 'D',
    'E', 'F', 'G', 'Ğ', 'H',
    'I', 'İ', 'J', 'K', 'L',
    'M', 'N', 'O', 'Ö', 'P',
    'R', 'S', 'Ş', 'T', 'U',
    'Ü', 'V', 'Y', 'Z',

    // Alfabe dışındaki kayıtlar
    '#',
  ];

  // ==========================================================
  // 📌 AÇIK OLAN HARF
  // ==========================================================

  String? expandedLetter;

  // ==========================================================
  // 📅 AKTİF TARİH FİLTRESİ
  // ==========================================================

  WordFilterOption _selectedFilter = WordFilterOption.all;

  // ==========================================================
  // 📊 TARİH BAZLI KELİME SAYAÇLARI
  // ==========================================================

  Map<WordFilterOption, int> _filterCounts = {};

  // Tarih filtresi uygulanmış kelimeler

  List<Word> _filteredWords = [];

  // ==========================================================
  // 🚀 BAŞLANGIÇ
  // ==========================================================

  @override
  void initState() {
    super.initState();

    // İlk istatistikleri ve filtrelenmiş listeyi oluştur.
    _refreshStatistics();
  }

  // ==========================================================
  // 🔄 WIDGET VERİLERİ GÜNCELLENDİĞİNDE
  // ==========================================================

  @override
  void didUpdateWidget(covariant ItemList oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Kelime ekleme, silme, düzenleme veya arama
    // sonrasında liste değişirse istatistikleri güncelle.

    if (!identical(oldWidget.words, widget.words) ||
        !identical(oldWidget.allWords, widget.allWords)) {

      _refreshStatistics();
    }
  }

  // ==========================================================
  // 📊 İSTATİSTİKLERİ YENİLE
  // ==========================================================

  void _refreshStatistics() {

    // Bütün kelimeler üzerinden dönem sayılarını hesapla.
    _filterCounts = WordDateHelper.calculateCounts(
      widget.allWords ?? widget.words,
    );

    // Mevcut filtreyi yeniden uygula.
    _filteredWords = WordDateHelper.filterWords(
      widget.words,
      _selectedFilter,
    );
  }

  // ==========================================================
  // 📅 TARİH FİLTRESİNİ DEĞİŞTİR
  // ==========================================================

  void _selectFilter(WordFilterOption option) {

    // Aynı filtre tekrar seçildiyse işlem yapma.
    if (_selectedFilter == option) return;

    // Açık kelime kartını kapat.
    context.read<ActiveWordCardProvider>().close();

    setState(() {

      // Aktif filtreyi güncelle.
      _selectedFilter = option;

      // Açık harf çerçevesini kapat.
      expandedLetter = null;

      // Kelimeleri yeniden filtrele.
      _refreshStatistics();
    });
  }

  // ==========================================================
  // 🔤 KELİMENİN İLK HARFİNİ AL
  // ==========================================================

  String getFirstLetter(String word) {

    final value = word.trim();

    if (value.isEmpty) {
      return '#';
    }

    final firstLetter = value[0];

    // Türkçe i / İ kontrolü

    if (firstLetter == 'i' || firstLetter == 'İ') {
      return 'İ';
    }

    // Türkçe ı / I kontrolü

    if (firstLetter == 'ı' || firstLetter == 'I') {
      return 'I';
    }

    final letter = firstLetter.toUpperCase();

    if (turkishAlphabet.contains(letter)) {
      return letter;
    }

    return '#';
  }

  // ==========================================================
  // 📚 KELİMELERİ HARFLERE GÖRE GRUPLANDIR
  // ==========================================================

  Map<String, List<Word>> groupWords() {

    final Map<String, List<Word>> groupedWords = {};

    // Artık bütün kelimeler yerine tarih filtresi
    // uygulanmış kelimeler gruplandırılıyor.

    for (final word in _filteredWords) {

      final letter = getFirstLetter(word.word);

      groupedWords
          .putIfAbsent(letter, () => [])
          .add(word);
    }

    return groupedWords;
  }

  // ==========================================================
  // 📌 HARF AÇMA / KAPATMA
  // ==========================================================

  void toggleLetter(String letter) {

    // Açık kelime kartını kapat.
    context.read<ActiveWordCardProvider>().close();

    setState(() {

      expandedLetter =
      expandedLetter == letter ? null : letter;
    });
  }

  // ==========================================================
  // 📃 GERÇEK KELİME KARTLARI
  // ==========================================================

  Widget buildWordCards(List<Word> words) {

    return Column(
      children: words.map((word) {

        return Selector<ActiveWordCardProvider, bool>(

          key: ValueKey(word.id ?? word.word),

          selector: (_, provider) =>
          word.id != null &&
              provider.activeIndex == word.id,

          builder: (context, isSelected, _) {

            return WordCard(

              word: word,

              isSelected: isSelected,

              // Normal tıklama

              onTap: () {
                context
                    .read<ActiveWordCardProvider>()
                    .close();
              },

              // Uzun basma

              onLongPress: () {

                final provider =
                context.read<ActiveWordCardProvider>();

                if (word.id == null) return;

                if (isSelected) {
                  provider.close();
                } else {
                  provider.open(word.id!);
                }
              },

              // ==================================================
              // ✏️ KELİME DÜZENLE
              // ==================================================

              onEdit: () => editWord(
                context: this.context,
                word: word,

                onUpdated: () {

                  if (!mounted) return;

                  this.context
                      .read<ActiveWordCardProvider>()
                      .close();

                  widget.onUpdated();
                },
              ),

              // ==================================================
              // 🗑 KELİME SİL
              // ==================================================

              onDelete: () => confirmDelete(
                context: this.context,
                word: word,

                onDeleted: () {

                  if (!mounted) return;

                  this.context
                      .read<ActiveWordCardProvider>()
                      .close();

                  widget.onUpdated();
                },
              ),
            );
          },
        );
      }).toList(),
    );
  }

  // ==========================================================
  // 🔘 TARİH FİLTRE BUTONLARI
  // ==========================================================

  Widget _buildFilterChips() {

    return WordFilterChips(

      filter: _selectedFilter,

      counts: _filterCounts,

      onSelected: _selectFilter,
    );
  }

  // ==========================================================
  // 📭 BOŞ LİSTE MESAJI
  // ==========================================================

  Widget _buildEmptyList() {

    return Center(
      child: Text(

        _selectedFilter == WordFilterOption.all
            ? 'Kelime bulunamadı.'
            : 'Bu tarih aralığında kelime bulunamadı.',

        textAlign: TextAlign.center,
      ),
    );
  }

  // ==========================================================
  // 📚 ALFABETİK KELİME LİSTESİ
  // ==========================================================

  Widget _buildAlphabeticalList() {

    // Kelime bulunmuyorsa

    if (_filteredWords.isEmpty) {
      return _buildEmptyList();
    }

    // Kelimeleri gruplandır

    final groupedWords = groupWords();

    // Sadece kelime bulunan harfleri göster

    final letters = turkishAlphabet.where((letter) {

      return groupedWords.containsKey(letter);

    }).toList();

    return GestureDetector(

      behavior: HitTestBehavior.translucent,

      onTap: () {
        context
            .read<ActiveWordCardProvider>()
            .close();
      },

      child: ListView.builder(

        key: ValueKey(
          'accordion_word_list_${_selectedFilter.name}',
        ),

        padding: const EdgeInsets.fromLTRB(
          12, 12, 12, 90,
        ),

        itemCount: letters.length,

        itemBuilder: (context, index) {

          final letter = letters[index];

          final letterWords = groupedWords[letter]!;

          final isExpanded =
              expandedLetter == letter;

          return LetterExpansionCard(

            key: ValueKey(letter),

            letter: letter,

            wordCount: letterWords.length,

            isExpanded: isExpanded,

            onTap: () => toggleLetter(letter),

            // 📌 Gerçek kelime kartlarını gönder

            content: isExpanded
                ? buildWordCards(letterWords)
                : null,
          );
        },
      ),
    );
  }

  // ==========================================================
  // 🏗 ANA ARAYÜZ
  // ==========================================================

  @override
  Widget build(BuildContext context) {

    super.build(context);

    return Column(
      children: [

        // ======================================================
        // 🔘 SABİT TARİH FİLTRE BUTONLARI
        // ======================================================

        _buildFilterChips(),

        // ======================================================
        // 📚 KAYDIRILABİLİR ALFABETİK KELİME LİSTESİ
        // ======================================================

        Expanded(
          child: _buildAlphabeticalList(),
        ),
      ],
    );
  }
}