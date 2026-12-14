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

class LetterExpansionCard extends StatelessWidget {
  final String letter;

  // Test sayfasındaki kelimeler
  final List<String> words;

  // Gerçek kelime sayısı
  final int? wordCount;

  // Gerçek kelime kartları
  final Widget? content;

  // Açık veya kapalı durumu
  final bool isExpanded;

  // Başlığa tıklama işlemi
  final VoidCallback onTap;

  const LetterExpansionCard({
    super.key,
    required this.letter,
    this.words = const [],
    this.wordCount,
    this.content,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Gerçek veya test kelime sayısı
    final count = wordCount ?? words.length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 14),

      // ==================================================
      // ÇERÇEVE TASARIMI
      // ==================================================

      decoration: BoxDecoration(
        color: drawerColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: drawerColor,
          width: 2.0,
        ),
      ),

      child: Column(
        children: [

          // ==================================================
          // HARF BAŞLIĞI
          // ==================================================

          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Row(
                children: [

                  // Harf kutusu

                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,

                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Text(
                      letter,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: menuColor,
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Harf başlığı ve kelime sayısı

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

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

                        Text(
                          '$count kelime',
                          style: TextStyle(
                            fontSize: 13,
                            color: menuColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Açılır / kapanır ok

                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration:
                    const Duration(milliseconds: 300),

                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 28,
                      color: menuColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==================================================
          // AÇILIR / KAPANIR İÇERİK
          // ==================================================

          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,

            child: isExpanded
                ? Column(
              children: [

                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: menuColor,
                ),

                // Gerçek WordCard listesi varsa göster.
                // Yoksa test kelimelerini göster.

                content ?? _buildTestWords(),

                const SizedBox(height: 8),
              ],
            )
                : const SizedBox(
              width: double.infinity,
              height: 0,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TEST KELİMELERİ
  // ==========================================================

  Widget _buildTestWords() {
    return Column(
      children: List.generate(words.length, (index) {

        return ListTile(

          leading: CircleAvatar(
            radius: 15,
            backgroundColor:
            menuColor.withValues(alpha: 0.20),

            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 12,
                color: menuColor,
              ),
            ),
          ),

          title: Text(
            words[index],
            style: TextStyle(
              color: menuColor,
            ),
          ),

          trailing: Icon(
            Icons.chevron_right,
            color: menuColor,
          ),
        );
      }),
    );
  }
}