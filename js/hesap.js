// Şile Rehberi: DOM'a dokunmayan saf hesaplar. Testleri: araclar/test/test.html
var Hesap = (function () {
  var HARF = { 'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u', 'â': 'a', 'î': 'i', 'û': 'u' };

  // Aramada Türkçe harf ve büyük/küçük harf farkını yok sayar: "IŞIK" -> "isik"
  function normalize(s) {
    return String(s == null ? '' : s)
      .toLocaleLowerCase('tr-TR')
      .replace(/[çğıöşüâîû]/g, function (h) { return HARF[h]; })
      .replace(/\s+/g, ' ')
      .trim();
  }

  // Sorgunun her kelimesi metinde geçiyorsa true
  function eslesir(metin, sorgu) {
    var m = normalize(metin), q = normalize(sorgu);
    if (!q) return true;
    return q.split(' ').every(function (k) { return m.indexOf(k) !== -1; });
  }

  // a, b: {sira, puan, yorum, taksi}; mod: 'varsayilan' | 'puan' | 'yakin'
  function karsilastir(a, b, mod) {
    if (mod === 'puan') return (b.puan - a.puan) || (b.yorum - a.yorum);
    if (mod === 'yakin') return (a.taksi - b.taksi) || (b.puan - a.puan);
    return a.sira - b.sira;
  }

  // ---- Sefer saatleri. Gün ve saat her zaman İstanbul'a göre (cihazın saat dilimi ne olursa olsun).
  var GUN_TIPI = { 'Pazartesi': 'I', 'Salı': 'I', 'Çarşamba': 'I', 'Perşembe': 'I', 'Cuma': 'I', 'Cumartesi': 'C', 'Pazar': 'P' };
  var bicim = new Intl.DateTimeFormat('tr-TR', { timeZone: 'Europe/Istanbul', weekday: 'long', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' });

  // -> {gun: 'I'|'C'|'P', dakika: gece yarısından beri, etiket: "Salı 14:05"}
  function istanbulSaati(tarih) {
    var p = {};
    bicim.formatToParts(tarih).forEach(function (x) { p[x.type] = x.value; });
    var saat = +p.hour % 24, dk = +p.minute;
    return { gun: GUN_TIPI[p.weekday], dakika: saat * 60 + dk, etiket: p.weekday + ' ' + iki(saat) + ':' + iki(dk) };
  }

  function iki(n) { return (n < 10 ? '0' : '') + n; }
  function dakikaya(s) { var p = s.split(':'); return +p[0] * 60 + +p[1]; }

  // "HH:MM" listesinden dakika'dan sonraki (eşit dahil) ilk adet saat
  function siradaki(saatler, dakika, adet) {
    return saatler.filter(function (s) { return dakikaya(s) >= dakika; }).slice(0, adet);
  }

  // saate kalan dakika; geçtiyse null
  function kalan(saat, dakika) {
    var f = dakikaya(saat) - dakika;
    return f >= 0 ? f : null;
  }

  // Verilen hatlar arasında dakika'dan sonraki en erken kalkış: {hat, saat} ya da null
  function enYakinKalkis(sile, hatlar, gun, dakika) {
    var en = null;
    hatlar.forEach(function (h) {
      var s = siradaki((sile[h] && sile[h][gun]) || [], dakika, 1)[0];
      if (s && (!en || dakikaya(s) < dakikaya(en.saat))) en = { hat: h, saat: s };
    });
    return en;
  }

  function sureMetni(dk) {
    var sa = Math.floor(dk / 60), d = dk % 60;
    if (!sa) return d + ' dk';
    return sa + ' sa' + (d ? ' ' + d + ' dk' : '');
  }

  // ---- Hava (Open-Meteo). WMO hava kodu -> Türkçe metin ve simge
  var HAVA = [
    [[0], 'Açık', '☀️'], [[1, 2], 'Az bulutlu', '🌤️'], [[3], 'Kapalı', '☁️'], [[45, 48], 'Sisli', '🌫️'],
    [[51, 53, 55, 56, 57], 'Çisenti', '🌦️'], [[61, 63, 65, 66, 67, 80, 81, 82], 'Yağmurlu', '🌧️'],
    [[71, 73, 75, 77, 85, 86], 'Karlı', '🌨️'], [[95, 96, 99], 'Fırtınalı', '⛈️']
  ];
  function havaMetni(kod) {
    for (var i = 0; i < HAVA.length; i++) if (HAVA[i][0].indexOf(kod) !== -1) return { metin: HAVA[i][1], simge: HAVA[i][2] };
    return { metin: '', simge: '' };
  }

  function sayi(x) { return typeof x === 'number' && isFinite(x); }

  // yer: Open-Meteo yanıtındaki tek konum. Sıcaklık yoksa null.
  function havaOzet(yer) {
    var c = yer && yer.current;
    if (!c || !sayi(c.temperature_2m)) return null;
    var h = havaMetni(c.weather_code);
    return {
      sicaklik: Math.round(c.temperature_2m),
      hissedilen: sayi(c.apparent_temperature) ? Math.round(c.apparent_temperature) : null,
      ruzgar: sayi(c.wind_speed_10m) ? Math.round(c.wind_speed_10m) : null,
      metin: h.metin, simge: h.simge,
      saat: String(c.time || '').slice(11, 16)
    };
  }

  function dalga(deniz) {
    var w = deniz && deniz.current && deniz.current.wave_height;
    return sayi(w) ? Math.round(w * 10) / 10 : null;
  }

  // Aynı ızgara noktasına düşen bölgeleri tek satırda birleştirir; verisi bozuk olanları atlar.
  function bolgeleriBirlestir(bolgeler, yanitlar) {
    var satirlar = [], anahtarlar = {};
    bolgeler.forEach(function (b, i) {
      var y = yanitlar[i], ozet = havaOzet(y);
      if (!ozet) return;
      var anahtar = y.latitude + ',' + y.longitude;
      if (anahtar in anahtarlar) satirlar[anahtarlar[anahtar]].adlar.push(b.ad);
      else { anahtarlar[anahtar] = satirlar.length; satirlar.push({ adlar: [b.ad], ozet: ozet }); }
    });
    return satirlar;
  }

  return {
    normalize: normalize, eslesir: eslesir, karsilastir: karsilastir,
    istanbulSaati: istanbulSaati, siradaki: siradaki, kalan: kalan, sureMetni: sureMetni, enYakinKalkis: enYakinKalkis,
    havaMetni: havaMetni, havaOzet: havaOzet, dalga: dalga, bolgeleriBirlestir: bolgeleriBirlestir
  };
})();
