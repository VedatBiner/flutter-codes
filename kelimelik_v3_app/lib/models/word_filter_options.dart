
// 📃 <----- lib/models/word_filter_option.dart ----->
//
// ============================================================================
// 📅 WordFilterOption – Tarih Bazlı Kelime Filtreleri
// ============================================================================
//
// Kelimelerin veri tabanına eklenme tarihine göre filtrelenmesini sağlar.
//
// Filtre seçenekleri:
//
// • Tümü
// • Son 6 Ay
// • Son 3 Ay
// • Son 1 Ay
// • Son 1 Hafta
// • Son 1 Gün
//
// ============================================================================

enum WordFilterOption {
  all,
  lastSixMonths,
  lastThreeMonths,
  lastMonth,
  lastWeek,
  lastDay,
}

// ============================================================================
// 📌 Filtre başlıkları
// ============================================================================

extension WordFilterOptionExtension on WordFilterOption {

  String get label {
    switch (this) {
      case WordFilterOption.all:
        return 'Tümü';

      case WordFilterOption.lastSixMonths:
        return '6 Ay';

      case WordFilterOption.lastThreeMonths:
        return '3 Ay';

      case WordFilterOption.lastMonth:
        return '1 Ay';

      case WordFilterOption.lastWeek:
        return '1 Hft.';

      case WordFilterOption.lastDay:
        return '1 Gün';
    }
  }

  // ==========================================================================
  // 📌 Filtre açıklamaları
  // ==========================================================================

  String get description {
    switch (this) {
      case WordFilterOption.all:
        return 'Tüm kelimeler';

      case WordFilterOption.lastSixMonths:
        return 'Son 6 ayda eklenen kelimeler';

      case WordFilterOption.lastThreeMonths:
        return 'Son 3 ayda eklenen kelimeler';

      case WordFilterOption.lastMonth:
        return 'Son 1 ayda eklenen kelimeler';

      case WordFilterOption.lastWeek:
        return 'Son 1 haftada eklenen kelimeler';

      case WordFilterOption.lastDay:
        return 'Bugün eklenen kelimeler';
    }
  }
}