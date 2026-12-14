// 📃 <----- lib/utils/share_helper.dart ----->
//
// Bu yardımcı dosya, uygulama tarafından oluşturulan yedek dosyaları
// (CSV, JSON, Excel, SQL) kolayca paylaşmak için tasarlanmıştır.
//
// 🔹 İşlev: shareBackupFolder()
//   → Download/{appName} klasöründeki tüm dosyaları kontrol eder.
//   → Dosyalar varsa share_plus paketiyle sistem paylaşım ekranını açar.
//   → Paylaşım sonucunu kontrol eder.
//
// 🔹 Özellikler:
//   • Assets değil, cihazın Download klasörünü hedef alır.
//   • Dosya listesi otomatik oluşturulur.
//   • Dosya yoksa veya dizin yoksa konsola bilgilendirici log düşer.
//   • Güncel SharePlus API'sini kullanır.
//   • Çoklu dosya paylaşımını destekler.
//   • Android Intent EXTRA_TEXT uyarısını önlemek için
//     text yerine subject parametresi kullanılır.
//   • Paylaşım sonucu kontrol edilir.
//
// 🔹 Kullanım Örneği:
//     import '../utils/share_helper.dart';
//     await shareBackupFolder();
//
// 🔹 Gereken izinler:
//   • Android 11+ : Mevcut doğrudan dosya erişim yönteminde
//     MANAGE_EXTERNAL_STORAGE izni gerekebilir.
//   • Android 10- : STORAGE izni gerekebilir.
//
// ---------------------------------------------------------------------------

// 📌 Dart hazır paketleri
import 'dart:developer';
import 'dart:io';

// 📌 Flutter hazır paketleri
import 'package:path/path.dart';
import 'package:share_plus/share_plus.dart';

// 📌 Yardımcı yüklemeler
import '../constants/file_info.dart';

/// ===========================================================================
/// 📤 YEDEK DOSYALARINI PAYLAŞ
/// ===========================================================================
///
/// Download/{appName} klasöründeki yedek dosyaları paylaşır.
///
/// Fonksiyon:
///  - Download dizinini kontrol eder.
///  - Hedef uygulama klasörünü kontrol eder.
///  - Klasör içerisindeki dosyaları listeler.
///  - Dosyaları XFile listesine dönüştürür.
///  - Sistemin paylaşım ekranını açar.
///  - Paylaşım sonucunu kontrol eder.
///  - Hataları konsola log olarak yazar.
///
/// ⚠️ Not:
/// Mevcut dosya erişim yöntemi için gerekli depolama izinlerinin
/// önceden verilmiş olması gerekir.
///
/// ===========================================================================
Future<void> shareBackupFolder() async {
  const tag = 'share_helper';

  try {
    log(logLine, name: tag);
    log('📤 Yedek dosyaları paylaşma işlemi başlatıldı.', name: tag);

    // ==========================================================
    // 📁 DOWNLOAD DİZİNİ
    // ==========================================================

    // ExternalPath artık kullanılmıyor.
    // Android Download klasörü doğrudan hedeflenir.

    const downloadDir = '/storage/emulated/0/Download';

    // Hedef uygulama klasörü
    final folderPath = join(downloadDir, appName);

    final dir = Directory(folderPath);

    log('📂 Hedef klasör: $folderPath', name: tag);

    // ==========================================================
    // 📂 DİZİN KONTROLÜ
    // ==========================================================

    if (!await dir.exists()) {
      log('⚠️ Dizin bulunamadı: $folderPath', name: tag);
      return;
    }

    // ==========================================================
    // 📜 DOSYALARI LİSTELE
    // ==========================================================

    // Yalnızca File türündeki nesneleri al.
    // Alt klasörler paylaşım listesine dahil edilmez.

    final files = dir.listSync().whereType<File>().toList();

    // Dosya bulunamadıysa işlemi sonlandır.

    if (files.isEmpty) {
      log('⚠️ Paylaşılacak dosya bulunamadı.', name: tag);
      return;
    }

    log('📦 Paylaşılacak dosya sayısı: ${files.length}', name: tag);

    // Paylaşılacak dosya isimlerini konsola yaz.

    for (final file in files) {
      log('📄 ${basename(file.path)}', name: tag);
    }

    // ==========================================================
    // 🔄 XFILE LİSTESİ OLUŞTUR
    // ==========================================================

    final xFiles = files.map((file) {
      return XFile(file.path);
    }).toList();

    log('📤 Sistem paylaşım ekranı açılıyor...', name: tag);

    final result = await SharePlus.instance.share(
      ShareParams(files: xFiles, subject: '$appName yedek dosyaları'),
    );

    // ==========================================================
    // 📊 PAYLAŞIM SONUCUNU KONTROL ET
    // ==========================================================

    switch (result.status) {
      // Paylaşım hedefi başarıyla seçildi.
      case ShareResultStatus.success:
        log('✅ Paylaşım işlemi başarılı olarak bildirildi.', name: tag);
        break;

      // Kullanıcı paylaşım ekranını kapattı.
      case ShareResultStatus.dismissed:
        log('⚠️ Kullanıcı paylaşım işlemini iptal etti.', name: tag);
        break;

      // Platform paylaşım sonucunu bildirmedi.
      case ShareResultStatus.unavailable:
        log('ℹ️ Paylaşım sonucu alınamadı.', name: tag);
        break;
    }
  } catch (e, stackTrace) {
    // ==========================================================
    // 🚨 HATA YÖNETİMİ
    // ==========================================================

    log('🚨 Paylaşım hatası: $e', name: tag, error: e, stackTrace: stackTrace);
  } finally {
    // ==========================================================
    // 📌 İŞLEM SONU
    // ==========================================================

    log(logLine, name: tag);
  }
}
