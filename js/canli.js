// Şile Rehberi: sayfa açılınca tarayıcıda çekilen canlı veri.
// Şimdilik yalnız Open-Meteo (anahtarsız, CORS açık). İleride canlı otobüs için bir aracı sunucu buraya bağlanabilir.
// Kural: veri gelmezse kutu gizli kalır; dış kaynaktan gelen hiçbir şey innerHTML'e yazılmaz.
(function () {
  'use strict';

  var HAVA_URL = 'https://api.open-meteo.com/v1/forecast';
  var DENIZ_URL = 'https://marine-api.open-meteo.com/v1/marine';
  var ONBELLEK_MS = 15 * 60 * 1000, ZAMAN_ASIMI_MS = 8000;

  function adres(taban, noktalar, alanlar) {
    return taban + '?latitude=' + noktalar.map(function (n) { return n.lat; }).join(',') +
      '&longitude=' + noktalar.map(function (n) { return n.lng; }).join(',') +
      '&current=' + alanlar + '&wind_speed_unit=kmh&timezone=Europe%2FIstanbul';
  }

  // JSON çeker; 15 dk sessionStorage'da saklar. Hata olursa reddedilir.
  function cek(url) {
    try {
      var kayit = JSON.parse(sessionStorage.getItem('hava:' + url) || 'null');
      if (kayit && Date.now() - kayit.t < ONBELLEK_MS) return Promise.resolve(kayit.veri);
    } catch (e) { /* sessionStorage kapalı olabilir */ }
    var iptal = 'AbortController' in window ? new AbortController() : null;
    var zamanlayici = iptal && setTimeout(function () { iptal.abort(); }, ZAMAN_ASIMI_MS);
    return fetch(url, iptal ? { signal: iptal.signal } : {})
      .then(function (r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
      .then(function (veri) {
        clearTimeout(zamanlayici);
        try { sessionStorage.setItem('hava:' + url, JSON.stringify({ t: Date.now(), veri: veri })); } catch (e) { /* yer yoksa önemli değil */ }
        return veri;
      });
  }

  function ozetMetni(o) {
    var parcalar = [(o.simge + ' ' + o.sicaklik + '° ' + o.metin).trim()];
    if (o.hissedilen !== null) parcalar.push('hissedilen ' + o.hissedilen + '°');
    if (o.ruzgar !== null) parcalar.push('rüzgâr ' + o.ruzgar + ' km/sa');
    return parcalar.join(' · ');
  }

  function kaynakYaz(p, saat) {
    p.textContent = 'Kaynak: ';
    var a = document.createElement('a');
    a.href = 'https://open-meteo.com/';
    a.textContent = 'Open-Meteo.com';
    p.appendChild(a);
    if (saat) p.appendChild(document.createTextNode(', ' + saat + ' itibarıyla'));
  }

  function anaKutu(kutu) {
    if (typeof BOLGELER === 'undefined' || !BOLGELER.liste.length) return;
    var hava = cek(adres(HAVA_URL, BOLGELER.liste, 'temperature_2m,apparent_temperature,weather_code,wind_speed_10m'));
    var deniz = cek(adres(DENIZ_URL, [BOLGELER.deniz], 'wave_height')).catch(function () { return null; });
    Promise.all([hava, deniz]).then(function (s) {
      var satirlar = Hesap.bolgeleriBirlestir(BOLGELER.liste, [].concat(s[0]));
      if (!satirlar.length) return;
      var ul = kutu.querySelector('.hava-liste');
      ul.textContent = '';
      satirlar.forEach(function (st) {
        var li = document.createElement('li');
        var b = document.createElement('strong');
        b.textContent = st.adlar.join(', ');
        li.appendChild(b);
        li.appendChild(document.createTextNode(' — ' + ozetMetni(st.ozet)));
        ul.appendChild(li);
      });
      var d = Hesap.dalga(s[1]), dp = kutu.querySelector('.hava-dalga');
      dp.textContent = d === null ? '' : '🌊 Şile açıklarında dalga ' + String(d).replace('.', ',') + ' m';
      dp.hidden = d === null;
      kaynakYaz(kutu.querySelector('.hava-kaynak'), satirlar[0].ozet.saat);
      kutu.hidden = false;
    }).catch(function () { /* hava gelmedi: kutu gizli kalır */ });
  }

  function mekanKutusu(kutu) {
    var nokta = { lat: kutu.dataset.lat, lng: kutu.dataset.lng };
    cek(adres(HAVA_URL, [nokta], 'temperature_2m,apparent_temperature,weather_code,wind_speed_10m')).then(function (y) {
      var o = Hesap.havaOzet([].concat(y)[0]);
      if (!o) return;
      kutu.querySelector('.hava-satir').textContent = ozetMetni(o);
      kaynakYaz(kutu.querySelector('.hava-kaynak'), o.saat);
      kutu.hidden = false;
    }).catch(function () { /* kutu gizli kalır */ });
  }

  function havaKutusunuKur() {
    if (!('fetch' in window) || !('Promise' in window)) return;
    [].forEach.call(document.querySelectorAll('.hava[data-bolgeler]'), anaKutu);
    [].forEach.call(document.querySelectorAll('.hava[data-lat][data-lng]'), mekanKutusu);
  }

  havaKutusunuKur();
})();
