// 📃 <----- lib/utils/word_date_helper.dart ----->
//
// ============================================================================
// 📅 WordDateHelper – Tarih Bazlı Kelime Filtreleme
// ============================================================================
//
// Görevleri:
//
// • SQLite tarih formatını DateTime nesnesine dönüştürmek.
// • Geçersiz tarihleri kontrol etmek.
// • Takvim aylarına göre tarih hesaplamak.
// • Kelimeleri eklenme tarihine göre filtrelemek.
// • Her tarih grubundaki kelime sayısını hesaplamak.
//
// Desteklenen filtreler:
//
// • Tümü
// • Son 6 Ay
// • Son 3 Ay
// • Son 1 Ay
// • Son 1 Hafta
// • Son 1 Gün
//
// ============================================================================

// 📌 Yardımcı yüklemeler
import '../models/word_filter_options.dart';
import '../models/item_model.dart';

class WordDateHelper {

  // ==========================================================================
  // 📅 TARİH FORMATINI DÖNÜŞTÜR
  // ==========================================================================
  //
  // SQLite tarih formatı:
  // dd.MM.yyyy
  //
  // Örnek:
  // 15.12.2025
  //
  // ==========================================================================

  static DateTime? parseDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final text = value.trim();

    final parts = text.split('.');

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day == null || month == null || year == null) {
        return null;
      }

      if (year < 1 || month < 1 || month > 12) {
        return null;
      }

      final date = DateTime(year, month, day);

      // 📌 Geçersiz tarih kontrolü
      if (date.day != day ||
          date.month != month ||
          date.year != year) {
        return null;
      }

      return date;
    }

    // 📌 Alternatif ISO tarih formatı desteği
    return DateTime.tryParse(text)?.toLocal();
  }

  // ==========================================================================
  // 📅 BUGÜNÜN BAŞLANGICI
  // ==========================================================================

  static DateTime todayStart() {
    final now = DateTime.now();

    return DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  // ==========================================================================
  // 📅 AY ÇIKARMA
  // ==========================================================================
  //
  // Ay hesaplamaları 30 günlük sabit sürelerle değil,
  // gerçek takvim aylarına göre yapılır.
  //
  // Örneğin:
  // 31 Mart - 1 Ay = 28 veya 29 Şubat
  //
  // ==========================================================================

  static DateTime subtractMonths(
      DateTime date,
      int months,
      ) {
    final targetMonth = DateTime(
      date.year,
      date.month - months,
      1,
    );

    final lastDayOfMonth = DateTime(
      targetMonth.year,
      targetMonth.month + 1,
      0,
    ).day;

    final targetDay = date.day > lastDayOfMonth
        ? lastDayOfMonth
        : date.day;

    return DateTime(
      targetMonth.year,
      targetMonth.month,
      targetDay,
    );
  }

  // ==========================================================================
// 📅 FİLTRE BAŞLANGIÇ TARİHİ
// ==========================================================================

  static DateTime? getStartDate(
      WordFilterOption filter, {
        DateTime? referenceDate,
      }) {
    final reference = referenceDate ?? DateTime.now();

    final today = DateTime(
      reference.year,
      reference.month,
      reference.day,
    );

    switch (filter) {
      case WordFilterOption.all:
        return null;

      case WordFilterOption.lastTwelveMonths:
        return subtractMonths(today, 12);

      case WordFilterOption.lastSixMonths:
        return subtractMonths(today, 6);

      case WordFilterOption.lastThreeMonths:
        return subtractMonths(today, 3);

      case WordFilterOption.lastMonth:
        return subtractMonths(today, 1);

      case WordFilterOption.lastWeek:
        return DateTime(
          today.year,
          today.month,
          today.day - 6,
        );
    }
  }

  // ==========================================================================
  // 📋 KELİMELERİ TARİHE GÖRE FİLTRELE
  // ==========================================================================

  static List<Word> filterWords(
      List<Word> words,
      WordFilterOption filter,
      ) {
    // 📌 Tümü seçildiyse bütün kelimeleri döndür.
    if (filter == WordFilterOption.all) {
      return words;
    }

    final today = todayStart();

    final tomorrow = DateTime(
      today.year,
      today.month,
      today.day + 1,
    );

    final startDate = getStartDate(
      filter,
      referenceDate: today,
    );

    if (startDate == null) {
      return words;
    }

    return words.where((word) {
      final date = parseDate(word.createdAt);

      // Tarihi olmayan veya geçersiz olan kayıtlar
      // tarih filtrelerine dahil edilmez.
      if (date == null) return false;

      // Başlangıç tarihi dahil, yarının başlangıcı hariç.
      return !date.isBefore(startDate) &&
          date.isBefore(tomorrow);
    }).toList();
  }

  // ==========================================================================
  // 📊 BÜTÜN TARİH GRUPLARININ KELİME SAYILARI
  // ==========================================================================
  //
  // Her kelimenin tarihi yalnızca bir kez dönüştürülür.
  // Böylece gereksiz tarih dönüşümleri önlenir.
  //
  // ==========================================================================

  static Map<WordFilterOption, int> calculateCounts(
      List<Word> words,
      ) {
    final counts = <WordFilterOption, int>{
      for (final option in WordFilterOption.values)
        option: 0,
    };

    // 📌 Tüm kelimelerin sayısı
    counts[WordFilterOption.all] = words.length;

    final today = todayStart();

    final tomorrow = DateTime(
      today.year,
      today.month,
      today.day + 1,
    );

    // 📌 Her filtre için başlangıç tarihini bir kez hesapla.
    final startDates = <WordFilterOption, DateTime>{
      for (final option in WordFilterOption.values)
        if (option != WordFilterOption.all)
          option: getStartDate(
            option,
            referenceDate: today,
          )!,
    };

    // 📌 Bütün kelimeleri kontrol et.
    for (final word in words) {
      final date = parseDate(word.createdAt);

      if (date == null || !date.isBefore(tomorrow)) {
        continue;
      }

      // 📌 Kelimenin dahil olduğu tarih gruplarını artır.
      for (final entry in startDates.entries) {
        if (!date.isBefore(entry.value)) {
          counts[entry.key] = counts[entry.key]! + 1;
        }
      }
    }

    return counts;
  }
}
