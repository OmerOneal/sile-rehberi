# Şile Mekan Rehberi

Işık Üniversitesi (Şile kampüsü) öğrencileri için Şile'deki mekanları tanıtan rehber site. Üniversite web tasarım dersi projesi. Site dili: Türkçe.

## Kısıtlar
- Sadece HTML + CSS. JavaScript, framework, build aracı, harici kütüphane veya harici font YOK.
- GitHub Pages'te çalışacak statik yapı. Göreli yollar kullan; dosya adları küçük harf, Türkçe karakter ve boşluk içermesin (GitHub Pages büyük/küçük harfe duyarlı).
- Responsive (mobil öncelikli).
- Tek ortak CSS dosyası: `css/style.css`. Tüm mekan sayfaları aynı şablonu paylaşır.

## Klasör yapısı
```
index.html          ana sayfa (kategoriler + mekan kartları)
css/style.css       ortak stil
mekanlar/*.html     20 mekan sayfası, hepsi aynı yapıda (örnek: mekanlar/coffee-factory.html)
resimler/           kullanıcının çektiği fotoğraflar (değiştirme)
resimler/ek/        telifsiz ek görseller (kaynak + lisans sayfa altında)
DOGRULAMA.md        her veri alanının değeri, kaynağı ve kontrol tarihi
araclar/            sitenin parçası DEĞİL: sayfa üretici ve verisi
  uret.ps1          index.html + mekanlar/*.html'i veri/'den yeniden üretir
  rotalar.ps1       veri/rotalar.csv'yi OSRM ile yeniden hesaplar
  seferler.ps1      veri/seferler.csv'yi İETT planlı sefer saatlerinden yeniden çeker
  veri/             google.json (Google kartları), iett.csv (İETT durakları), rotalar.csv, seferler.csv (İETT sefer saatleri), yorumlar.csv (Google yorum alıntıları, | ile ayrılmış)
```

- HTML sayfalarını elle değil `araclar/uret.ps1` ile değiştir (`powershell -ExecutionPolicy Bypass -File araclar\uret.ps1`); elle yapılan değişiklik bir sonraki üretimde silinir. .ps1 dosyaları UTF-8 **BOM'lu** kalmalı (Windows PowerShell 5.1 Türkçe karakter).
- Kategoriler ve renk sınıfları: Kahve & Tatlı (`kat-kahve`), Restoran & Ocakbaşı (`kat-restoran`), Pub & Lounge (`kat-pub`), Hızlı Yemek (`kat-hizli`), Gezi & Doğa (`kat-gezi`), Özel Günler & Aktivite (`kat-ozel`). Mekan sayfasında `<body class="kat-…">` vurgu rengini belirler.
- Kullanıcı kararları: ulaşımın başlangıç noktası kampüs önündeki **Işık Üniversitesi Kampüsü durağı** (Şile yönü, 202232), sayfada açıkça yazılır; süreler "tahmini" kalır. Telefonda Google'daki numara, kategoride tabela esas alınır.
- Veri kaynakları (ayrıntı DOGRULAMA.md'de): Google Haritalar mekan kartı (adres, puan, yorum sayısı, telefon), İBB İETT açık veri (hat/durak), OSRM/OpenStreetMap (tahmini süreler).

## Her mekan sayfasında zorunlu bölümler
1. Okuldan arabasız ulaşım: taksi (durak + telefon + süre), toplu taşıma (adım adım, süre), uygunsa yürüyüş. Okul servisi yok.
2. Konum: açık adres + gömülü Google Maps iframe + "Haritada aç" bağlantısı.
3. Google puanı ve yorum sayısı (örn. 4,5 / 1.234 yorum) + son kontrol tarihi.
4. Google'da öne çıkan 3 yorum: kısa alıntı, "Google yorumu" etiketiyle.

## Veri doğruluğu kuralı (çok önemli)
- Puan, yorum sayısı, yorum metni, adres, hat/durak adı, telefon ve süreleri ASLA uydurma veya tahmin etme.
- Doğrulanan her bilginin kaynağını `DOGRULAMA.md`'ye yaz.
- Doğrulanamayan alanı sayfada `<span class="dogrulanacak">[DOĞRULANACAK]</span>` ile görünür bırak.
- Hesaplanan değerler (ör. rota servisinden süre) "tahmini" olarak işaretlenir.

## Çalışma şekli
- Commit atmadan önce kullanıcıya sor. Push yapma.
