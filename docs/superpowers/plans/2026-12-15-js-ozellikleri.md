# JS Özellikleri Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Siteye arama/filtre/sıralama, İETT planından "sıradaki kalkış / son dönüş" kutusu ve Open-Meteo'dan canlı hava-deniz kutusu eklemek; hepsi `araclar/uret.ps1` ile üretilen sayfalara kendiliğinden girsin.

**Architecture:** Saf hesaplar `js/hesap.js`'te (DOM'suz, test edilir). DOM bağlama `js/site.js` (filtre + sefer), canlı veri `js/canli.js` (Open-Meteo; ileride C seçeneğinin aracı sunucusu da buraya bağlanır). Sefer verisi `uret.ps1` tarafından `js/seferler.js` olarak üretilir; kart verisi `data-*` özniteliklerine yazılır. Hepsi klasik `<script defer>` (ES module değil: `file://` altında modüller çalışmaz, testler `file://` ile koşar).

**Tech Stack:** Düz JS (ES2017, kütüphanesiz), HTML, CSS, Windows PowerShell 5.1 üretici; testler Edge headless `--dump-dom` ile.

**Spec:** `docs/superpowers/specs/2026-12-15-js-ozellikleri-design.md`

## Global Constraints

- Dış kütüphane, framework, build aracı, harici font yok.
- JS kapalıyken bugünkü bütün içerik görünür kalır; JS'in eklediği kontroller/kutular HTML'de `hidden` gelir, JS açar.
- Canlı/hesaplanan değer gelmezse kutu gizli kalır; asla uydurma, `undefined`, `NaN` gösterilmez.
- Sefer saatleri "İETT planı, ilk duraktan kalkış" diye etiketlenir; hava kutusunda "Kaynak: Open-Meteo.com" bağlantısı ve çekilme saati yazılır (CC BY 4.0 atfı).
- Saat ve gün daima `Europe/Istanbul` saatine göre hesaplanır, cihazın saat dilimine göre değil.
- HTML yalnızca `uret.ps1` ile değişir; `js/seferler.js` de üretilir (elle düzenlenmez). `.ps1` dosyaları UTF-8 BOM'lu kalır.
- Dosya adları küçük harf, ASCII; göreli yollar (mekan sayfalarında `../js/...`).
- Commit YOK: CLAUDE.md gereği her görev sonunda değil, iş bitince kullanıcıya sorulur.

## Review Focus

1. Son seferden / son dönüşten sonra (ör. 23:30) sefer kutusu "Bugün başka planlı kalkış yok" / "Bugünün son dönüşü geçti (21:00)" demeli, ertesi günün saatini bugünmüş gibi göstermemeli. → Task 2 testleri.
2. Cihaz saat dilimi İstanbul değilken (ör. UTC) gün tipi ve dakika İstanbul'a göre: `2026-12-19T22:30Z` → Pazar 01:30 → `'P'`. → Task 2 testi.
3. Türkçe harfli/büyük harfli arama: "ISIK", "ışık", "isik" aynı sonucu; "sile" "Şile"yi bulur. → Task 1 testleri.
4. Open-Meteo yanıt vermez, hata döner, bir bölgenin verisi bozuk ya da deniz verisi `null` gelir: kutu gizli kalır, bozuk bölge atlanır, dalga satırı çıkmaz. → Task 3 testleri (`havaOzet`, `dalga`, `bolgeleriBirlestir`).
5. Arama hiçbir kartla eşleşmezse tüm kategori başlıkları gizlenir ve "Sonuç yok" yazar; `#kahve` gibi hash ile açılınca filtre uygulanmış gelir. → Task 1 doğrulama adımı.

---

## Ortak test düzeneği (Task 1'de kurulur)

- `araclar/test/test.html`: `../../js/hesap.js`, `fixture.js` ve `test.js`'i sırayla klasik script olarak yükler; `<pre id="sonuc">` içerir.
- `araclar/test/test.js`: `test(ad, fn)` ve `esit(gercek, beklenen)` (JSON.stringify karşılaştırması) tanımlar; her testi `GECTI|KALDI: ad` satırı olarak yazar, sonda `SONUC: <n> gecti, <m> kaldi`.
- Çalıştırma (PowerShell):
  `& "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --headless=new --disable-gpu --dump-dom "file:///C:/webdesign-proje/araclar/test/test.html" | Select-String "KALDI|SONUC"`
  Geçme ölçütü: yalnızca `SONUC: N gecti, 0 kaldi` satırı.
- Üretim: `powershell -ExecutionPolicy Bypass -File araclar\uret.ps1`

---

### Task 1: Arama, kategori filtresi, sıralama (ana sayfa)

**Files:**
- Create: `js/hesap.js`, `js/site.js`, `araclar/test/test.html`, `araclar/test/test.js`, `araclar/test/fixture.js` (Task 3'e kadar boş `var FIXTURE = {};`)
- Modify: `araclar/uret.ps1` (ana sayfa kartları, `#mekanlar` bölümü, `</body>` öncesi script etiketleri her iki şablonda), `css/style.css`

**Interfaces:**
- Produces (`js/hesap.js`, global `var Hesap = {...}`):
  - `Hesap.normalize(s: string) -> string`: tr-TR küçük harf, ardından ç→c ğ→g ı→i ö→o ş→s ü→u, fazla boşluk tek boşluk, trim.
  - `Hesap.eslesir(metin: string, sorgu: string) -> boolean`: sorgunun normalize edilmiş her kelimesi metnin normalize halinde geçiyorsa true; boş sorgu true.
  - `Hesap.karsilastir(a, b, mod) -> number`: `a,b = {sira:number, puan:number, yorum:number, taksi:number}`; `mod`: `'varsayilan'` (sira artan), `'puan'` (puan azalan, eşitse yorum azalan), `'yakin'` (taksi artan, eşitse puan azalan).
- Produces (HTML sözleşmesi, `uret.ps1`):
  - Kart: `<li class="kart" data-sira="<genel sıra>" data-puan="4.4" data-yorum="214" data-taksi="4">` (puan nokta ondalıklı, yorum yalnız rakam: `"1.234 yorum"` → `1234`).
  - `#mekanlar` bölüm başlığının altında `<div class="arac-cubugu" hidden>`: `<input type="search" id="ara" placeholder="Mekan ara…" aria-label="Mekan ara">`, `<select id="sirala" aria-label="Sırala">` seçenekleri `varsayilan` "Önerilen sıra", `puan` "Puana göre", `yakin` "En yakın (taksi)"; `<p id="sonuc-yok" hidden>Aramana uyan mekan yok.</p>`.
  - Kategori çiplerinin başına `<li class="kat-tumu" hidden><a href="#mekanlar">Tümü</a></li>`.
  - Script etiketleri (hepsi `defer`, son sıra: `hesap.js`, `seferler.js`, `bolgeler.js`, `canli.js`, `site.js`; mekan sayfasında `../` önekli). Task 1 yalnız `hesap.js` ve `site.js` etiketlerini ekler; Task 2 `seferler.js`'i, Task 3 `bolgeler.js` ve `canli.js`'i araya ekler. `site.js` `typeof SEFERLER === 'undefined'` durumunu sessizce atlar.
- Produces (`js/site.js`): `filtreyiKur()`: arama `input` olayında kartları `hidden` yapar, boş kalan `section.kategori`'yi gizler, hepsi boşsa `#sonuc-yok`'u açar; kategori çipi tıklanınca `location.hash` güncellenir ve yalnız o kategori görünür (Tümü hepsini açar); sayfa hash ile açılırsa aynı filtre uygulanır; sıralama değişince her kategorinin kartları kendi `ul` içinde `Hesap.karsilastir` ile yeniden dizilir. Kategoriler arası tek liste YAPILMAZ (kategori yapısı korunur).

- [ ] **Step 1: Test düzeneğini ve başarısız testleri yaz** (`araclar/test/test.js`)

```js
test('normalize türkçe', () => esit(Hesap.normalize('  IŞIK  Üniversitesi '), 'isik universitesi'));
test('eslesir büyük I', () => esit(Hesap.eslesir('Işık Kahve', 'ISIK'), true));
test('eslesir sile', () => esit(Hesap.eslesir('Şile Feneri', 'sile'), true));
test('eslesir çok kelime', () => esit(Hesap.eslesir('The Coffee Factory Kumbaba', 'kumbaba coffee'), true));
test('eslesir yok', () => esit(Hesap.eslesir('Şile Feneri', 'kale'), false));
test('eslesir boş', () => esit(Hesap.eslesir('x', '  '), true));
const A = {sira:1, puan:4.2, yorum:900, taksi:10}, B = {sira:2, puan:4.6, yorum:50, taksi:4}, C = {sira:3, puan:4.6, yorum:300, taksi:4};
test('sırala varsayılan', () => esit([C,A,B].sort((x,y)=>Hesap.karsilastir(x,y,'varsayilan')).map(m=>m.sira), [1,2,3]));
test('sırala puan', () => esit([A,B,C].sort((x,y)=>Hesap.karsilastir(x,y,'puan')).map(m=>m.sira), [3,2,1]));
test('sırala yakın', () => esit([A,B,C].sort((x,y)=>Hesap.karsilastir(x,y,'yakin')).map(m=>m.sira), [2,3,1]));
```
Not: `C` ile `B` "yakın"da taksi ve puan eşit → kararlı sıralama, girdi sırası korunur (B önce).

- [ ] **Step 2: Testleri çalıştır, başarısız olduklarını gör.** Beklenen: `Hesap is not defined` nedeniyle `KALDI` satırları.
- [ ] **Step 3: `js/hesap.js`'te üç fonksiyonu yaz.**
- [ ] **Step 4: Testleri çalıştır.** Beklenen: `SONUC: 9 gecti, 0 kaldi`.
- [ ] **Step 5: `uret.ps1`'de kart `data-*`, araç çubuğu, Tümü çipi ve script etiketlerini üret; `js/site.js`'te `filtreyiKur()` yaz; CSS'e `.arac-cubugu` (mobilde alt alta, geniş ekranda yan yana), `[hidden]{display:none!important}` ekle.**
- [ ] **Step 6: Üret ve doğrula.**
  - `powershell -ExecutionPolicy Bypass -File araclar\uret.ps1` hatasız biter.
  - `git diff --stat` yalnız beklenen dosyaları gösterir; mekan sayfalarında yalnız script etiketleri eklenmiştir.
  - Edge headless `--dump-dom "file:///C:/webdesign-proje/index.html#kahve"`: `id="kahve"` bölümü `hidden` değil, diğer beş `section.kategori` `hidden`; `.arac-cubugu`'nda `hidden` yok.
  - JS kapalı görünüm: `index.html` kaynağında tüm kartlar `hidden`'sız, araç çubuğu `hidden`.

### Task 2: Sıradaki kalkış ve son dönüş kutusu

**Files:**
- Create (üretilen): `js/seferler.js`
- Modify: `js/hesap.js`, `js/site.js`, `araclar/uret.ps1`, `css/style.css`, `araclar/test/test.js`

**Interfaces:**
- Consumes: Task 1'deki `Hesap`, script sırası.
- Produces (`js/seferler.js`, `uret.ps1` üretir, `$SEFERLER`'den):
  `var SEFERLER = { kontrol: "15.12.2026", sile: { "139T": {I:[...], C:[...], P:[...]}, "139A": {...}, "139": {...} }, donus139T: {I:[...], C:[...], P:[...]} };`
  `sile` = `yon -eq 'G'` saatleri (sıralı, tekrarsız); `donus139T` = `hat 139T, yon D, guzergah -like '*_D_D0'` (mevcut `SonDonus` ile aynı süzgeç).
- Produces (`js/hesap.js`):
  - `Hesap.istanbulSaati(tarih: Date) -> {gun:'I'|'C'|'P', dakika:number, etiket:string}`: `Intl.DateTimeFormat('tr-TR', {timeZone:'Europe/Istanbul', weekday, hour, minute, hourCycle:'h23'})` ile; Pzt–Cum `I`, Cmt `C`, Paz `P`; etiket ör. `"Salı 14:05"`.
  - `Hesap.siradaki(saatler: string[], dakika: number, adet: number) -> string[]`: `dakika`'dan sonra (eşit dahil) gelen ilk `adet` saat; yoksa `[]`.
  - `Hesap.kalan(saat: string, dakika: number) -> number|null`: kalan dakika; geçtiyse `null`.
  - `Hesap.sureMetni(dk: number) -> string`: `45` → `"45 dk"`, `130` → `"2 sa 10 dk"`, `120` → `"2 sa"`.
- Produces (HTML, `uret.ps1`): ana sayfa `.bilgi--otobus` sonunda ve mekan sayfası `#ulasim` kutusunda toplu taşıma adımlarının altında `<div class="canli-sefer" data-hatlar="139T,139A" hidden></div>` (mekan sayfasında `$hat` dizisi, ana sayfada üç hat).
- Produces (`js/site.js`): `seferKutusunuKur()`: her `.canli-sefer` için `Hesap.istanbulSaati(new Date())`, hat başına `siradaki(...,2)`, `donus139T` için `kalan` hesaplar ve kutuyu doldurup açar; dakikada bir yeniler. `SEFERLER` tanımsızsa kutu gizli kalır. Metin kalıbı:
  - Başlık: `Şu an <etiket> · İETT planı`
  - Hat satırı: `<span class="hat">139T</span> ilk duraktan sıradaki kalkış: 14:20, 14:55` / sefer yoksa `<span class="hat">139</span> bugün başka planlı kalkış yok`
  - Dönüş: `Şile'den son <span class="hat">139T</span> dönüşü 21:00 (<sureMetni> kaldı)` / geçtiyse `Bugünün son 139T dönüşü geçti (21:00). Taksi: 0216 711 21 27`
  - Alt not: `Saatler hattın ilk durağından kalkıştır; otobüs kampüsten daha sonra geçer. Resmi tatillerde plan değişebilir.`

- [ ] **Step 1: Başarısız testleri yaz**

```js
test('istanbul pazar gece', () => { const s = Hesap.istanbulSaati(new Date('2026-12-19T22:30:00Z')); esit([s.gun, s.dakika], ['P', 90]); });
test('istanbul salı', () => { const s = Hesap.istanbulSaati(new Date('2026-12-15T11:05:00Z')); esit([s.gun, s.dakika, s.etiket], ['I', 845, 'Salı 14:05']); });
test('istanbul cumartesi', () => esit(Hesap.istanbulSaati(new Date('2026-12-19T09:00:00Z')).gun, 'C'));
test('sıradaki', () => esit(Hesap.siradaki(['06:20','14:05','14:20','19:10'], 845, 2), ['14:05','14:20']));
test('sıradaki yok', () => esit(Hesap.siradaki(['06:20','19:10'], 1410, 2), []));
test('kalan', () => esit(Hesap.kalan('21:00', 845), 415));
test('kalan geçti', () => esit(Hesap.kalan('21:00', 1290), null));
test('süre', () => esit([45,130,120].map(Hesap.sureMetni), ['45 dk','2 sa 10 dk','2 sa']));
```
- [ ] **Step 2: Çalıştır, yeni testlerin `KALDI` olduğunu gör.**
- [ ] **Step 3: Dört fonksiyonu `js/hesap.js`'e yaz.**
- [ ] **Step 4: Çalıştır.** Beklenen: `SONUC: 17 gecti, 0 kaldi`.
- [ ] **Step 5: `uret.ps1`'e `js/seferler.js` üretimini (`Kaydet` ile, BOM'suz UTF-8) ve `.canli-sefer` kutularını ekle; `site.js`'e `seferKutusunuKur()`; CSS'e `.canli-sefer` (mevcut `.not` tonunda, kenarlıklı kutu).**
- [ ] **Step 6: Üret ve doğrula.**
  - `js/seferler.js`'te `donus139T.I` son elemanı `21:00`, `C` son elemanı `20:50` (sayfadaki mevcut "Dönüş" metniyle aynı).
  - Edge headless `--dump-dom` ile `index.html` ve `mekanlar/coffee-factory.html`: `.canli-sefer` `hidden` değil, `undefined`/`NaN` geçmiyor, coffee-factory'de yalnız o durağın hatları var.

### Task 3: Canlı hava (mahalle bazında) ve deniz kutusu

**Files:**
- Create: `js/canli.js`; üretilen `js/bolgeler.js`
- Modify: `js/hesap.js`, `araclar/uret.ps1`, `css/style.css`, `araclar/test/fixture.js`, `araclar/test/test.js`, `DOGRULAMA.md`

**Interfaces:**
- Produces (`js/bolgeler.js`, `uret.ps1` üretir): `var BOLGELER = { liste: [{ad:"Kumbaba", lat:41.1637, lng:29.5853, mekan:9}, ...], deniz: {lat:.., lng:..} };`
  - Mahalle adı her mekanın `adres`'indeki ilk `"<Ad> Mah."` parçası (ör. `Kumbaba Mah.` → `Kumbaba`). Bulunamazsa üretim hata verip mekan anahtarını yazar.
  - `lat/lng` = o mahalledeki mekanların `google.json` koordinatlarının ortalaması (4 ondalık). `sile-taksi` mekan değildir, hesaba katılmaz.
  - `liste` mekan sayısına göre azalan, eşitse ada göre sıralı. `deniz` = `google.json`'daki `sile-feneri` koordinatı.
- Produces (`js/hesap.js`):
  - `Hesap.havaMetni(kod: number) -> {metin:string, simge:string}`: WMO: 0 Açık ☀️; 1–2 Az bulutlu 🌤️; 3 Kapalı ☁️; 45,48 Sisli 🌫️; 51–57 Çisenti 🌦️; 61–67, 80–82 Yağmurlu 🌧️; 71–77, 85–86 Karlı 🌨️; 95–99 Fırtınalı ⛈️; diğer `{metin:'', simge:''}`.
  - `Hesap.havaOzet(yer: object) -> object|null`: `yer` = Open-Meteo yanıtındaki tek konum nesnesi. `yer.current.temperature_2m` sayı değilse `null`; değilse `{sicaklik, hissedilen, ruzgar (Math.round), metin, simge, saat: current.time'ın 'HH:MM' kısmı}`.
  - `Hesap.dalga(deniz: object|null) -> number|null`: `deniz.current.wave_height` sayıysa 1 ondalığa yuvarlanmış sayı, değilse `null`.
  - `Hesap.bolgeleriBirlestir(bolgeler: {ad}[], yanitlar: object[]) -> {adlar:string[], ozet:object}[]`: `yanitlar[i]` `bolgeler[i]`'ye karşılık gelir. Yanıttaki `latitude,longitude` (API'nin çözdüğü ızgara noktası) aynı olan bölgeler ilk geçtikleri sırada tek satırda birleşir; `havaOzet` `null` olanlar atlanır.
- Produces (`js/canli.js`):
  - `havaKutusunuKur()`:
    - Ana sayfa `.hava[data-bolgeler]`: `BOLGELER.liste`'nin tüm noktaları için tek forecast isteği (Open-Meteo virgülle çoklu konum kabul eder; tek konumda yanıt dizi değil nesne gelir, `[].concat(yanit)` ile diziye çevrilir) ve `BOLGELER.deniz` için tek marine isteği atar, paralel.
    - Mekan sayfası `.hava[data-lat][data-lng][data-ad]`: yalnız forecast, tek nokta.
  - İstek adresleri:
    - `https://api.open-meteo.com/v1/forecast?latitude={lat1,lat2..}&longitude={lng1,lng2..}&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m&wind_speed_unit=kmh&timezone=Europe%2FIstanbul`
    - `https://marine-api.open-meteo.com/v1/marine?latitude={lat}&longitude={lng}&current=wave_height&timezone=Europe%2FIstanbul`
  - 8 sn `AbortController` zaman aşımı. Forecast başarısızsa ya da `bolgeleriBirlestir` boş dönerse kutu gizli kalır; marine başarısızsa yalnız dalga satırı çıkmaz.
  - Önbellek: `sessionStorage['hava:'+istek adresi'] = {t, veri}` (ham JSON), 15 dk.
  - Metin `textContent` ile yazılır, dış veri `innerHTML`'e girmez:
    - Ana sayfa, bölge satırı: `Kumbaba, Ahmetli, Çavuş — 🌧️ 7° Yağmurlu · hissedilen 4° · rüzgâr 18 km/sa`
    - Ana sayfa, dalga satırı (varsa): `🌊 Şile açıklarında dalga 1,3 m`
    - Mekan sayfası: `🌧️ 7° Yağmurlu · hissedilen 4° · rüzgâr 18 km/sa`
    - Alt satır (her yerde): `Kaynak: <a href="https://open-meteo.com/">Open-Meteo.com</a>, <saat> itibarıyla` (bağlantı DOM ile oluşturulur).
- Produces (HTML, `uret.ps1`):
  - Ana sayfa: `.giris` içinde, çiplerin altında `<section class="hava" data-bolgeler aria-live="polite" hidden><h2>Şile'de şu an</h2><ul class="hava-liste"></ul><p class="hava-dalga"></p><p class="hava-kaynak"></p></section>`.
  - Her mekan sayfası: `.mekan-ust` bölümünün sonunda `<section class="hava" data-lat=".." data-lng=".." data-ad="Kumbaba" aria-live="polite" hidden><h2>Şu an Kumbaba'da</h2>…</section>`. Koordinat mekanın kendisinin değil, mahallesinin (`BOLGELER` ile aynı nokta, önbellek paylaşılsın diye). Türkçe ek: başlık `"Şu an <ad>"` + uret.ps1'de küçük bir `Bulunma($ad)` yardımcısı (son ünlüye ve sert ünsüze göre `'da/'de/'ta/'te`).
  - Script sırası: `hesap.js`, `seferler.js`, `bolgeler.js`, `canli.js`, `site.js`.

- [ ] **Step 1: Fixture ve başarısız testleri yaz.** `fixture.js`'e gerçek yanıtlar kaydet (bir kez `curl` ile alınıp yapıştırılır): `FIXTURE.coklu` (3 noktalı forecast: Kumbaba, Ahmetli, Hacıllı koordinatları; ilk ikisi aynı ızgara noktasına düşmeli, düşmüyorsa yanıtın `latitude/longitude`'unu elle eşitle ve fixture'a yorum yaz), `FIXTURE.deniz` (marine). Testler:

```js
test('hava metni', () => esit([0,2,63,95,999].map(k => Hesap.havaMetni(k).metin), ['Açık','Az bulutlu','Yağmurlu','Fırtınalı','']));
test('özet tam', () => { const o = Hesap.havaOzet(FIXTURE.coklu[0]); esit([typeof o.sicaklik, typeof o.ruzgar, /^\d\d:\d\d$/.test(o.saat)], ['number','number',true]); });
test('özet bozuk', () => esit([Hesap.havaOzet({}), Hesap.havaOzet({current:{temperature_2m:null}})], [null, null]));
test('dalga', () => esit(typeof Hesap.dalga(FIXTURE.deniz), 'number'));
test('dalga yok', () => esit([Hesap.dalga(null), Hesap.dalga({current:{wave_height:null}})], [null, null]));
test('birleştir', () => esit(Hesap.bolgeleriBirlestir([{ad:'Kumbaba'},{ad:'Ahmetli'},{ad:'Hacıllı'}], FIXTURE.coklu).map(s => s.adlar), [['Kumbaba','Ahmetli'],['Hacıllı']]));
test('birleştir bozuk atlanır', () => esit(Hesap.bolgeleriBirlestir([{ad:'A'},{ad:'B'}], [{}, FIXTURE.coklu[2]]).map(s => s.adlar), [['B']]));
```
- [ ] **Step 2: Çalıştır, yeni testlerin `KALDI` olduğunu gör.**
- [ ] **Step 3: Dört fonksiyonu `js/hesap.js`'e yaz.**
- [ ] **Step 4: Çalıştır.** Beklenen: `SONUC: 24 gecti, 0 kaldi`.
- [ ] **Step 5: `uret.ps1`'e `js/bolgeler.js` üretimini, `Bulunma` yardımcısını ve hava kutularını ekle; `js/canli.js`'i yaz; CSS'e `.hava` (mobil öncelikli; satırlar alt alta, bölge adları kalın).**
- [ ] **Step 6: `DOGRULAMA.md`'ye Open-Meteo bölümü ekle:** ne çekildiği, istek adresleri, lisans (CC BY 4.0), "canlı, sayfa açılınca tarayıcıda çekilir"; bölge noktasının nasıl hesaplandığı (adresteki mahalle, mekan koordinatlarının ortalaması); dalga noktası (Şile Feneri koordinatı, API'nin en yakın deniz ızgarası, kıyıdan ~14 km açık).
- [ ] **Step 7: Üret ve doğrula.**
  - `js/bolgeler.js`'te 9 bölge var (Kumbaba, Ahmetli, Balibey, Hacı Kasım, Karamandere, Çavuş, Bucaklı, Hacıllı, Ulupelit), Kumbaba ilk sırada.
  - Edge headless `--virtual-time-budget=10000 --dump-dom "file:///C:/webdesign-proje/index.html"`: `.hava` `hidden` değil, en az bir `.hava-liste li`, `°` ve `Open-Meteo.com` var, `undefined`/`NaN` yok.
  - Aynı kontrol `mekanlar/coffee-factory.html` (başlık "Şu an Kumbaba'da") ve `mekanlar/hacili-selalesi.html` (başlık "Şu an Hacıllı'da").
  - Ağ yokken: `canli.js`'teki adresler geçici olarak geçersiz bir alan adına çevrilip denendiğinde kutu `hidden` kalır (deneme sonrası geri al).

### Task 4: Belgeler ve son kontrol

**Files:**
- Modify: `CLAUDE.md`, `SECURITY.md`, `araclar/uret.ps1` (baş yorumu: "site düz HTML + CSS" ifadesi)

- [ ] **Step 1: `CLAUDE.md`:** "Kısıtlar"da JS yasağını kaldır → "Düz JavaScript serbest (kütüphanesiz, build'siz); JS kapalıyken içerik görünür kalır." Klasör yapısına `js/hesap.js`, `js/site.js`, `js/canli.js`, `js/seferler.js` (üretilir) ve `araclar/test/` ekle; test komutunu yaz. Veri kaynaklarına Open-Meteo ekle.
- [ ] **Step 2: `SECURITY.md`:** giriş paragrafını güncelle (JS var; form, çerez, kullanıcı verisi yok; tarayıcı yalnız Open-Meteo'ya istek atar, `sessionStorage`'a yalnız hava önbelleği yazar). Kapsama `js/` dosyalarını, kapsam dışına Open-Meteo'yu ekle. JS içinde `innerHTML`'e dış kaynaktan gelen metin yazılmadığını (sayılar `textContent`/sayı biçimlemesiyle) koru: `canli.js` ve `site.js`'te dış veriyi `innerHTML`'e koyan satır olmadığını `Select-String innerHTML js\*.js` ile kontrol et.
- [ ] **Step 3: Son kontrol.** Testler `SONUC: 24 gecti, 0 kaldi`; üretim hatasız; `git status` beklenen dosyalar; ana sayfa ve iki mekan sayfası Edge headless ile `undefined|NaN` içermiyor.
- [ ] **Step 4: Kullanıcıya göster, commit için onay iste.**
