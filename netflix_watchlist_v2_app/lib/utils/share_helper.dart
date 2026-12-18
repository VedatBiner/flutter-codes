// 📃 <----- lib/utils/share_helper.dart ----->
//
// ============================================================================
// 📤 ShareHelper – Yedek Dosyaları Paylaşma Yardımcısı
// ============================================================================
//
// Bu yardımcı dosya, uygulama tarafından oluşturulan yedek dosyaları
// (CSV, JSON, Excel, SQL vb.) kolayca paylaşmak için tasarlanmıştır.
//
// ---------------------------------------------------------------------------
// 🔹 İşlev: shareBackupFolder()
// ---------------------------------------------------------------------------
// • Download/{appName} klasöründeki tüm dosyaları kontrol eder.
// • Dosyalar varsa share_plus paketiyle sistem paylaşım ekranını açar.
// • Kullanıcının paylaşım işlemi sonucunu kontrol eder.
// • Paylaşım sonucunu konsola log olarak yazar.
//
// ---------------------------------------------------------------------------
// 🔹 Özellikler
// ---------------------------------------------------------------------------
// • Cihazın Download klasörünü hedef alır.
// • Dosya listesi otomatik oluşturulur.
// • Dosya yoksa veya dizin yoksa konsola bilgilendirici log düşer.
// • external_path paketi kullanılmaz.
// • Dosya listeleme işlemi asenkron olarak gerçekleştirilir.
// • SharePlus.instance.share() kullanılır.
// • Paylaşım sonuçları ShareResultStatus üzerinden kontrol edilir.
//
// Android Download klasörü doğrudan aşağıdaki yol üzerinden hedeflenir.
//
// /storage/emulated/0/Download
//
// ---------------------------------------------------------------------------
// 🔹 Desteklenen Dosyalar
// ---------------------------------------------------------------------------
// • CSV  → Virgülle ayrılmış veri dosyaları
// • JSON → Yapılandırılmış veri dosyaları
// • XLSX → Excel çalışma kitapları
// • SQL  → Veritabanı yedek dosyaları
//
// Klasör içerisinde bulunan diğer dosya türleri de paylaşım listesine
// dahil edilir.
//
// ---------------------------------------------------------------------------
// 🔹 Kullanım Örneği
// ---------------------------------------------------------------------------
//
// import '../utils/share_helper.dart';
//
// await shareBackupFolder();
//
// ---------------------------------------------------------------------------
// 🔹 Gereken İzinler
// ---------------------------------------------------------------------------
// Download klasörüne doğrudan erişim için gerekli depolama izinleri
// uygulamanın Android sürümüne ve depolama yapılandırmasına bağlıdır.
//
// İzin kontrolü storage_permission_helper.dart tarafından yönetilir.
//
// Bu yardımcı dosya içerisinde yeniden izin talebinde bulunulmaz.
//
// ---------------------------------------------------------------------------
// 🔹 Android Çoklu Dosya Paylaşımı
// ---------------------------------------------------------------------------
// Bazı Android sürümlerinde ve emülatörlerde birden fazla dosyayla
// birlikte metin gönderildiğinde aşağıdaki uyarı oluşabilmektedir.
//
// android.intent.extra.TEXT
// expected ArrayList<java.lang.CharSequence> but value was String
//
// Bu nedenle paylaşım sırasında yalnızca dosyalar gönderilir.
// Ek olarak text parametresi kullanılmaz.
//
// ---------------------------------------------------------------------------
// 🔹 Mimari Sorumluluk
// ---------------------------------------------------------------------------
// Bu dosya yalnızca mevcut yedek dosyalarının paylaşılmasını yönetir.
//
// • Yeni yedek dosyası oluşturmaz.
// • CSV veya JSON verilerini değiştirmez.
// • Excel dosyası üretmez.
// • Klasör oluşturmaz.
// • Dosya silmez.
// • Kullanıcı arayüzü oluşturmaz.
//
// Yedek oluşturma işlemleri ExportRepository ve ExportFileService
// tarafından gerçekleştirilir.
//
// ============================================================================


// 📌 Dart hazır paketleri
import 'dart:developer';
import 'dart:io';

// 📌 Harici paketler
import 'package:path/path.dart';
import 'package:share_plus/share_plus.dart';

// 📌 Uygulama sabitleri
import '../constants/file_info.dart';


/// ============================================================================
/// 📤 shareBackupFolder()
/// ============================================================================
///
/// Download/{appName} klasöründeki mevcut yedek dosyalarını paylaşmak
/// amacıyla cihazın sistem paylaşım penceresini açar.
///
/// ---------------------------------------------------------------------------
/// 🔹 Fonksiyonun çalışma akışı
/// ---------------------------------------------------------------------------
///
/// 1️⃣ Download/{appName} klasör yolunu oluşturur.
///
/// 2️⃣ Hedef klasörün mevcut olup olmadığını kontrol eder.
///
/// 3️⃣ Klasör içerisinde bulunan dosyaları asenkron olarak listeler.
///
/// 4️⃣ Paylaşılabilecek dosya bulunmuyorsa konsola bilgi yazar
///    ve işlemi sonlandırır.
///
/// 5️⃣ File nesnelerini share_plus paketinin kullandığı XFile
///    nesnelerine dönüştürür.
///
/// 6️⃣ ShareParams nesnesini hazırlayarak paylaşım parametrelerini
///    oluşturur.
///
/// 7️⃣ SharePlus.instance.share() ile sistem paylaşım penceresini açar.
///
/// 8️⃣ Paylaşım sonucunu ShareResultStatus üzerinden değerlendirir.
///
/// 9️⃣ İşlem sonucunu konsola kaydeder.
///
/// ---------------------------------------------------------------------------
/// 🔹 Paylaşım sonuçları
/// ---------------------------------------------------------------------------
///
/// • ShareResultStatus.success
///   Sistem başarılı bir paylaşım sonucu bildirmiştir.
///
/// • ShareResultStatus.dismissed
///   Kullanıcı paylaşım işlemini iptal etmiştir.
///
/// • ShareResultStatus.unavailable
///   İlgili platform paylaşım sonucunu bildirememektedir.
///
/// ---------------------------------------------------------------------------
/// 🔹 Hata yönetimi
/// ---------------------------------------------------------------------------
///
/// Dosya erişimi veya paylaşım sırasında oluşabilecek hatalar try/catch
/// bloğu içerisinde yakalanır.
///
/// Hata mesajı ve StackTrace bilgileri dart:developer paketindeki
/// log() fonksiyonu kullanılarak konsola yazılır.
///
/// Log çıktıları konsolda `[share_helper]` etiketiyle görünür.
///
/// ---------------------------------------------------------------------------
/// ⚠️ Önemli Not
/// ---------------------------------------------------------------------------
///
/// Dosya paylaşımı için gerekli depolama erişiminin daha önce
/// sağlanmış olması beklenmektedir.
///
/// Bu işlem normalde klasör hazırlama veya export aşamasında yapılır.
///
// ignore: unintended_html_in_doc_comment
/// Mevcut fonksiyon Future<void> döndürdüğü için paylaşım sonucu
/// yalnızca bu fonksiyon içerisinde değerlendirilir.
///
/// ============================================================================

Future<void> shareBackupFolder() async {
  // --------------------------------------------------------------------------
  // 🏷 Log etiketi
  // --------------------------------------------------------------------------
  //
  // Bu fonksiyon tarafından oluşturulan log kayıtlarının konsolda
  // kolayca ayırt edilebilmesini sağlar.
  //
  const tag = 'share_helper';

  try {
    // ------------------------------------------------------------------------
    // 📁 1️⃣ Download/{appName} klasör yolunu oluştur
    // ------------------------------------------------------------------------
    //
    // external_path paketi kaldırıldığı için Android Download dizinini
    // doğrudan kullanıyoruz.
    //
    // appName bilgisi file_info.dart içerisinden alınmaktadır.
    //
    // Örnek klasör yolu:
    //
    // /storage/emulated/0/Download/netflix_watchlist_v2_app
    //
    // join() fonksiyonu klasör yollarının birleştirilmesini sağlar.
    //

    final folderPath = join(
      '/storage/emulated/0/Download',
      appName,
    );

    final dir = Directory(folderPath);

    log(logLine, name: tag);

    log(
      '📁 Paylaşım klasörü: $folderPath',
      name: tag,
    );

    // ------------------------------------------------------------------------
    // 📂 2️⃣ Hedef dizin mevcut mu?
    // ------------------------------------------------------------------------
    //
    // Kullanıcı henüz yedek oluşturmamış veya Download klasöründeki
    // yedek dizinini manuel olarak silmiş olabilir.
    //
    // Böyle bir durumda paylaşım işlemine devam edilmez.
    //
    // Yeni bir klasör oluşturulmasına da gerek yoktur.
    //

    if (!await dir.exists()) {
      log(
        '⚠️ Dizin bulunamadı: $folderPath',
        name: tag,
      );

      return;
    }

    // ------------------------------------------------------------------------
    // 📜 3️⃣ Dizin içerisindeki tüm dosyaları al
    // ------------------------------------------------------------------------
    //
    // Directory.list() kullanılarak klasör içeriği asenkron olarak
    // okunmaktadır.
    //
    // Önceki sürümde kullanılan listSync() dosya listeleme işlemi
    // tamamlanıncaya kadar çalışan isolate'ı bekletiyordu.
    //
    // Asenkron listeleme özellikle çok sayıda dosyanın bulunduğu
    // klasörlerde kullanıcı arayüzünün akıcılığına katkı sağlar.
    //
    // recursive: false
    //   Alt klasörlerin içerisindeki dosyaları listelemez.
    //
    // followLinks: false
    //   Sembolik bağlantıların hedeflerini takip etmez.
    //
    // whereType<File>()
    //   Yalnızca File türündeki nesneleri seçer.
    //   Klasörler ve bağlantılar paylaşım listesine dahil edilmez.
    //

    final entities = await dir
        .list(
      recursive: false,
      followLinks: false,
    )
        .toList();

    final files = entities.whereType<File>().toList();

    // ------------------------------------------------------------------------
    // ⚠️ 4️⃣ Paylaşılabilecek dosya mevcut mu?
    // ------------------------------------------------------------------------
    //
    // Klasör mevcut olmasına rağmen içerisinde herhangi bir
    // dosya bulunmayabilir.
    //
    // Boş bir dosya listesiyle paylaşım işlemi başlatılmaz.
    //

    if (files.isEmpty) {
      log(
        '⚠️ Paylaşılacak dosya bulunamadı.',
        name: tag,
      );

      return;
    }

    log(
      '📦 Paylaşılacak dosya sayısı: ${files.length}',
      name: tag,
    );

    // ------------------------------------------------------------------------
    // 📋 Paylaşılacak dosyaların isimlerini konsola yaz
    // ------------------------------------------------------------------------
    //
    // basename() fonksiyonu dosyanın tam yolundan yalnızca
    // dosya adını elde etmek için kullanılır.
    //
    // Böylece hangi yedek dosyalarının paylaşım listesine
    // dahil edildiği kolayca kontrol edilebilir.
    //

    for (final file in files) {
      log(
        '📄 ${basename(file.path)}',
        name: tag,
      );
    }

    // ------------------------------------------------------------------------
    // 📦 5️⃣ File → XFile dönüşümü
    // ------------------------------------------------------------------------
    //
    // share_plus paketi dosya paylaşımı için XFile listesi bekler.
    //
    // Dart içerisindeki File nesnelerinin dosya yolları kullanılarak
    // her dosya için bir XFile nesnesi oluşturulur.
    //
    // Bu işlem sırasında mevcut dosyaların içerikleri değiştirilmez.
    //

    final xFiles = files
        .map((file) => XFile(file.path))
        .toList();

    // ------------------------------------------------------------------------
    // ⚙️ 6️⃣ Paylaşım parametrelerini hazırla
    // ------------------------------------------------------------------------
    //
    // share_plus paketinin güncel kullanımında paylaşılacak bilgiler
    // ShareParams nesnesi içerisinde tanımlanmaktadır.
    //
    // files:
    //   Paylaşılacak dosyaları içeren XFile listesidir.
    //
    // Önemli:
    //
    // Çoklu dosya paylaşımında bazı Android sürümleri ve emülatörler
    // android.intent.extra.TEXT için aşağıdaki uyarıyı üretebilmektedir.
    //
    // expected ArrayList<java.lang.CharSequence> but value was String
    //
    // Bu nedenle text parametresi özellikle kullanılmamaktadır.
    //

    final shareParams = ShareParams(
      files: xFiles,
    );

    // ------------------------------------------------------------------------
    // 📤 7️⃣ Sistem paylaşım penceresini aç
    // ------------------------------------------------------------------------
    //
    // SharePlus.instance üzerinden share_plus paketinin mevcut
    // paylaşım servisine erişilir.
    //
    // share() metodu hazırlanan parametreleri kullanarak cihazın
    // sistem paylaşım penceresini açar.
    //
    // Kullanıcı cihazında bulunan uygun uygulamalar arasından
    // tercih ettiği paylaşım uygulamasını seçebilir.
    //
    // Örneğin:
    //
    // • WhatsApp
    // • Gmail
    // • Google Drive
    // • Bluetooth
    // • Telegram
    //
    // Kullanılabilir uygulamalar cihazın yapılandırmasına ve
    // paylaşılacak dosya türlerine göre değişebilir.
    //
    // İşlem tamamlandığında ShareResult nesnesi elde edilir.
    //

    final result = await SharePlus.instance.share(
      shareParams,
    );

    // ------------------------------------------------------------------------
    // 📊 8️⃣ Paylaşım sonucunu değerlendir
    // ------------------------------------------------------------------------
    //
    // ShareResult nesnesinin status özelliği üzerinden sistemin
    // bildirdiği paylaşım sonucu kontrol edilir.
    //
    // Böylece kullanıcı paylaşım ekranını kapattığında yanlış bir
    // başarı mesajının konsola yazılması önlenir.
    //
    // Not:
    // Başarılı sonuç, dosyanın karşı tarafa kesin olarak ulaştığını
    // garanti etmez. İşletim sisteminin bildirdiği paylaşım sonucudur.
    //

    switch (result.status) {
      case ShareResultStatus.success:
        log(
          '✅ Sistem paylaşım işlemini başarılı olarak bildirdi.',
          name: tag,
        );

        break;

      case ShareResultStatus.dismissed:
        log(
          'ℹ️ Paylaşım işlemi kullanıcı tarafından iptal edildi.',
          name: tag,
        );

        break;

      case ShareResultStatus.unavailable:
        log(
          '⚠️ Platform paylaşım sonucunu bildiremedi.',
          name: tag,
        );

        break;
    }
  } catch (e, st) {
    // ------------------------------------------------------------------------
    // 🚨 9️⃣ Hata yönetimi
    // ------------------------------------------------------------------------
    //
    // Aşağıdaki durumlarda hata oluşabilir.
    //
    // • Depolama erişiminin bulunmaması
    // • Dosya okuma hatası
    // • Dosyanın paylaşım sırasında silinmesi
    // • Android paylaşım servisinde problem oluşması
    // • Platform kaynaklı beklenmeyen hatalar
    //
    // Hata mesajı ve StackTrace bilgileri konsola yazılır.
    //

    log(
      '🚨 Paylaşım hatası: $e',
      name: tag,
      error: e,
      stackTrace: st,
    );
  } finally {
    // ------------------------------------------------------------------------
    // 🏁 Paylaşım işlemini sonlandır
    // ------------------------------------------------------------------------
    //
    // İşlem başarılı olsa da hata oluşsa da veya fonksiyondan
    // erken çıkılsa da bu bölüm çalıştırılır.
    //
    // Konsol kayıtlarının okunabilirliğini artırmak amacıyla
    // ayırıcı çizgi yazdırılır.
    //

    log(logLine, name: tag);
  }
}