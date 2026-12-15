// 📃 <----- item_list.dart ----->
//
// Kelimeleri Türk alfabesine göre gruplandırır.
//
// Özellikler:
// - Accordion harf çerçeveleri
// - Aynı anda yalnızca bir açık harf
// - Gerçek SQLite kelimeleri
// - Mevcut WordCard desteği
// - Düzenleme ve silme işlemleri
// - Provider ile aktif kart kontrolü
//

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// 📌 Yardımcı yüklemeler

import '../models/item_model.dart';
import '../providers/active_word_card_provider.dart';
import '../widgets/item_actions.dart';
import '../widgets/item_card.dart';
import '../widgets/letter_expansion_card.dart';

class ItemList extends StatefulWidget {
  final List<Word> words;
  final VoidCallback onUpdated;

  const ItemList({
    super.key,
    required this.words,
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
  // AÇIK OLAN HARF
  // ==========================================================

  String? expandedLetter;

  // ==========================================================
  // KELİMENİN İLK HARFİNİ AL
  // ==========================================================

  String getFirstLetter(String word) {
    final value = word.trim();

    if (value.isEmpty) {
      return '#';
    }

    final firstLetter = value[0];

    // Türkçe i / İ kontrolü

    if (firstLetter == 'i' ||
        firstLetter == 'İ') {
      return 'İ';
    }

    // Türkçe ı / I kontrolü

    if (firstLetter == 'ı' ||
        firstLetter == 'I') {
      return 'I';
    }

    final letter = firstLetter.toUpperCase();

    if (turkishAlphabet.contains(letter)) {
      return letter;
    }

    return '#';
  }

  // ==========================================================
  // KELİMELERİ HARFLERE GÖRE GRUPLANDIR
  // ==========================================================

  Map<String, List<Word>> groupWords() {

    final Map<String, List<Word>> groupedWords = {};

    for (final word in widget.words) {

      final letter = getFirstLetter(word.word);

      groupedWords
          .putIfAbsent(letter, () => [])
          .add(word);
    }

    return groupedWords;
  }

  // ==========================================================
  // HARF AÇMA / KAPATMA
  // ==========================================================

  void toggleLetter(String letter) {

    // Açık kelime kartını kapat

    context.read<ActiveWordCardProvider>().close();

    setState(() {

      expandedLetter =
      expandedLetter == letter ? null : letter;
    });
  }

  // ==========================================================
  // GERÇEK KELİME KARTLARI
  // ==========================================================

  Widget buildWordCards(List<Word> words) {

    return Column(
      children: words.map((word) {

        return Selector<ActiveWordCardProvider, bool>(
          key: ValueKey(word.id ?? word.word),

          selector: (_, provider) =>
          provider.activeIndex == word.id,

          builder: (context, isSelected, _) {

            return WordCard(
              word: word,
              isSelected: word.id != null && isSelected,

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

              // Kelime düzenleme

              onEdit: () => editWord(
                context: context,
                word: word,

                onUpdated: () {
                  if (mounted) {
                    this.context
                        .read<ActiveWordCardProvider>()
                        .close();
                  }

                  widget.onUpdated();
                },
              ),

              // Kelime silme

              onDelete: () => confirmDelete(
                context: context,
                word: word,

                onDeleted: () {
                  if (mounted) {
                    this.context
                        .read<ActiveWordCardProvider>()
                        .close();
                  }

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
  // ANA ARAYÜZ
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // Kelime bulunmuyorsa

    if (widget.words.isEmpty) {
      return const Center(
        child: Text('Kelime bulunamadı.'),
      );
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
        key: const PageStorageKey('accordion_word_list'),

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
}