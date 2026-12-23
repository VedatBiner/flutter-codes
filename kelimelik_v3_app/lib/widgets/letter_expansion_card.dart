// 📃 <----- letter_expansion_card.dart ----->
//
// Harfe göre gruplandırılmış kelimeleri gösterir.
//
// Özellikler:
// - Accordion sistemi
// - Animasyonlu açılma ve kapanma
// - Kelime sayısı
// - Merkezi renk yönetimi
// - Test sayfası desteği
// - Gerçek WordCard desteği
//

import 'package:material_ui/material_ui.dart';

// 📌 Yardımcı yüklemeler
import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/button_constants.dart';

class LetterExpansionCard extends StatelessWidget {
  final String letter;

  // Gerçek kelime sayısı
  final int wordCount;

  // Gerçek kelime kartları
  final Widget? content;

  // Açık veya kapalı durumu
  final bool isExpanded;

  // Başlığa tıklama işlemi
  final VoidCallback onTap;

  const LetterExpansionCard({
    super.key,
    required this.letter,
    required this.wordCount,
    this.content,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 14),

      // ==================================================
      // 📌 GÖLGELİ MAVİ ÇERÇEVE TASARIMI
      // ==================================================
      decoration: BoxDecoration(
        color: drawerColor,
        borderRadius: BorderRadius.circular(commonBorderRadius),

        // 📌 Çerçeve
        border: Border.all(color: drawerColor, width: 2.0),

        // 📌 Koyu renkli çerçeve gölgesi
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.50),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(2, 4),
          ),
        ],
      ),

      child: Column(
        children: [
          // ==================================================
          // HARF BAŞLIĞI
          // ==================================================

          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(commonBorderRadius),

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Row(
                children: [
                  // Harf kutusu

                  buildContainer(),

                  const SizedBox(width: 14),

                  // Harf başlığı ve kelime sayısı
                  buildExpanded(wordCount),

                  // Açılır / kapanır ok
                  buildAnimatedRotation(),
                ],
              ),
            ),
          ),

          // ==================================================
          // AÇILIR / KAPANIR İÇERİK
          // ==================================================
          buildAnimatedSize(),
        ],
      ),
    );
  }

  // ==========================================================
  // 🟢 GÖLGELİ YUVARLAK HARF KUTUSU
  // ==========================================================

  Container buildContainer() {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,

      decoration: BoxDecoration(
        color: letterCircleColor,
        shape: BoxShape.circle,

        // 📌 Koyu renkli gölge
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(2, 4),
          ),
        ],
      ),

      child: Text(letter, style: letterText),
    );
  }

  Expanded buildExpanded(int count) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            letter == '#'
                ? 'Diğer kelimeler'
                : '$letter ile başlayan kelimeler',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: menuColor,
            ),
          ),

          const SizedBox(height: 4),

          Text('$count kelime', style: wordCountSubtitleText),
        ],
      ),
    );
  }

  // ==========================================================
  // 📌 ANİMASYONLU KELİME LİSTESİ
  // ==========================================================

  AnimatedSize buildAnimatedSize() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,

      child: isExpanded
          ? Column(
              children: [
                // Ayırıcı çizgi
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: menuColor,
                ),

                // 📌 Gerçek WordCard listesi
                ?content,

                const SizedBox(height: 8),
              ],
            )
          : const SizedBox(width: double.infinity, height: 0),
    );
  }

  AnimatedRotation buildAnimatedRotation() {
    return AnimatedRotation(
      turns: isExpanded ? 0.5 : 0,
      duration: const Duration(milliseconds: 300),

      child: Icon(Icons.keyboard_arrow_down, size: 28, color: menuColor),
    );
  }
}
