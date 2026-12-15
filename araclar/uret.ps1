# Şile Rehberi sayfa üretici: index.html ve mekanlar/*.html dosyalarını
# veri\google.json, veri\rotalar.csv ve veri\iett.csv'den yeniden üretir.
# Ayrıca JS'in kullandığı js/seferler.js ve js/bolgeler.js'i üretir.
# Sitenin parçası değildir; site düz HTML + CSS + JS olarak çalışır (JS kapalıyken de içerik görünür).
# Kullanım:  powershell -ExecutionPolicy Bypass -File araclar\uret.ps1
# Not: Dosya UTF-8 (BOM'lu) kaydedilmeli, yoksa Windows PowerShell Türkçe karakterleri bozar.
param([string]$Kok = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
$web = Join-Path $PSScriptRoot 'veri'
$g = Get-Content -Raw -Encoding UTF8 "$web\google.json" | ConvertFrom-Json
$rot = @{}; Import-Csv "$web\rotalar.csv" -Encoding UTF8 | % { $rot[$_.mekan] = $_ }
$iett = Import-Csv "$web\iett.csv" -Encoding UTF8 | ? { $_.yon -eq 'G' }
# Google yorumları: elle kopyalanır (| ile ayrılmış). Metni boş satır sayfada [DOĞRULANACAK] kalır.
# İETT planlı sefer saatleri (araclar\seferler.ps1 ile çekilir); saatler hattın ilk durağından kalkıştır
$SEFERLER = Import-Csv "$web\seferler.csv" -Encoding UTF8
$ALINTI = @{}; Import-Csv "$web\yorumlar.csv" -Encoding UTF8 -Delimiter '|' | ? { $_.metin -and $_.metin.Trim() } | % { $ALINTI["$($_.mekan)#$($_.sira)"] = $_ }
$KONTROL = '15.12.2026'
$BASLANGIC = '41.168286,29.558893'   # IŞIK ÜNİVERSİTESİ KAMPÜSÜ durağı, Şile yönü (202232), İETT koordinatı
$TAKSI_GELIS = '~9 dk (10,3 km)'       # Şile Taksi (Terminal Meydanı) -> başlangıç durağı, OSRM
# Şile Terminal'den liman tarafı mekanlara yürüyüş (OSRM)
$TERMINAL = @{ 'sira-ocakbasi' = @(1550, 21); 'amara' = @(1710, 23); 'sile-feneri' = @(1460, 20); 'sile-kalesi' = @(1910, 26) }

function Kodla([string]$s) { $s.Replace('&','&amp;').Replace('<','&lt;').Replace('>','&gt;').Replace('"','&quot;') }
function Urlkodla([string]$s) { [uri]::EscapeDataString($s) }
function Virgul($x) { ([string]$x).Replace('.', ',') }
function Puan($p) { $v = [math]::Round([double]$p, 1); (Virgul ('{0:0.0}' -f $v).Replace(',', '.')) }
function Hatlar($kod) { ($iett | ? { $_.kod -eq $kod } | % hat | sort -Unique) }

$KATEGORI = [ordered]@{
  kahve    = @{ ad = 'Kahve & Tatlı';        simge = '☕' }
  restoran = @{ ad = 'Restoran & Ocakbaşı';  simge = '🍽️' }
  pub      = @{ ad = 'Pub & Lounge';         simge = '🍻' }
  hizli    = @{ ad = 'Hızlı Yemek';          simge = '🍔' }
  gezi     = @{ ad = 'Gezi & Doğa';          simge = '🌲' }
  ozel     = @{ ad = 'Özel Günler & Aktivite'; simge = '✨' }
}

# ---- Mekan verisi (adres ve sayılar Google kartından; açıklamalar tabela / Google kategorisine dayanır)
$MEKANLAR = [ordered]@{
 'coffee-factory' = @{ ad='The Coffee Factory'; kat='kahve'; kisa='Kahve zinciri, Kumbaba şubesi'; acik="Kahve zinciri The Coffee Factory'nin Şile şubesi (Google: kahve dükkanı). Kumbaba'da, Barış Sokak'ın başında."; adres='Kumbaba Mah., Barış Sk. No:1, 34980 Şile/İstanbul'; foto=@(@{src='coffee-factory.jpeg'; alt='The Coffee Factory Şile şubesi: köşedeki bina ve şemsiyeli dış alan'}) }
 'kafes-xl'       = @{ ad='Kafes XL'; kat='kahve'; kisa='Kafe, tatlı ve kahve'; acik="Kumbaba Caddesi'nde kafe (Google: kafe). Tabelasında &ldquo;Dessert &amp; Coffee&rdquo; yazıyor."; adres='Kumbaba Mah., Kumbaba Cd. No:34, 34980 Şile/İstanbul'; foto=@(@{src='kafes-xl.jpeg'; alt='Kafes XL dış cephesi ve önündeki küçük yeşil araç'}) }
 'gloria-jeans'   = @{ ad="Gloria Jean's Coffees"; kat='kahve'; kisa='Kahve zinciri, Kumbaba Caddesi'; acik="Kahve zinciri Gloria Jean's Coffees'in Şile şubesi (Google: kahve dükkanı), Kumbaba Caddesi'nde."; adres='Kumbaba Mah., Kumbaba Cd. No:32A, 34980 Şile/İstanbul'; foto=@(@{src='kumbaba-gloria.jpeg'; alt="Gloria Jean's Coffees Şile şubesinin tabelası ve vitrini"}) }
 'green'          = @{ ad='Green Food &amp; Drink'; kat='restoran'; kisa='Restoran (Google: eklektik restoran)'; acik="Üsküdar Caddesi'nde yeme-içme mekanı. Google'da &ldquo;eklektik restoran&rdquo; olarak listeleniyor."; adres='Çavuş Mah., Üsküdar Cd. No:263, 34980 Şile/İstanbul'; foto=@(@{src='green.jpeg'; alt='Green Food &amp; Drink tabelası ve camlı terası'}) }
 'amade'          = @{ ad='Amade'; kat='restoran'; kisa='Pide, kebap, lahmacun'; acik="Pide, kebap ve lahmacun salonu (Google: et yemekleri restoranı). Tabelasında &ldquo;odun ateşinde gerçek lezzet&rdquo; yazıyor."; adres='Kumbaba Mah., Kumbaba Cd. No:48, 34980 Şile/İstanbul'; foto=@(@{src='amade.jpeg'; alt='Amade pide kebap lahmacun salonunun tabelası ve önü'}) }
 'umut-kebap'     = @{ ad='Umut Kebap'; kat='restoran'; kisa='Kebap, pide, lahmacun'; acik="İstanbul–Şile yolu üzerinde kebap, pide ve lahmacun salonu (Google: kebap restoranı)."; adres='Ahmetli Mah., İstanbul Şile Yolu No:318, 34980 Şile/İstanbul'; foto=@(@{src='umut-kebap.jpeg'; alt='Umut Kebap pide lahmacun salonu, yol kenarından'}) }
 'sira-ocakbasi'  = @{ ad="Şi'Ra Ocakbaşı"; kat='restoran'; kisa='Ocakbaşı, liman yakını'; acik="Şile limanına yakın Liman Sokak'ta ocakbaşı (Google: barbekü restoranı)."; adres='Hacı Kasım Mah., Liman Sk. No:14, 34980 Şile/İstanbul'; foto=@(@{src='sira-ocakbasi.jpeg'; alt="Şi'Ra Ocakbaşı'nın ferforje giriş kapısı ve tabelası"}) }
 'iki-1a-kafasi'  = @{ ad='İki 1A Kafası Pub'; kat='pub'; kisa='Pub, Kumbaba Caddesi'; acik="Kumbaba Caddesi'nde pub (Google: pub)."; adres='Kumbaba Mah., Kumbaba Cd. No:30, 34980 Şile/İstanbul'; foto=@(@{src='iki-1a-kafasi.jpeg'; alt='İki 1A Kafası Pub dış cephesi ve duvar resimleri'}) }
 'eksi-limon'     = @{ ad='Ekşi Limon'; kat='pub'; kisa='Pub, Kumbaba Caddesi'; acik="Kumbaba Caddesi'nde pub (Google: pub)."; adres='Kumbaba Mah., Kumbaba Cd. No:35, 34980 Şile/İstanbul'; foto=@(@{src='eksi-limon.jpeg'; alt='Ekşi Limon tabelası ve yeşil tenteli önü'}) }
 'amara'          = @{ ad='Amara'; kat='pub'; kisa='Lounge, teras, ocakbaşı'; acik="Fener Caddesi'nde; tabelasında lounge, teras ve ocakbaşı bölümleri yazıyor (Google: Türk restoranı)."; adres='Balibey Mah., Fener Cd. No:3, 34980 Şile/İstanbul'; foto=@(@{src='amara.jpeg'; alt='Amara girişi ve lounge, teras, ocakbaşı tabelası'}) }
 'snack-point'    = @{ ad='Snack Point'; kat='hizli'; kisa='Fast food, Kumbaba Caddesi'; acik="Kumbaba Caddesi'nde fast food lokantası (Google: fast food lokantası)."; adres='Kumbaba Mah., Kumbaba Cd. No:36/1, 34980 Şile/İstanbul'; foto=@(@{src='snack-point.jpeg'; alt='Snack Point turuncu tenteli dükkanı'}) }
 'dominos'        = @{ ad="Domino's Pizza"; kat='hizli'; kisa='Pizza zinciri'; acik="Pizza zinciri Domino's'un Şile şubesi (Google: pizza restoranı), Üsküdar Caddesi'nde."; adres='Ahmetli Mah., Üsküdar Cd. No:312/1, 34983 Şile/İstanbul'; foto=@(@{src='yeni-dominos.jpeg'; alt="Domino's Pizza Şile şubesinin binası"}) }
 'balkon-burger'  = @{ ad='Balkon Burger'; kat='hizli'; kisa='Hamburger, okula en yakın'; acik="Kumbaba Caddesi'nde hamburger restoranı (Google: hamburger restoranı). Rehberdeki mekanlar içinde okula en yakını."; adres='Kumbaba Mah., Kumbaba Cd. No:119, 34734 Şile/İstanbul'; ek=$true; foto=@(@{src='ek/hamburger-temsili.jpg'; alt="Temsili görsel: marul yapraklı bir hamburger (Balkon Burger'in ürünü değil)"; kredi='Temsili görsel, mekanın ürünü değil. <a href="https://commons.wikimedia.org/wiki/File:NCI_Visuals_Food_Hamburger.jpg">Len Rizzi, National Cancer Institute</a>, kamu malı (public domain), Wikimedia Commons'}) }
 'sile-feneri'    = @{ ad='Şile Feneri'; kat='gezi'; kisa='Tarihi deniz feneri'; acik="Şile'nin simgesi olan siyah-beyaz çizgili deniz feneri (Google: tarihi yer), Fener Caddesi'nde. Fener alanında Şile Belediyesi'nin sosyal tesisi var."; adres='Balibey Mah., Fener Cd., 34980 Şile/İstanbul'; foto=@(@{src='sile-feneri.jpeg'; alt='Siyah-beyaz çizgili Şile Feneri'}, @{src='sile-feneri-kopru.jpeg'; alt='Yamaçtan Şile sahili ve uzakta Şile Kalesi'; cap='Yamaçtan sahil; uzakta Şile Kalesi'}, @{src='sile-feneri-tesis.jpeg'; alt='Şile Belediyesi Sosyal Tesisleri kafe binası, çam ağaçları arasında'; cap='Fener alanındaki Şile Belediyesi Sosyal Tesisleri'}) }
 'sile-kalesi'    = @{ ad='Şile Kalesi'; kat='gezi'; kisa='Tarihi kale, liman karşısı'; acik="Şile limanının karşısındaki kayalık adacıkta tarihi kale (Google: tarihi yer)."; adres='Hacı Kasım Mah., İskele No:4, 34980 Şile/İstanbul'; ek=$true; foto=@(
      @{src='ek/sile-kalesi-1.jpg'; alt='Şile limanı, tekneler ve kayalık adacık üzerindeki Şile Kalesi'; kredi='<a href="https://commons.wikimedia.org/wiki/File:%C5%9Eile_Kalesi.jpg">Fatih Ahıskalı</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons'},
      @{src='ek/sile-kalesi-2.jpg'; alt='Kumsaldan görülen Şile Kalesi ve deniz'; cap='Kumsaldan kale'; kredi='<a href="https://commons.wikimedia.org/wiki/File:%C5%9Eile_kalesi_1.jpg">Justinianus</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons'}) }
 'king-ciftligi'  = @{ ad='King Çiftliği'; kat='gezi'; kisa='Tatil çiftliği, atlar'; acik="Karamandere'de tatil çiftliği (Google: tatil çiftliği). Fotoğrafta ahırdaki atlar görülüyor."; adres='Karamandere Mah., Evrim Cd. No:55, 34983 Şile/İstanbul'; foto=@(@{src='king-ciftligi.jpeg'; alt="King Çiftliği'nde ahırdan başını uzatan siyah atlar"}) }
 'casa-lavanda'   = @{ ad='Casa Lavanda'; kat='ozel'; kisa='Michelin yıldızlı restoran, butik otel'; acik="Ulupelit'te butik otel ve restoran. Restoranı Michelin Rehberi'nde bir yıldız ve Yeşil Yıldız ile listeleniyor."; adres='Ulupelit Mah., Seçilmiş Sok. No:2, 34980 Şile/İstanbul'; uyari='💸 Öğrenci bütçesine göre pahalı. Mezuniyet, doğum günü gibi özel günler için düşünülebilir.'; kaynak='<a href="https://guide.michelin.com/tr/tr/istanbul-province/istanbul/restaurant/casa-lavanda">Michelin Rehberi: Casa Lavanda</a>'; foto=@(@{src='casa-lavanda.jpeg'; alt="Casa Lavanda'nın taş binası, ahşap panjurları ve bahçe terası"}) }
 'atv-safari'     = @{ ad='Şile ATV Safari Saklıgöl'; kat='ozel'; kisa='ATV turu, Saklıgöl'; acik="Karamandere'deki Saklıgöl'de ATV safari. Google kartındaki konum notu: &ldquo;Saklıgöle geldiğinizde otoparkın üst tarafında ATVleri görebilirsiniz.&rdquo;"; adres="Saklıgöl otoparkının üst tarafı, Karamandere Mah., 34980 Şile/İstanbul"; uyari='🏍️ Grupla gidilecek bir aktivite. Fiyat ve çalışma saatlerini gitmeden önce telefonla sor.'; ek=$true; foto=@(@{src='ek/sakligol-1.jpg'; alt='Ormanla çevrili Saklıgöl ve kıyıdaki çardaklar (ATV alanı değil, gölün kendisi)'; kredi='Saklıgöl (ATV alanının bulunduğu göl): <a href="https://commons.wikimedia.org/wiki/File:%C5%9Eile_Sakl%C4%B1g%C3%B6l_01.jpg">Justinianus</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons'}) }
 'kilimli-koyu'   = @{ ad='Kilimli Koyu Trekking Parkuru'; kat='ozel'; kisa='Doğa yürüyüşü rotası'; acik="Bucaklı'da, Google'da &ldquo;Kilimli Koyu Trekking Parkuru&rdquo; olarak kayıtlı yürüyüş rotası. Kampüsten uzak; günübirlik aktivite olarak planlanmalı."; adres='Bucaklı Mah., 34980 Şile/İstanbul'; uyari='🥾 Uzak bir doğa rotası: gün ışığında, grupla ve uygun ayakkabıyla git; su ve telefon şarjı yanında olsun.'; ek=$true; foto=@(@{src='ek/kilimli-koyu-1.jpg'; alt='Kilimli Koyu: kayalık yamaçlar arasında deniz, ön planda beyaz bir keçi'; kredi='<a href="https://commons.wikimedia.org/wiki/File:Kilimli_Koyu.jpg">Emregulerx</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons'}) }
 'hacili-selalesi'= @{ ad='Hacılı Şelalesi'; kat='ozel'; kisa='Şelale, doğa gezisi'; acik="Hacıllı'da, Google'da &ldquo;Hacılı şelalesi&rdquo; olarak kayıtlı şelale. Kampüsten uzak; günübirlik doğa gezisi olarak planlanmalı."; adres='Hacıllı Mah., 34983 Şile/İstanbul'; uyari='🥾 Uzak bir doğa noktası: gün ışığında, grupla ve uygun ayakkabıyla git.'; ek=$true; foto=@(@{src='ek/agva-goksu-temsili.jpg'; alt="Temsili görsel: Ağva'da ormanlık yamacın önünden akan Göksu Deresi (şelalenin kendisi değil)"; kredi="Temsili görsel, şelalenin kendisi değil: Ağva'da Göksu Deresi. <a href=`"https://commons.wikimedia.org/wiki/File:A%C4%9Fva_-_G%C3%B6ksu_river_with_fishing_boats.jpg`">Alena Belova for Exhibo</a>, <a href=`"https://creativecommons.org/licenses/by-sa/4.0/deed.tr`">CC BY-SA 4.0</a>, Wikimedia Commons"}) }
}

function Ust($kok, $menu) {
@"
  <a class="atla" href="#icerik">İçeriğe geç</a>

  <header class="ust">
    <div class="kapsayici">
      <a class="logo" href="${kok}index.html">🌊 Şile <span>Rehberi</span></a>
      <nav aria-label="Menü">
        <ul class="menu">
$menu
        </ul>
      </nav>
    </div>
  </header>
"@
}

function YorumKart($k, $i) {
  $y = $ALINTI["$k#$i"]
  if (-not $y) {
    $alinti = "<span class=`"dogrulanacak`">[DOĞRULANACAK: yorum $i]</span>"
    $alt = "– <span class=`"dogrulanacak`">[DOĞRULANACAK: yorumcu adı]</span>"
    $yildiz = ''
  } else {
    $alinti = "&ldquo;$(Kodla $y.metin.Trim())&rdquo;"
    $yazar = if ($y.yazar.Trim()) { Kodla $y.yazar.Trim() } else { 'Google kullanıcısı' }
    $alt = "– $yazar" + $(if ($y.alindi.Trim()) { " · $($y.alindi.Trim()) tarihinde alındı" } else { '' })
    $n = 0; [void][int]::TryParse($y.yildiz.Trim(), [ref]$n)
    $yildiz = if ($n -ge 1 -and $n -le 5) { "`n              <span class=`"yorum-yildiz`" role=`"img`" aria-label=`"5 üzerinden $n yıldız`">$('★' * $n)$('☆' * (5 - $n))</span>" } else { '' }
  }
@"
          <li>
            <figure class="yorum">
              <span class="etiket etiket--google">Google yorumu</span>$yildiz
              <blockquote><p>$alinti</p></blockquote>
              <figcaption>$alt</figcaption>
            </figure>
          </li>
"@
}

# --- Sefer sıklığı (İETT planı)
function Dakika([string]$s) { $p = $s.Split(':'); [int]$p[0] * 60 + [int]$p[1] }
function GunOzet($h, $gun) {
  $s = @($SEFERLER | ? { $_.hat -eq $h -and $_.yon -eq 'G' -and $_.gun -eq $gun } | % saat | sort)
  if ($s.Count -eq 0) { return 'sefer yok' }
  if ($s.Count -le 4) { return "$($s.Count) sefer: $($s -join ', ')" }
  $ort = [math]::Round(((Dakika $s[-1]) - (Dakika $s[0])) / ($s.Count - 1))
  "$($s.Count) sefer, $($s[0])–$($s[-1]), ortalama ~$ort dk'da bir"
}
function HatOzet($h) {
  $i = GunOzet $h 'I'; $c = GunOzet $h 'C'; $p = GunOzet $h 'P'
  $metin = if ($i -eq $c -and $c -eq $p) { "her gün $i" } elseif ($c -eq $p) { "hafta içi $i · Cumartesi ve Pazar $c" } else { "hafta içi $i · Cumartesi $c · Pazar $p" }
  "<span class=`"hat`">$h</span> $metin"
}
function SonDonus($gun, $h = '139T', [switch]$TumGuzergah) {
  # Dönüş yönünde son kalkış. 139T ana güzergahı Şile'den (Tedaş Önü), 139A Ağva Merkez'den kalkar (İETT durak sırası).
  @($SEFERLER | ? { $_.hat -eq $h -and $_.yon -eq 'D' -and $_.gun -eq $gun -and ($TumGuzergah -or $_.guzergah -like '*_D_D0') } | % saat | sort)[-1]
}
function SeferHtml($hatlar, $girinti) {
  $hatlar = @($hatlar | sort { @($SEFERLER | ? hat -eq $_ | ? yon -eq 'G' | ? gun -eq 'I').Count } -Descending)
  $satirlar = ($hatlar | % { HatOzet $_ }) -join "<br>`n$girinti  "
  $linkler = ($hatlar | % { "<a href=`"https://iett.istanbul/RouteDetail?hkod=$_`">İETT $_</a>" }) -join ' · '
  # İlk durak, İETT hat adından (ör. "TEPEÜSTÜ - ŞİLE"): her hattın Şile yönü seferlerinde en sık geçen ad
  $tr = [Globalization.CultureInfo]::GetCultureInfo('tr-TR')
  $ilk = ($hatlar | % { $h = $_; $ad = ($SEFERLER | ? { $_.hat -eq $h -and $_.yon -eq 'G' } | group hatadi | sort Count -Descending | select -First 1).Name
    "$h $($tr.TextInfo.ToTitleCase($ad.Split('-')[0].Trim().ToLower($tr)))" }) -join ', '
  $sonI = SonDonus 'I'; $sonC = SonDonus 'C'; $sonP = SonDonus 'P'
  $agvaS = @('I','C','P' | % { SonDonus $_ '139A' -TumGuzergah } | sort -Unique); $agva = if ($agvaS.Count -eq 1) { "her gün $($agvaS[0])" } else { "hafta içi $(SonDonus 'I' '139A' -TumGuzergah)" }
  $hs = if ($sonC -eq $sonP) { "hafta sonu $sonC" } else { "Cumartesi $sonC, Pazar $sonP" }
@"
<p class="not"><strong>Sefer sıklığı</strong> (İETT planı, Şile yönü):<br>
$girinti  $satirlar<br>
$girinti  Saatler hattın ilk durağından ($ilk) kalkış saatidir; otobüs kampüs durağından daha sonra geçer. Tüm saatler: $linkler</p>
$girinti<p class="not"><strong>Dönüş:</strong> Şile'den kalkan son <span class="hat">139T</span> (Tedaş Önü) hafta içi <strong>$sonI</strong>, $hs. <span class="hat">139A</span> dönüşte Ağva'dan kalkar (son kalkış $agva); Şile'den geçiş saati İETT planında yok.</p>
"@
}

# Sayfa sonundaki JS dosyaları (sıra önemli: hesap.js önce, site.js en son). JS kapalıyken sayfa aynen çalışır.
$JS = @('hesap', 'seferler', 'bolgeler', 'canli', 'site')

# JS'in doldurduğu "sıradaki kalkış / son dönüş" kutusu (js/site.js, veri js/seferler.js).
# aria-live yok: kutu her dakika yenilenir, ekran okuyucu her seferinde baştan okumasın.
function CanliSefer($hatlar) { "<div class=`"canli-sefer`" data-hatlar=`"$(@($hatlar) -join ',')`" hidden></div>" }

# Küçük/büyütülebilir pencere (<details>): kapalıyken başlık + kritik özet, açınca ayrıntılar. JS gerektirmez.
function Pencere($sinif, $baslik, $ozet, $govde) {
@"
        <details class="pencere $sinif">
          <summary>
            $baslik
            <div class="pencere-ozet">$ozet</div>
            <span class="pencere-ac" aria-hidden="true"></span>
          </summary>
          <div class="pencere-govde">
            $govde
          </div>
        </details>
"@
}

# Pencere özetindeki canlı satır (js/site.js doldurur: "Sıradaki: 139T 14:20 · son dönüş 21:00 (… kaldı)").
# JS yokken canli-yedek satırı görünür kalır (planlı son dönüş saatleri).
function CanliOzet($hatlar) {
  $sonI = SonDonus 'I'; $sonC = SonDonus 'C'; $sonP = SonDonus 'P'
  $hs = if ($sonC -eq $sonP) { "hafta sonu $sonC" } else { "Cumartesi $sonC, Pazar $sonP" }
  "<p class=`"canli-ozet`" data-hatlar=`"$(@($hatlar) -join ',')`" hidden></p>`n            <p class=`"canli-yedek`">Şile'den son <span class=`"hat`">139T</span> dönüşü: hafta içi $sonI, $hs</p>"
}

# js/seferler.js: İETT planı, JS için. sile = Şile yönü ilk durak kalkışları; donus139T = Şile'den (Tedaş Önü) 139T kalkışları
function SeferJs {
  $gunler = 'I', 'C', 'P'
  $sile = [ordered]@{}
  foreach ($h in ($SEFERLER | ? yon -eq 'G' | % hat | sort -Unique)) {
    $gun = [ordered]@{}; foreach ($d in $gunler) { $gun[$d] = @($SEFERLER | ? { $_.hat -eq $h -and $_.yon -eq 'G' -and $_.gun -eq $d } | % saat | sort -Unique) }
    $sile[$h] = $gun
  }
  $donus = [ordered]@{}; foreach ($d in $gunler) { $donus[$d] = @($SEFERLER | ? { $_.hat -eq '139T' -and $_.yon -eq 'D' -and $_.gun -eq $d -and $_.guzergah -like '*_D_D0' } | % saat | sort -Unique) }
  $veri = [ordered]@{ kontrol = $KONTROL; sile = $sile; donus139T = $donus }
  "// Üretildi: araclar/uret.ps1 (veri: araclar/veri/seferler.csv). Elle düzenleme; yeniden üretilince silinir.`nvar SEFERLER = $($veri | ConvertTo-Json -Depth 5 -Compress);`n"
}
function Scriptler($kok) { ($JS | % { "  <script src=`"${kok}js/$_.js`" defer></script>" }) -join "`n" }

# --- Hava için bölgeler (mahalleler). Mahalle adı mekan adresindeki "<Ad> Mah." parçasından,
# koordinat o mahalledeki mekanların Google koordinatlarının ortalamasından gelir (js/bolgeler.js, js/canli.js).
$inv = [Globalization.CultureInfo]::InvariantCulture
function Mahalle($k) {
  $e = [regex]::Match($MEKANLAR[$k].adres, '(?:^|,\s*)([^,]+?) Mah\.')
  if (-not $e.Success) { throw "Adreste mahalle bulunamadı: $k" }
  $e.Groups[1].Value.Trim()
}
# Türkçe bulunma eki: Kumbaba'da, Ahmetli'de, Çavuş'ta, Ulupelit'te
function Bulunma([string]$ad) {
  $unlu = [regex]::Match($ad, '[aıoueiöüAIOUEİÖÜ](?=[^aıoueiöüAIOUEİÖÜ]*$)').Value
  $e = if ('aıouAIOU'.Contains($unlu)) { 'a' } else { 'e' }
  $u = if ('fstkçşhp'.Contains($ad.Substring($ad.Length - 1))) { 't' } else { 'd' }
  "$ad'$u$e"
}
$BOLGE = [ordered]@{}   # ad -> @{ ad; lat; lng; mekan }
foreach ($grup in ($MEKANLAR.Keys | group { Mahalle $_ } | sort @{ e = { $_.Count }; Descending = $true }, Name)) {
  $lat = ($grup.Group | % { [double]$g.$_.lat } | measure -Average).Average
  $lng = ($grup.Group | % { [double]$g.$_.lng } | measure -Average).Average
  $BOLGE[$grup.Name] = @{ ad = $grup.Name; lat = $lat.ToString('0.0000', $inv); lng = $lng.ToString('0.0000', $inv); mekan = $grup.Count }
}
function BolgeJs {
  $liste = @($BOLGE.Values | % { "{`"ad`":`"$($_.ad)`",`"lat`":$($_.lat),`"lng`":$($_.lng),`"mekan`":$($_.mekan)}" }) -join ','
  $f = $g.'sile-feneri'
  "// Üretildi: araclar/uret.ps1 (mahalle: mekan adresleri, koordinat: veri/google.json ortalaması). Elle düzenleme.`n" +
  "// deniz: Şile Feneri koordinatı; Open-Meteo bunu en yakın deniz ızgarasına (kıyıdan ~14 km açık) bağlar.`n" +
  "var BOLGELER = {`"liste`":[$liste],`"deniz`":{`"lat`":$(([double]$f.lat).ToString('0.0000', $inv)),`"lng`":$(([double]$f.lng).ToString('0.0000', $inv))}};`n"
}
function HavaKutusu($k) {
  $b = $BOLGE[(Mahalle $k)]
  "<section class=`"hava hava--mekan`" data-lat=`"$($b.lat)`" data-lng=`"$($b.lng)`" data-ad=`"$($b.ad)`" aria-live=`"polite`" hidden>`n          <h2>Şu an $(Bulunma $b.ad)</h2>`n          <p class=`"hava-satir`"></p>`n          <p class=`"hava-kaynak`"></p>`n        </section>"
}

function Kaydet($yol, $icerik) { [IO.File]::WriteAllText($yol, $icerik, (New-Object Text.UTF8Encoding $false)) }

# ================= MEKAN SAYFALARI =================
foreach ($k in $MEKANLAR.Keys) {
  $m = $MEKANLAR[$k]; $gg = $g.$k; $r = $rot[$k]; $kat = $KATEGORI[$m.kat]
  $puan = Puan $gg.puan; $oran = [math]::Round([double]$gg.puan / 5 * 100)
  $yorum = $gg.yorum
  $harita = "https://maps.google.com/maps?cid=$($gg.cid)&amp;hl=tr&amp;output=embed"
  $ac = "https://www.google.com/maps/search/?api=1&amp;query=$(Urlkodla ($gg.ad))&amp;query_place_id=$($gg.placeid)"
  $yorumlar = "https://search.google.com/local/reviews?placeid=$($gg.placeid)&amp;hl=tr"
  $tarif = { param($mod) "https://www.google.com/maps/dir/?api=1&amp;origin=$BASLANGIC&amp;destination=$(Urlkodla ($gg.ad))&amp;destination_place_id=$($gg.placeid)&amp;travelmode=$mod" }
  $araba = [int]$r.araba_dk; $arabaKm = Virgul $r.araba_km
  $yuru = [int]$r.yuru_dk; $yuruKm = Virgul $r.yuru_km
  $durakAd, $durakKod, $null = $r.durak.Split('|')
  $hat = @(Hatlar $durakKod)
  $tr=[Globalization.CultureInfo]::GetCultureInfo('tr-TR'); $durakAdTR = $tr.TextInfo.ToTitleCase($durakAd.ToLower($tr))
  $dakDur = [int]$r.duraktan_dk; $mDur = [int]$r.duraktan_m
  $otobus = [int]$r.otobus_dk
  $toplamOtobus = $otobus + $dakDur
  $yorumKaynak = if ((1..3 | ? { $ALINTI["$k#$_"] }).Count) { "`n          <li>Yorumlar: <a href=`"$yorumlar`">Google Haritalar yorumları</a>, kısa alıntı (alındığı tarih yorumun altında)</li>" } else { '' }

  # --- Görsel
  if ($m.foto.Count -gt 0) {
    $f = $m.foto[0]
    $kredi = if ($f.kredi) { "Fotoğraf: $($f.kredi)" } else { 'Fotoğraf: proje ekibi' }
    $gorsel = "<figure>`n        <img src=`"../resimler/$($f.src)`" alt=`"$($f.alt)`">`n        <figcaption>$kredi</figcaption>`n      </figure>"
  } else {
    $gorsel = "<figure>`n        <div class=`"gorsel-yok`" role=`"img`" aria-label=`"Görsel yok`">📷 Fotoğraf yok<br><span class=`"dogrulanacak`">[DOĞRULANACAK: fotoğraf eklenecek]</span></div>`n      </figure>"
  }

  # --- Ulaşım
  $hatHtml = ($hat | % { "<span class=`"hat`">$_</span>" }) -join ' '
  $hatMetin = if ($hat.Count -gt 1) { "$hatHtml otobüslerinden birine" } else { "$hatHtml otobüsüne" }
  if ($mDur -le 1500) {
    $ekNot = ''
    if ($TERMINAL.ContainsKey($k)) {
      $t = $TERMINAL[$k]
      $ekNot = "`n          <p class=`"not`">Alternatif: <span class=`"hat`">139</span> veya <span class=`"hat`">139A</span> ile <strong>Şile Terminal</strong> durağında inip yürüyebilirsin (yaklaşık $($t[0]) m, ~$($t[1]) dk). <span class=`"tahmini`">tahmini</span></p>"
    }
    $yuruDaha = if ($yuru -le $toplamOtobus) { "`n          <p class=`"not`">Bu mekan için otobüs, doğrudan yürümekten daha kısa sürmüyor. Yürüyüş seçeneğine bak.</p>" } else { '' }
    $otobusHtml = Pencere 'secenek secenek--otobus' "<h3>🚌 Otobüs <span class=`"sure`">~$toplamOtobus dk + bekleme</span></h3>" `
      "<p>$hatHtml ile <strong>$(Kodla $durakAdTR)</strong> durağında in, ~$dakDur dk yürü</p>`n            $(CanliOzet $hat)" @"
<ol class="adimlar">
              <li><strong>Işık Üniversitesi Kampüsü</strong> durağında (Şile yönü, durak kodu 202232) <strong>Şile yönüne</strong> giden $hatMetin bin.</li>
              <li><strong>$(Kodla $durakAdTR)</strong> durağında in (durak kodu $durakKod). Yolculuk ~$otobus dk; ara duraklarla biraz daha uzun sürebilir. <span class="tahmini">tahmini</span></li>
              <li>Duraktan mekana yürü: yaklaşık $mDur m, ~$dakDur dk. <span class="tahmini">tahmini</span></li>
            </ol>
            $(SeferHtml $hat '            ')
            $(CanliSefer $hat)$ekNot$yuruDaha
            <p><a href="$(& $tarif 'transit')">Kampüs durağından toplu taşıma tarifini Google Maps'te aç →</a></p>
"@
  } else {
    $otobusHtml = Pencere 'secenek secenek--otobus' '<h3>🚌 Toplu taşıma</h3>' `
      '<p>Kampüsten geçen hatlarla pratik bağlantı yok: taksi öneriyoruz.</p>' @"
<p>Kampüsten geçen <span class="hat">139</span> <span class="hat">139A</span> <span class="hat">139T</span> hatlarının en yakın durağı bu mekana yaklaşık $([math]::Round($mDur/1000,1).ToString().Replace('.',',')) km uzakta. Bu yüzden bu hatlarla pratik bir bağlantı yok. Taksi öneriyoruz.</p>
            <p class="not">Bölgeye giden başka hat veya dolmuş: <span class="dogrulanacak">[DOĞRULANACAK]</span></p>
            <p><a href="$(& $tarif 'transit')">Güncel toplu taşıma seçeneklerini Google Maps'te kontrol et →</a></p>
"@
  }
  if ($yuru -le 45) {
    $yuruYorum = if ($yuru -le 25) { 'Kampüse yakın; yürüyerek rahatça gidilebilir.' } else { 'Hava güzelse yürünebilir, ama yol uzun. Akşam dönüşlerinde otobüs veya taksi daha uygun.' }
    $yuruHtml = Pencere 'secenek secenek--yuru' "<h3>🚶 Yürüyüş <span class=`"sure`">~$yuru dk · $yuruKm km</span></h3>" "<p>$yuruYorum</p>" `
      "<p><a href=`"$(& $tarif 'walking')`">Kampüs durağından yürüyüş tarifini Google Maps'te aç →</a></p>"
  } else {
    $yuruHtml = Pencere 'secenek secenek--yuru' '<h3>🚶 Yürüyüş</h3>' "<p>Yürüme mesafesi değil (~$yuruKm km).</p>" `
      "<p>Kampüs durağından yaklaşık $yuruKm km (~$yuru dk). <span class=`"tahmini`">tahmini</span></p>"
  }

  # --- Telefon
  $telLi = ''
  if ($gg.tel -and $gg.tel -ne 'null') {
    $telHref = '+90' + (($gg.tel -replace '[^0-9]', '') -replace '^0', '')
    $telLi = "`n          <li><span>📞</span><span><a href=`"tel:$telHref`">$($gg.tel)</a></span></li>"
  }
  $uyariHtml = if ($m.uyari) { "`n        <p class=`"uyari-not`">$($m.uyari)</p>" } else { '' }

  # --- Galeri
  $galeriHtml = ''
  if ($m.foto.Count -gt 1) {
    $items = ($m.foto | select -Skip 1 | % {
      $kr = if ($_.kredi) { "<br>Fotoğraf: $($_.kredi)" } else { '' }
      "          <figure>`n            <img src=`"../resimler/$($_.src)`" alt=`"$($_.alt)`" loading=`"lazy`">`n            <figcaption>$($_.cap)$kr</figcaption>`n          </figure>"
    }) -join "`n"
    $galeriHtml = @"

      <section class="kutu" id="galeri">
        <h2><span class="kutu-no">+</span> Fotoğraflar</h2>
        <div class="galeri">
$items
        </div>
      </section>
"@
  }

  # --- Kaynaklar
  $krediler = @($m.foto | ? { $_.kredi } | % { "<li>$($_.kredi)</li>" }); if (@($m.foto | ? { -not $_.kredi }).Count) { $krediler = @('<li>Mekan fotoğrafları: proje ekibi</li>') + $krediler }; $gorselKaynak = $krediler -join "`n          "
  if (-not $gorselKaynak) { $gorselKaynak = if ($m.foto.Count) { '<li>Mekan fotoğrafları: proje ekibi</li>' } else { '<li>Fotoğraf yok</li>' } }
  $ekKaynak = if ($m.kaynak) { "`n          <li>$($m.kaynak)</li>" } else { '' }

  $menu = @"
          <li><a href="#ulasim">Ulaşım</a></li>
          <li><a href="#konum">Konum</a></li>
          <li><a href="#puan">Puan</a></li>
          <li><a href="#yorumlar">Yorumlar</a></li>
"@
  $html = @"
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$($m.ad) | Şile Rehberi</title>
  <meta name="description" content="$($m.ad), Şile: Işık Üniversitesi'nden arabasız ulaşım, adres, harita, Google puanı ve yorumlar.">
  <link rel="stylesheet" href="../css/style.css">
</head>
<body class="kat-$($m.kat)">
$(Ust '../' $menu)

  <main id="icerik">
  <div class="mekan-bant">
  <div class="kapsayici">
    <p class="ekmek"><a href="../index.html">Ana sayfa</a> › <a href="../index.html#$($m.kat)">$(Kodla $kat.ad)</a> › $($m.ad)</p>

    <!-- ===== Mekan özeti ===== -->
    <section class="mekan-ust">
      $gorsel
      <div class="mekan-ozet">
        <span class="etiket">$($kat.simge) $(Kodla $kat.ad)</span>
        <h1>$($m.ad)</h1>
        <p>$($m.acik)</p>$uyariHtml
        <ul class="ozet-liste">
          <li><span>📍</span><span>$($m.adres)</span></li>$telLi
          <li><span>🚕</span><span>Kampüs durağından arabayla ~$araba dk ($arabaKm km) <span class="tahmini">tahmini</span></span></li>
          <li><span>⭐</span><span>Google: <strong>$puan</strong> / 5 · $yorum</span></li>
        </ul>
        $(HavaKutusu $k)
      </div>
    </section>
  </div>
  </div>

  <div class="kapsayici">
    <div class="mekan-icerik">

      <!-- ===== 1. Ulaşım ===== -->
      <section class="kutu" id="ulasim">
        <h2><span class="kutu-no">1</span> Okuldan arabasız ulaşım</h2>
        <p class="uyari-not">📍 <strong>Başlangıç noktası:</strong> kampüsün önündeki <strong>Işık Üniversitesi Kampüsü</strong> otobüs durağı (Şile yönü, durak kodu 202232). Tüm süre ve mesafeler bu duraktan hesaplanmış tahminlerdir; trafik ve bekleme dahil değildir.</p>

$(Pencere 'secenek secenek--taksi' "<h3>🚕 Taksi <span class=`"sure`">~$araba dk · $arabaKm km</span></h3>" `
  "<p><strong>Şile Taksi</strong>: <a href=`"tel:+902167112127`"><strong>0216 711 21 27</strong></a></p>" `
  "<p><strong>Şile Taksi</strong>, Terminal Meydanı No:10.</p>`n            <p class=`"not`">Google Haritalar'da kampüs çevresinde kayıtlı tek taksi durağı bu. Durak Şile merkezde olduğu için taksinin kampüs durağına gelmesi $TAKSI_GELIS sürer. <span class=`"tahmini`">tahmini</span></p>")
$otobusHtml
$yuruHtml
      </section>

      <!-- ===== 2. Konum ===== -->
      <section class="kutu" id="konum">
        <h2><span class="kutu-no">2</span> Konum</h2>
        <p><strong>Adres:</strong> $($m.adres)</p>
        <div class="harita">
          <iframe src="$harita" title="$($m.ad) konumu, Google Haritalar" loading="lazy" referrerpolicy="no-referrer-when-downgrade"></iframe>
        </div>
        <div class="butonlar">
          <a class="buton" href="$ac">📍 Haritada aç</a>
          <a class="buton buton--ikincil" href="$(& $tarif 'transit')">🧭 Kampüs durağından yol tarifi</a>
        </div>
      </section>

      <!-- ===== 3. Google puanı ===== -->
      <section class="kutu" id="puan">
        <h2><span class="kutu-no">3</span> Google puanı</h2>
        <div class="puan">
          <span class="puan-deger">$puan</span>
          <span class="yildizlar" style="--oran: $oran" role="img" aria-label="5 üzerinden $puan yıldız"></span>
          <span class="puan-alt">/ 5 · <strong>$yorum</strong></span>
        </div>
        <p class="not">Kaynak: Google Haritalar mekan kartı. Son kontrol: $KONTROL. Puanlar zamanla değişebilir.</p>
      </section>

      <!-- ===== 4. Yorumlar ===== -->
      <section class="kutu" id="yorumlar">
        <h2><span class="kutu-no">4</span> Öne çıkan Google yorumları</h2>
        <ul class="yorumlar">
$((1..3 | % { YorumKart $k $_ }) -join "`n")
        </ul>
        <a class="buton buton--ikincil" href="$yorumlar">💬 Google'daki tüm yorumları gör</a>
      </section>
$galeriHtml
    </div>
  </div>
  </main>

  <footer class="alt">
    <div class="kapsayici alt-izgara">
      <div>
        <h2>Kaynaklar</h2>
        <ul>
          <li>Adres, telefon, konum, puan ve yorum sayısı: <a href="$ac">Google Haritalar</a> ($KONTROL)</li>$yorumKaynak$ekKaynak
          <li>Hatlar, duraklar ve planlı sefer saatleri: İETT (İBB açık veri servisi), <a href="https://iett.istanbul/RouteDetail?hkod=139">iett.istanbul</a></li>
          <li>Okul adresi: <a href="https://www.isikun.edu.tr/en/contact">Işık Üniversitesi</a></li>
          <li>Süre ve mesafe: © <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> katkıcıları (OSRM ile tahmini)</li>
        </ul>
      </div>
      <div>
        <h2>Görseller</h2>
        <ul>
          $gorselKaynak
        </ul>
        <p class="kucuk">Bilgiler $KONTROL tarihinde kontrol edildi.</p>
        <p class="kucuk"><a href="../index.html">← Tüm mekanlar</a></p>
      </div>
    </div>
  </footer>
$(Scriptler '../')
</body>
</html>
"@
  Kaydet (Join-Path $Kok "mekanlar\$k.html") $html
}

# ================= ANA SAYFA =================
$sira = 0
$bolumler = foreach ($kk in $KATEGORI.Keys) {
  $liste = $MEKANLAR.Keys | ? { $MEKANLAR[$_].kat -eq $kk }
  $kartlar = foreach ($k in $liste) {
    $m = $MEKANLAR[$k]; $gg = $g.$k; $r = $rot[$k]; $sira++
    $img = if ($m.foto.Count) { "<img src=`"resimler/$($m.foto[0].src)`" alt=`"$($m.foto[0].alt)`" loading=`"lazy`">" } else { "<div class=`"gorsel-yok`" role=`"img`" aria-label=`"Görsel yok`">📷 Fotoğraf yok</div>" }
    # JS sıralaması için: puan nokta ondalıklı, yorum yalnız rakam ("1.234 yorum" -> 1234), taksi dakika
    $veri = "data-sira=`"$sira`" data-puan=`"$(([string](Puan $gg.puan)).Replace(',', '.'))`" data-yorum=`"$($gg.yorum -replace '\D', '')`" data-taksi=`"$([int]$r.araba_dk)`""
@"
            <li class="kart" $veri>
              $img
              <div class="kart-govde">
                <h3><a href="mekanlar/$k.html">$($m.ad)</a></h3>
                <p>$($m.kisa)</p>
                <div class="kart-alt">
                  <span class="kart-puan">$(Puan $gg.puan)</span><span class="kart-sure">$($gg.yorum)</span><span class="kart-sure">🚕 ~$($r.araba_dk) dk</span>
                </div>
              </div>
            </li>
"@
  }
@"
        <section class="kategori kat-$kk" id="$kk">
          <h2><span class="simge" aria-hidden="true">$($KATEGORI[$kk].simge)</span> $(Kodla $KATEGORI[$kk].ad) <small>$(@($liste).Count) mekan</small></h2>
          <ul class="kartlar">
$($kartlar -join "`n")
          </ul>
        </section>
"@
}
$cipler = "            <li class=`"kat-tumu`" hidden><a href=`"#mekanlar`">Tümü</a></li>`n" + ($KATEGORI.Keys | % { "            <li class=`"kat-$_`"><a href=`"#$_`">$($KATEGORI[$_].simge) $(Kodla $KATEGORI[$_].ad)</a></li>" }) -join "`n"
$menu = @"
          <li><a href="#mekanlar">Mekanlar</a></li>
          <li><a href="#ulasim">Okuldan ulaşım</a></li>
          <li><a href="#hakkinda">Hakkında</a></li>
"@
# Ana sayfa "Okuldan çıkarken" pencereleri. Şablonun dışında üretilir: here-string içinde here-string olmaz.
$taksiGelis = ($TAKSI_GELIS -split ' \(')[0]   # '~9 dk (10,3 km)' -> '~9 dk'
$otobusGovde = @"
<ul>
              <li>Kampüs önündeki durak: <strong>Işık Üniversitesi Kampüsü</strong> (Şile yönü: 202232)</li>
              <li><span class="hat">139</span> Üsküdar–Şile, <span class="hat">139A</span> Üsküdar–Şile/Ağva, <span class="hat">139T</span> Tepeüstü–Şile. Üçü de Kumbaba'dan geçip Şile merkeze gider.</li>
              <li>Şile Merkez – Kampüs – Çekmeköy Metro arasında kooperatif dolmuşları çalışır.</li>
            </ul>
            $(SeferHtml @('139','139A','139T') '            ')
            $(CanliSefer @('139T','139A','139'))
"@
$bilgiKartlari = @(
  (Pencere 'bilgi bilgi--baslangic' '<h3><span class="simge">📍</span> Başlangıç noktası</h3>' `
    '<p><strong>Işık Üniversitesi Kampüsü</strong> durağı · Şile yönü · kod 202232</p>' `
    "<p>Kampüsün önündeki otobüs durağı. Sitedeki bütün tarif ve süreler buradan başlar.</p>`n            <p class=`"not`">Kampüs adresi: Meşrutiyet Mah., Üniversite Sok. No:2, 34980 Şile/İstanbul</p>"),
  (Pencere 'bilgi bilgi--otobus' '<h3><span class="simge">🚌</span> Otobüs ve dolmuş</h3>' `
    "<p><span class=`"hat`">139T</span> <span class=`"hat`">139A</span> <span class=`"hat`">139</span> Şile yönü, Kumbaba'dan merkeze</p>`n            $(CanliOzet @('139T','139A','139'))" $otobusGovde),
  (Pencere 'bilgi bilgi--taksi' '<h3><span class="simge">🚕</span> Taksi</h3>' `
    "<p><strong>Şile Taksi</strong>: <a href=`"tel:+902167112127`"><strong>0216 711 21 27</strong></a></p>`n            <p>Kampüs durağına gelişi $taksiGelis</p>" `
    "<p>Terminal Meydanı No:10 (Şile merkez).</p>`n            <p class=`"not`">Google Haritalar'da kampüs çevresinde kayıtlı tek taksi durağı. Kampüs durağına gelişi $TAKSI_GELIS. <span class=`"tahmini`">tahmini</span></p>")
) -join "`n"

$index = @"
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Şile Rehberi | Işık Üniversitesi öğrencileri için mekanlar</title>
  <meta name="description" content="Işık Üniversitesi Şile kampüsü öğrencileri için Şile'deki kafeler, restoranlar ve gezilecek yerler: okuldan ulaşım, konum, Google puanı ve yorumlar.">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
$(Ust '' $menu)

  <main id="icerik">
    <section class="giris">
      <div class="kapsayici">
        <h1>Kampüsten çık, Şile'yi keşfet</h1>
        <p>Işık Üniversitesi öğrencileri için Şile'de kahve, yemek ve gezi rehberi. Her mekanda arabasız ulaşım, konum, Google puanı ve öne çıkan yorumlar.</p>
        <nav aria-label="Kategoriler">
          <ul class="cipler">
$cipler
          </ul>
        </nav>
        <section class="hava hava--ana" data-bolgeler aria-live="polite" hidden>
          <h2>Şile'de şu an</h2>
          <ul class="hava-liste"></ul>
          <p class="hava-dalga"></p>
          <p class="hava-kaynak"></p>
        </section>
      </div>
    </section>

    <!-- Okuldan genel ulaşım özeti -->
    <section class="bolum bolum--deniz" id="ulasim">
      <div class="kapsayici">
        <div class="bolum-baslik">
          <h2>Okuldan çıkarken</h2>
          <p>Tüm mekan sayfalarındaki tarif ve süreler kampüs önündeki <strong>Işık Üniversitesi Kampüsü</strong> otobüs durağından başlar ve tahminidir. Okulun Şile merkezine servisi yok.</p>
        </div>
        <div class="bilgi-izgara">
$bilgiKartlari
        </div>
      </div>
    </section>

    <!-- Mekanlar -->
    <section class="bolum" id="mekanlar">
      <div class="kapsayici">
        <div class="bolum-baslik">
          <h2>Mekanlar</h2>
          <p>$($MEKANLAR.Count) mekan, $($KATEGORI.Count) kategori. Karta tıkla: ulaşım, harita, puan ve yorumlar.</p>
        </div>
        <div class="arac-cubugu" hidden>
          <input type="search" id="ara" placeholder="Mekan ara…" aria-label="Mekan ara" autocomplete="off">
          <select id="sirala" aria-label="Sırala">
            <option value="varsayilan">Önerilen sıra</option>
            <option value="puan">Puana göre</option>
            <option value="yakin">En yakın (taksi)</option>
          </select>
        </div>
        <p id="sonuc-yok" class="sonuc-yok" hidden>Aramana uyan mekan yok.</p>
$($bolumler -join "`n")
      </div>
    </section>
  </main>

  <footer class="alt" id="hakkinda">
    <div class="kapsayici alt-izgara">
      <div>
        <h2>Hakkında</h2>
        <p>Bu site, Işık Üniversitesi web tasarım dersi için hazırlanmış bir öğrenci projesidir. Google puanları ve yorum sayıları $KONTROL tarihinde Google Haritalar'dan alındı ve zamanla değişebilir. Sarı kesik çerçeveli <span class="dogrulanacak">[DOĞRULANACAK]</span> alanlar henüz teyit edilmemiş bilgilerdir.</p>
        <p class="kucuk">Süreler © OpenStreetMap katkıcıları verisiyle hesaplanmış tahminlerdir. Hat ve durak bilgisi: İETT.</p>
      </div>
      <div>
        <h2>Görseller</h2>
        <ul>
          <li>Mekan fotoğrafları: proje ekibi</li>
          <li>Kapak (Şile Feneri'nden Şile Kalesi): <a href="https://commons.wikimedia.org/wiki/File:%C5%9Eile_Kalesi_from_%C5%9Eile_Feneri,_%C5%9Eile,_%C4%B0stanbul_Turkey_2025.jpg">Zach1055</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons</li>
          <li>Şile Kalesi: <a href="https://commons.wikimedia.org/wiki/File:%C5%9Eile_Kalesi.jpg">Fatih Ahıskalı</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons</li>
          <li>Saklıgöl: <a href="https://commons.wikimedia.org/wiki/File:%C5%9Eile_Sakl%C4%B1g%C3%B6l_01.jpg">Justinianus</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons</li>
          <li>Kilimli Koyu: <a href="https://commons.wikimedia.org/wiki/File:Kilimli_Koyu.jpg">Emregulerx</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons</li>
          <li>Göksu Deresi, Ağva (Hacılı Şelalesi için temsili): <a href="https://commons.wikimedia.org/wiki/File:A%C4%9Fva_-_G%C3%B6ksu_river_with_fishing_boats.jpg">Alena Belova for Exhibo</a>, <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.tr">CC BY-SA 4.0</a>, Wikimedia Commons</li>
          <li>Hamburger (Balkon Burger için temsili): <a href="https://commons.wikimedia.org/wiki/File:NCI_Visuals_Food_Hamburger.jpg">Len Rizzi, National Cancer Institute</a>, kamu malı, Wikimedia Commons</li>
        </ul>
        <h2>Kaynaklar</h2>
        <ul>
          <li><a href="https://www.isikun.edu.tr/en/contact">Işık Üniversitesi iletişim ve ulaşım</a></li>
          <li><a href="https://iett.istanbul/RouteDetail?hkod=139">İETT 139 hattı</a></li>
          <li><a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a></li>
        </ul>
      </div>
    </div>
  </footer>
$(Scriptler '')
</body>
</html>
"@
Kaydet (Join-Path $Kok 'index.html') $index
Kaydet (Join-Path $Kok 'js\seferler.js') (SeferJs)
Kaydet (Join-Path $Kok 'js\bolgeler.js') (BolgeJs)
"Üretildi: $($MEKANLAR.Count) mekan + index"
