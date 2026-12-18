// 📃 <----- word_filter_option.dart ----->
//
// Tarih bazlı kelime filtreleri
//
// - Tümü
// - Son 12 Ay
// - Son 6 Ay
// - Son 3 Ay
// - Son 1 Ay
// - Son 1 Hafta
//

enum WordFilterOption {
  all,
  lastTwelveMonths,
  lastSixMonths,
  lastThreeMonths,
  lastMonth,
  lastWeek,
}

// ============================================================================
// 📌 Filtre başlıkları ve açıklamaları
// ============================================================================

extension WordFilterOptionExtension on WordFilterOption {
  String get label {
    switch (this) {
      case WordFilterOption.all:
        return 'Tümü';

      case WordFilterOption.lastTwelveMonths:
        return '12 Ay';

      case WordFilterOption.lastSixMonths:
        return '6 Ay';

      case WordFilterOption.lastThreeMonths:
        return '3 Ay';

      case WordFilterOption.lastMonth:
        return '1 Ay';

      case WordFilterOption.lastWeek:
        return '1 Hafta';
    }
  }

  // ==========================================================================
  // 📌 Filtre açıklamaları
  // ==========================================================================

  String get description {
    switch (this) {
      case WordFilterOption.all:
        return 'Tüm kelimeler';

      case WordFilterOption.lastTwelveMonths:
        return 'Son 12 ayda eklenen kelimeler';

      case WordFilterOption.lastSixMonths:
        return 'Son 6 ayda eklenen kelimeler';

      case WordFilterOption.lastThreeMonths:
        return 'Son 3 ayda eklenen kelimeler';

      case WordFilterOption.lastMonth:
        return 'Son 1 ayda eklenen kelimeler';

      case WordFilterOption.lastWeek:
        return 'Son 1 haftada eklenen kelimeler';
    }
  }
}