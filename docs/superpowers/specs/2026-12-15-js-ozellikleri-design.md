# JS özellikleri: tasarım (kısa)

Tarih: 2026-12-15 · Durum: onaylandı (A seçeneği), kullanıcı gördükten sonra düzeltme isteyebilir.

## Amaç ve neden
JS yasağı kalktı. Mekan sayısı artacak (yeni mekanlar henüz belli değil). Kullanıcının gerekçesi: "kullanabilecekken neden kullanmayalım", ayrıca aktif (canlı) veri çekmek işlevsel olur. JS'li sürüm şimdiden hazırlanır; yeni mekanlar üretici betikle eklendiğinde JS özelliklerine kendiliğinden girer.

## Hedefler
1. **Ana sayfa: arama, filtre, sıralama.** Yazdıkça kartları süzen arama kutusu; kategori çipine tıklayınca yalnızca o kategori; sıralama: varsayılan / puana göre / en yakın (taksi süresi).
2. **Canlı hava, mahalle bazında ("Şile'de şu an").** Open-Meteo'dan (anahtarsız, CORS açık) sıcaklık, hava durumu, rüzgâr. Ana sayfada mekanların bulunduğu mahalleler satır satır (aynı ölçüm noktasına düşen mahalleler tek satırda); her mekan sayfasında kendi mahallesi. Dalga yüksekliği yalnız ana sayfada bir kez, "Şile açıklarında" diye (deniz verisi ~14 km açıktaki ızgaradan geliyor). Kaynak ve çekilme saati yazılır. Kullanıcı kararı: sıralama kategori içinde kalır.
3. **Otobüs: sıradaki kalkış ve son dönüş.** Elimizdeki İETT planından (seferler.csv) o günün günü/saatine göre hesaplanır: Şile yönünde sıradaki ilk durak kalkışları ve Şile'den son dönüşe kalan süre. "Planlı saat, ilk duraktan kalkış" diye etiketlenir.

## Non-goal / anti-goal
- Canlı otobüs konumu yok (İETT tarayıcıya izin vermiyor; C seçeneği sonraya). Kod, sonradan bir aracı sunucu bağlanabilecek şekilde ayrı modülde tutulur.
- Google verisi canlı çekilmez (API anahtarı sayfada açık kalır).
- JS kapalıyken site bugünkü gibi çalışmalı (bütün içerik HTML'de; JS yalnızca ekler). Canlı veri gelmezse kutu sessizce gizlenir ya da "alınamadı" der; asla uydurma değer göstermez.
- Dış kütüphane, framework, build aracı yok.

## Kısıtlar
- GitHub Pages, göreli yollar, küçük harf dosya adları.
- Sayfalar `araclar/uret.ps1` ile üretilir: JS'in ihtiyaç duyduğu veri (kategori, puan, yorum sayısı, taksi süresi, sefer saatleri, koordinat) üretici tarafından HTML'e (data-* öznitelikleri / gömülü JSON) yazılır.
- Hesaplanan değerler "tahmini"/"planlı" olarak işaretlenir (veri doğruluğu kuralı).

## Yaklaşımlar
- **A (seçilen):** Yalnızca tarayıcıdan çekilebilen canlı veri (Open-Meteo) + plandan hesap + arama/filtre/sıralama. Hesap ve bakım gerektirmez.
- B: A + GitHub Actions ile günlük otomatik veri güncelleme. Reddedildi: repoya sürekli otomatik commit; canlı otobüs yine yok.
- C: A + Cloudflare Worker aracı sunucu ile canlı otobüs konumu. Ertelendi: ekipten hesap ve bakım sorumlusu gerekir.

## Kurucuya kalanlar
- Dosya düzeni: `js/site.js` (tek dosya veya küçük modüller), stil `css/style.css` içinde.
- Hava kodu → Türkçe metin/emoji eşlemesi, kutunun görünümü, önbellek (ör. sessionStorage, 15 dk).
- Belgeler: `CLAUDE.md` ve `SECURITY.md` JS'e göre güncellenir; `DOGRULAMA.md`'ye Open-Meteo kaynağı eklenir.
