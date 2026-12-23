// 📃 <----- lib/widgets/word_filter_chips.dart ----->
//
// ============================================================================
// 📅 WordFilterChips – Tarih Bazlı Kelime Filtreleme
// ============================================================================
//
// • ChoiceChip tabanlı filtreleme
// • Netflix Watchlist tarzı oval butonlar
// • Merkezi renk yönetimi
// • Tarih bazlı kelime sayıları
// • Aktif filtre göstergesi
// • Yatay kaydırma desteği
//
// ============================================================================

import 'package:material_ui/material_ui.dart';

// 📌 Yardımcı yüklemeler
import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/button_constants.dart';
import '../models/word_filter_options.dart';

class WordFilterChips extends StatelessWidget {
  // Aktif filtre
  final WordFilterOption filter;

  // Her filtreye ait kelime sayısı
  final Map<WordFilterOption, int> counts;

  // Filtre değiştirme callback
  final ValueChanged<WordFilterOption> onSelected;

  const WordFilterChips({
    super.key,
    required this.filter,
    required this.counts,
    required this.onSelected,
  });

  // ==========================================================================
  // 📌 ANA WIDGET
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return ChipTheme(
      data: ChipThemeData(
        // Seçili olmayan buton rengi
        backgroundColor: drawerColor,

        // Seçili buton rengi
        selectedColor: letterCircleColor,

        // Normal yazı stili
        labelStyle: TextStyle(fontFamily: 'Oswald', color: menuColor),

        // Seçili yazı stili
        secondaryLabelStyle: TextStyle(fontFamily: 'Oswald', color: menuColor),

        // 📌 Buton köşe yuvarlaklığı
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(commonBorderRadius),
        ),

        // Varsayılan tik işaretini kaldır
        showCheckmark: false,

        // Çerçeve çizgisini kaldır
        side: BorderSide.none,
      ),

      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          8, // Sol
          10, // Üst
          8, // Sağ
          4, // Alt
        ),

        // 📌 Dar ekranlarda yatay kaydırma
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,

          child: Row(
            children: WordFilterOption.values.map((option) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _filterChip(option),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 🔘 GÖLGELİ FİLTRE BUTONU
  // ==========================================================================

  Widget _filterChip(WordFilterOption option) {
    final selected = filter == option;
    final count = counts[option] ?? 0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(commonBorderRadius),

        // 📌 Accordion ile aynı gölge
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.50),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(2, 4),
          ),
        ],
      ),

      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onSelected(option),

        // 📌 Buton köşe yuvarlaklığı
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(commonBorderRadius),
        ),

        // 📌 Buton renkleri
        backgroundColor: drawerColor,
        selectedColor: letterCircleColor,

        // 📌 ChoiceChip varsayılan gölgelerini kapat
        elevation: 0,
        pressElevation: 0,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,

        // 📌 Çerçeve ve tik işareti
        side: BorderSide.none,
        showCheckmark: false,

        // 📌 Buton iç boşlukları
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),

        labelPadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0),

        // 📌 Kompakt buton görünümü
        visualDensity: const VisualDensity(horizontal: -2, vertical: -2),

        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

        // 📌 Buton içeriği
        label: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filtre başlığı
            Text(option.label, style: wordStatButtonText),

            // Kelime sayısı
            Text('$count', style: wordCountButtonText),
          ],
        ),
      ),
    );
  }
}
