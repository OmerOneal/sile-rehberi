# Veri doğrulama kaydı

Kontrol tarihi: **15.12.2026**. Durum işaretleri:
- ✅ doğrulandı: birincil kaynakta görüldü
- 🧮 hesaplandı: rota servisiyle tahmin edildi, sitede "tahmini" etiketli
- ❌ doğrulanamadı: sitede `[DOĞRULANACAK]` olarak duruyor

## Kaynaklar ve yöntem

| Veri | Kaynak | Durum |
|---|---|---|
| Mekan adı, adres, koordinat, telefon, Google puanı, yorum sayısı | Google Haritalar'ın herkese açık gömülü harita sayfası (`maps.google.com/maps?cid=…&output=embed`), Google'ın kendi mekan kartı verisi. Her mekanın Google bağlantısı aşağıdaki tabloda. | ✅ |
| Hatlar, duraklar, durak sırası ve yönü | İBB İETT açık veri servisi (`api.ibb.gov.tr/iett/ibb/ibb.asmx`, `DurakDetay_GYY`), hat 139, 139A, 139T | ✅ |
| Okul adresi; 139/139A/139T ve dolmuş bilgisi | https://www.isikun.edu.tr/en/contact | ✅ |
| Taksi durağı | Google Haritalar: "Şile Taksi", Terminal Meydanı No:10, (0216) 711 21 27. "Şile taksi durağı", "taksi Kumbaba Şile", "taksi Meşrutiyet Şile" aramalarının hepsinde dönen tek durak. Rehber siteleri (taksi724.com, sektordizini.com) aynı numarayı veriyor. | ✅ |
| Süre ve mesafe | OSRM, routing.openstreetmap.de (© OpenStreetMap katkıcıları). Araç süresi serbest akış, trafik ve bekleme dahil değil. Otobüs süresi = araç süresi, ara duraklar dahil değil. | 🧮 |
| Casa Lavanda'nın Michelin bilgisi | https://guide.michelin.com/tr/tr/istanbul-province/istanbul/restaurant/casa-lavanda | ✅ |
| Google yorum metinleri | Google Haritalar mekan panelinin kendi veri yanıtı (`/maps/preview/place`, 15.12.2026). Google'ın panelde gösterdiği sırayla ilk 3 metinli yorum alındı; beğeni sayısı veride güvenilir biçimde ayırt edilemediği için "en çok beğenilen" değil, Google'ın "öne çıkan" sırası esas. 200 karakteri aşan metin yalnızca cümle sonundan kırpılıp "…" eklendi, kelime ve yazım değiştirilmedi. Yazar adı ad + soyadın baş harfi olarak kısaltıldı. Hepsi Google'da Türkçe kayıtlı (çeviri yok). Veri: `araclar/veri/yorumlar.csv` Kullanıcı kararıyla Şile Kalesi'nin 3. yorumu (konu dışı) Google sırasındaki 4. yorumla değiştirildi. Panelde Tripadvisor gibi ortak sitelerden gelen yorumlar da olabiliyor; yalnızca kaynağı "Google" olanlar alındı (Casa Lavanda'da bir Tripadvisor yorumu atlandı). | ✅ 20 mekan |
| Otobüs sefer sıklığı | İBB açık veri servisi `PlanlananSeferSaati.asmx` → `GetPlanlananSeferSaati_json` (139, 139A, 139T), 15.12.2026; `araclar/seferler.ps1` → `araclar/veri/seferler.csv`. Saatler hattın ilk durağından kalkıştır (G: 139/139A Üsküdar, 139T Tepeüstü; D: 139T Tedaş Önü, 139A Ağva Merkez). Ortalama aralık = (son − ilk) / (sefer − 1). Kampüsten geçiş saati planda yok, sayfada yazılmadı. | ✅ |

## Ortak ulaşım verisi

| Alan | Değer |
|---|---|
| Okul | Meşrutiyet Mah., Üniversite Sok. No:2, 34980 Şile/İstanbul (OSM: 41.1696833, 29.5638991) |
| Biniş durağı | IŞIK ÜNİVERSİTESİ KAMPÜSÜ, **Şile yönü kodu 202232** (Üsküdar yönü 202231) |
| Şile yönü durak sırası (139 / 139A / 139T ortak) | Işık Üniv. Kampüsü → Meşrutiyet Köyü Sapağı → İhtisas Cad. → Ahmetli Köyü Sapağı → Sedir Sok. → **Kumbaba Sapağı (202262)** → **Belediye Dinlenme Tesisi (202891)** → 2. Merdiven Sok. → Üsküdar Cad. → Bayrak Cad. → **Şile Terminal (202291)**. 139T bunun ardından Şile Otobüs Terminali → Cumhuriyet Cad. → Şile Yeryüzü Pazarı → **Tedaş Önü (202321)** duraklarına devam ediyor. |
| **Başlangıç noktası** | Tüm süre ve mesafeler IŞIK ÜNİVERSİTESİ KAMPÜSÜ durağından (Şile yönü, 202232; İETT koordinatı 41.168286, 29.558893) hesaplandı. Kullanıcı kararı: kampüs içi yürüyüş süresi verilmiyor, başlangıç noktası sayfalarda açıkça yazıyor. |
| Taksi durağı → kampüs durağı | ~10,3 km, ~9 dk 🧮 |
| Şile Terminal → liman tarafı (139/139A alternatifi) | Şi'Ra ~1550 m/21 dk, Amara ~1710 m/23 dk, Fener ~1460 m/20 dk, Kale ~1910 m/26 dk 🧮 |

## Mekanlar (Google kartı ✅, süreler 🧮, başlangıç: kampüs durağı 202232)

| Sayfa | Google'daki ad ve adres | Koordinat | Puan / yorum | Telefon | Araba | Yürüyüş | İnilecek durak (hatlar), otobüs süresi | Google |
|---|---|---|---|---|---|---|---|---|
| amade | Amade Pide Kebap Lahmacun, Kumbaba, Kumbaba Cd. No:48, 34980 Şile/İstanbul | 41.1642818, 29.5830252 | **3,9** / 275 yorum | 0536 745 99 20 | ~3 dk / 2,7 km | ~32 dk / 2,4 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~780 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJo6NSRn0znkAR1fTAtjt2UEk) |
| amara | Amara Şile, Balibey, Fener Cd. No:3, 34980 Şile/İstanbul | 41.1797547, 29.6130469 | **4,0** / 458 yorum | (0216) 711 42 36 | ~7 dk / 7,6 km | ~84 dk / 6,3 km | TEDAŞ ÖNÜ (202321, 139T) ~6 dk; durak→mekan ~460 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJuQGBNwAznkARGY0OrRDF5R4) |
| atv-safari | Şile Atv Safari Saklıgöl, Saklıgöle geldiğinizde otoparkın üst tarafında ATVleri görebilirsiniz, Karamandere, 34980 Şile/İstanbul | 41.1178322, 29.5931609 | **4,5** / 114 yorum | 0531 969 94 52 | ~11 dk / 8,3 km | ~131 dk / 9,7 km | pratik bağlantı yok ❌ | [kart](https://www.google.com/maps/place/?q=place_id:ChIJ_y2PYbctnkAR4KehJPPvOH8) |
| balkon-burger | Balkon Burger, Kumbaba, Kumbaba Cd. No:119, 34734 Şile/İstanbul | 41.1666746, 29.5771799 | **4,6** / 360 yorum | 0546 712 20 20 | ~3 dk / 2,1 km | ~24 dk / 1,8 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~1350 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJa-3rBuEznkARVNTbFvj4cCY) |
| casa-lavanda | Casa Lavanda Boutique Hotel & Restaurant, Lavanda Hotel, Ulupelit, Seçilmiş Sok No:2, 34980 Şile/İstanbul | 41.0868255, 29.5120654 | **4,3** / 1.229 yorum | (0216) 736 56 40 | ~25 dk / 21,7 km | ~214 dk / 16,1 km | pratik bağlantı yok ❌ | [kart](https://www.google.com/maps/place/?q=place_id:ChIJaTmToXbIyhQR9P4KlGaCudI) |
| coffee-factory | The Coffee Factory Şile Kumbaba, Kumbaba, Barış Sk. No: 1, 34980 Şile/İstanbul | 41.1630269, 29.5872099 | **4,4** / 214 yorum | 0555 151 56 34 | ~4 dk / 3,1 km | ~37 dk / 2,8 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~420 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJLV6qBkwznkAROS6UnozCmCk) |
| dominos | Domino's Pizza Şile, Ahmetli, Üsküdar Cd. NO:312/1, 34983 Şile/İstanbul | 41.1612216, 29.5904098 | **3,9** / 690 yorum | – | ~4 dk / 4,2 km | ~42 dk / 3,2 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~170 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJdbSArfcynkARKfSAIjg7QlU) |
| eksi-limon | EKŞİ LİMON ŞİLE, Kumbaba, Kumbaba Cd. No:35, 34980 Şile/İstanbul | 41.1634647, 29.5846082 | **4,9** / 86 yorum | 0505 774 95 26 | ~4 dk / 2,8 km | ~34 dk / 2,5 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~630 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJM72LuH4znkARatxceDsAD6o) |
| gloria-jeans | Gloria Jean's Coffees Şile, Kumbaba, Kumbaba Cd. No:32A, 34980 Şile/İstanbul | 41.1639163, 29.5840818 | **4,8** / 417 yorum | 0532 421 87 18 | ~4 dk / 2,8 km | ~33 dk / 2,5 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~690 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJWVyhkpgznkAR31oZuE4-wSA) |
| green | Green Food And Drink, Çavuş, Üsküdar Cd. No:263, 34980 Şile/İstanbul | 41.1659329, 29.594052 | **4,8** / 213 yorum | (0216) 711 23 03 | ~4 dk / 4,7 km | ~48 dk / 3,6 km | BELEDİYE DİNLENME TESİSİ (202891, 139/139A/139T) ~4 dk; durak→mekan ~240 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJkzWjFewznkAR2JgXOjTKFMU) |
| hacili-selalesi | Hacılı şelalesi, Hacıllı, 34983 Şile/İstanbul | 41.0367471, 29.781833 | **4,0** / 336 yorum | – | ~43 dk / 40,8 km | ~504 dk / 37,8 km | pratik bağlantı yok ❌ | [kart](https://www.google.com/maps/place/?q=place_id:ChIJycqXM8AjnkARLiv6cXMPAkU) |
| iki-1a-kafasi | iKi 1A KAFASI PUB, no:30, Kumbaba, Kumbaba Cd., 34980 Şile/İstanbul | 41.1638565, 29.5841941 | **4,7** / 175 yorum | 0501 235 90 32 | ~4 dk / 2,8 km | ~33 dk / 2,5 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~680 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJmS9jbuYznkARMNvnYYrQzjc) |
| kafes-xl | Kafes XL, Kumbaba, Kumbaba Cd. no:34, 34980 Şile/İstanbul | 41.1640068, 29.5838392 | **4,5** / 357 yorum | 0540 464 19 07 | ~4 dk / 2,8 km | ~33 dk / 2,4 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~710 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJS0ig1Z0znkARL2LqYuohdGA) |
| kilimli-koyu | Kilimli Koyu Trekking Parkuru, Bucaklı, 34980 Şile/İstanbul | 41.141307, 29.8689274 | **4,2** / 381 yorum | – | ~40 dk / 46,6 km | ~650 dk / 48,9 km | pratik bağlantı yok ❌ | [kart](https://www.google.com/maps/place/?q=place_id:ChIJU_DDzPE7nkARJey13I3MPkI) |
| king-ciftligi | King Çiftliği, Karamandere, Evrim Caddesi No:55, 34983 Şile/İstanbul | 41.1275106, 29.5878527 | **4,2** / 756 yorum | 0533 703 76 55 | ~8 dk / 6,8 km | ~109 dk / 8,2 km | pratik bağlantı yok ❌ | [kart](https://www.google.com/maps/place/?q=place_id:ChIJ3zURz9ItnkARHfb3zSv4Z6g) |
| sile-feneri | Şile Deniz Feneri, Balibey Mh, Fener Cd., 34980 Şile/İstanbul | 41.177875, 29.6164229 | **4,6** / 9.330 yorum | 444 7 453 | ~7 dk / 7,7 km | ~84 dk / 6,3 km | TEDAŞ ÖNÜ (202321, 139T) ~6 dk; durak→mekan ~410 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJ6_80_fcynkARF9A33IC8YyA) |
| sile-kalesi | Şile kalesi, Hacı Kasım, İskele No:4, 34980 Şile/İstanbul | 41.1815992, 29.6091719 | **4,3** / 4.913 yorum | – | ~8 dk / 8,0 km | ~82 dk / 6,2 km | TEDAŞ ÖNÜ (202321, 139T) ~6 dk; durak→mekan ~630 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJL_XMa9QznkARUJ5O1_nxW-k) |
| sira-ocakbasi | Şi'Ra Ocakbaşı, Hacı Kasım, Liman Sk. No:14, 34980 Şile/İstanbul | 41.1787225, 29.6092773 | **4,2** / 273 yorum | 0505 661 81 80 | ~7 dk / 7,5 km | ~78 dk / 5,8 km | TEDAŞ ÖNÜ (202321, 139T) ~6 dk; durak→mekan ~430 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJWULWqzQznkARCq-3kyxA9y8) |
| snack-point | Snack Point, Kumbaba, Kumbaba Cd. No: 36/1, 34980 Şile/İstanbul | 41.1640036, 29.5837841 | **5,0** / 72 yorum | 0535 260 49 84 | ~4 dk / 2,8 km | ~33 dk / 2,4 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~710 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJqb3WVqIznkARmK-HWuxSzFI) |
| umut-kebap | Umut Kebap, Ahmetli, İstanbul Şile Yolu No:318, 34980 Şile/İstanbul | 41.1608536, 29.590398 | **4,2** / 387 yorum | – | ~4 dk / 4,1 km | ~43 dk / 3,2 km | KUMBABA SAPAĞI (202262, 139/139A/139T) ~4 dk; durak→mekan ~200 m | [kart](https://www.google.com/maps/place/?q=place_id:ChIJZ4E2Wk8znkAROp6FepvUgjY) |

Notlar:
- **Telefonlar:** kullanıcı kararıyla Google'daki numara esas alındı. Coffee Factory için şirketin mağaza sayfasında farklı numara var (0534 845 58 38), sitede Google'daki 0555 151 56 34 kullanılıyor.
- **King Çiftliği:** kullanıcı "at çiftliği" olarak verdi. Google'da Karamandere'deki "King Çiftliği" (kategori: tatil çiftliği) olarak kabul edildi (kullanıcı onayıyla, varsayım).
- **Balkon Burger:** posta kodu Google'da 34734 olarak geçiyor (diğerleri 34980). Olduğu gibi bırakıldı.
- **Kategori:** kullanıcı kararıyla tabela esas alındı (ör. Amara tabelasına göre Pub & Lounge'da; Google'da Türk restoranı).
- **Ek mekanlar** (kullanıcının listesi dışında, kategorileri doldurmak için): Şile Kalesi, Balkon Burger; Özel Günler & Aktivite için Şile ATV Safari Saklıgöl, Kilimli Koyu Trekking Parkuru, Hacılı Şelalesi.
- **Aktiviteler:** fiyat, çalışma saati ve parkur uzunluğu doğrulanmadı ve sitede yazılmadı.

## Canlı ve hesaplanan veri (JavaScript, 15.12.2026)

Bu değerler sayfada saklanmaz; ziyaretçinin tarayıcısı sayfa açılınca hesaplar veya çeker. Veri gelmezse kutu hiç görünmez.

| Alan | Kaynak | Not |
|---|---|---|
| Hava (sıcaklık, hissedilen, hava durumu, rüzgâr) | Open-Meteo Forecast API, `https://api.open-meteo.com/v1/forecast` (`current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m`) | Lisans CC BY 4.0; kutuda "Kaynak: Open-Meteo.com" ve verinin saati yazılır. Tarayıcıda 15 dk önbelleklenir (sessionStorage). |
| Dalga yüksekliği | Open-Meteo Marine API, `https://marine-api.open-meteo.com/v1/marine` (`current=wave_height`) | Nokta: Şile Feneri koordinatı (google.json). API bunu en yakın deniz ızgarasına bağlar (~41.29, 29.71; kıyıdan ~14 km açık). Bu yüzden yalnız ana sayfada bir kez, "Şile açıklarında" diye gösterilir. |
| Hava bölgeleri (mahalleler) | Mahalle adı: mekan adresindeki "… Mah." parçası (uret.ps1). Koordinat: o mahalledeki mekanların Google koordinatlarının ortalaması (`js/bolgeler.js`) | Open-Meteo yakın noktaları aynı ızgaraya bağlar; aynı ızgaraya düşen mahalleler ana sayfada tek satırda birleştirilir (15.12.2026: Kumbaba + Ahmetli + Çavuş, Balibey + Hacı Kasım). |
| "Sıradaki kalkış" ve "son dönüş" | `araclar/veri/seferler.csv` (İETT planı) → `js/seferler.js` | Planlı saat, hattın ilk durağından kalkış; İstanbul saatine göre hesaplanır. Resmi tatil planları veride yok. |

## Görseller

| Dosya | Kaynak | Lisans |
|---|---|---|
| resimler/*.jpeg | proje ekibi | – |
| resimler/ek/sile-kalesi-fenerden.jpg (ana sayfa kapağı; Commons 1920 px küçük kopyası, JPEG %82 ile yeniden sıkıştırıldı) | https://commons.wikimedia.org/wiki/File:%C5%9Eile_Kalesi_from_%C5%9Eile_Feneri,_%C5%9Eile,_%C4%B0stanbul_Turkey_2025.jpg (Zach1055, 08.06.2025) | CC BY-SA 4.0 |
| resimler/ek/sile-kalesi-1.jpg | https://commons.wikimedia.org/wiki/File:%C5%9Eile_Kalesi.jpg (Fatih Ahıskalı) | CC BY-SA 4.0 |
| resimler/ek/sile-kalesi-2.jpg | https://commons.wikimedia.org/wiki/File:%C5%9Eile_kalesi_1.jpg (Justinianus) | CC BY-SA 4.0 |
| resimler/ek/sakligol-1.jpg (ATV sayfası; gölün kendisi, ATV'ler değil) | https://commons.wikimedia.org/wiki/File:%C5%9Eile_Sakl%C4%B1g%C3%B6l_01.jpg (Justinianus) | CC BY-SA 4.0 |
| resimler/ek/kilimli-koyu-1.jpg (Kilimli Koyu; Commons koordinatı 41.141972, 29.873758, Google konumuna ~400 m) | https://commons.wikimedia.org/wiki/File:Kilimli_Koyu.jpg (Emregulerx) | CC BY-SA 4.0 |
| resimler/ek/agva-goksu-temsili.jpg (Hacılı Şelalesi için **temsili**: Ağva'da Göksu Deresi, şelalenin kendisi değil; sayfada belirtildi) | https://commons.wikimedia.org/wiki/File:A%C4%9Fva_-_G%C3%B6ksu_river_with_fishing_boats.jpg (Alena Belova for Exhibo) | CC BY-SA 4.0 |
| resimler/ek/hamburger-temsili.jpg (Balkon Burger için **temsili**: mekanın ürünü değil; sayfada belirtildi) | https://commons.wikimedia.org/wiki/File:NCI_Visuals_Food_Hamburger.jpg (Len Rizzi, National Cancer Institute) | Kamu malı |
| Balkon Burger, Kilimli Koyu, Hacılı Şelalesi | yok: sayfada işaretli yer tutucu | ❌ |

## Doğrulanamayanlar (sitede `[DOĞRULANACAK]`)

1. Google yorumları: 20 sayfanın hepsinde dolduruldu (bkz. kaynak tablosu).
2. Otobüslerin kampüs durağından geçiş saati ve 139A'nın dönüşte Şile'den geçiş saati (İETT planında yalnızca ilk duraktan kalkış var).
3. King Çiftliği, Casa Lavanda, ATV Safari, Kilimli Koyu ve Hacılı Şelalesi için başka hat veya dolmuş seçeneği (139/139A/139T ile pratik bağlantı yok).
4. Balkon Burger ve Hacılı Şelalesi için mekanın kendi fotoğrafı (şu an Commons'tan temsili görsel var; özgür lisanslı mekan fotoğrafı bulunamadı).
