// Şile Rehberi: sayfaya bağlanan davranışlar. Hesaplar js/hesap.js'te.
(function () {
  'use strict';

  // ---- Ana sayfa: arama, kategori filtresi, sıralama
  function filtreyiKur() {
    var ara = document.getElementById('ara');
    if (!ara) return;
    var sirala = document.getElementById('sirala');
    var sonucYok = document.getElementById('sonuc-yok');
    var bolumler = [].slice.call(document.querySelectorAll('section.kategori'));
    var cipler = [].slice.call(document.querySelectorAll('.cipler a'));
    var kategoriler = bolumler.map(function (b) { return b.id; });
    var secili = null;

    document.querySelector('.arac-cubugu').hidden = false;
    document.querySelector('.cipler .kat-tumu').hidden = false;

    function uygula() {
      var gorunen = 0;
      bolumler.forEach(function (b) {
        var kartGorunen = 0;
        [].forEach.call(b.querySelectorAll('.kart'), function (k) {
          k.hidden = !Hesap.eslesir(k.textContent, ara.value);
          if (!k.hidden) kartGorunen++;
        });
        b.hidden = (secili && b.id !== secili) || kartGorunen === 0;
        if (!b.hidden) gorunen++;
      });
      sonucYok.hidden = gorunen > 0;
      cipler.forEach(function (a) {
        var hedef = a.getAttribute('href').slice(1);
        var aktif = secili ? hedef === secili : hedef === 'mekanlar';
        if (aktif) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current');
      });
    }

    function hashOku() {
      var h = decodeURIComponent(location.hash.slice(1));
      if (kategoriler.indexOf(h) !== -1) secili = h;
      else if (h === 'mekanlar' || h === '') secili = null;
      else return; // #ulasim gibi diğer bağlantılar filtreyi değiştirmez
      uygula();
    }

    function sirayiUygula() {
      var mod = sirala.value;
      [].forEach.call(document.querySelectorAll('ul.kartlar'), function (ul) {
        var kartlar = [].slice.call(ul.children);
        kartlar.sort(function (x, y) { return Hesap.karsilastir(veri(x), veri(y), mod); });
        kartlar.forEach(function (k) { ul.appendChild(k); });
      });
    }

    function veri(k) {
      return { sira: +k.dataset.sira, puan: +k.dataset.puan, yorum: +k.dataset.yorum, taksi: +k.dataset.taksi };
    }

    ara.addEventListener('input', uygula);
    sirala.addEventListener('change', sirayiUygula);
    window.addEventListener('hashchange', hashOku);
    hashOku();
    uygula();
  }

  // ---- Sıradaki kalkış ve son dönüş (İETT planı, js/seferler.js)
  function el(etiket, sinif, metin) {
    var e = document.createElement(etiket);
    if (sinif) e.className = sinif;
    if (metin != null) e.textContent = metin;
    return e;
  }
  function hatEtiketi(h) { return el('span', 'hat', h); }

  function seferKutusunuDoldur(kutu, simdi) {
    var hatlar = kutu.dataset.hatlar.split(',').filter(function (h) { return SEFERLER.sile[h]; });
    var donus = SEFERLER.donus139T[simdi.gun] || [];
    kutu.textContent = '';

    var baslik = el('p', 'canli-baslik');
    baslik.appendChild(el('strong', null, 'Şu an ' + simdi.etiket));
    baslik.appendChild(document.createTextNode(' · İETT planı'));
    kutu.appendChild(baslik);

    var liste = el('ul');
    hatlar.forEach(function (h) {
      var li = el('li');
      var sonraki = Hesap.siradaki(SEFERLER.sile[h][simdi.gun] || [], simdi.dakika, 2);
      li.appendChild(hatEtiketi(h));
      li.appendChild(document.createTextNode(sonraki.length
        ? ' ilk duraktan sıradaki kalkış: ' + sonraki.join(', ')
        : ' bugün başka planlı kalkış yok'));
      liste.appendChild(li);
    });
    kutu.appendChild(liste);

    if (donus.length) {
      var son = donus[donus.length - 1], kalan = Hesap.kalan(son, simdi.dakika);
      var p = el('p', 'canli-donus');
      if (kalan !== null) {
        p.appendChild(document.createTextNode("Şile'den son "));
        p.appendChild(hatEtiketi('139T'));
        p.appendChild(document.createTextNode(' dönüşü ' + son + ' (' + Hesap.sureMetni(kalan) + ' kaldı)'));
      } else {
        p.appendChild(document.createTextNode('Bugünün son '));
        p.appendChild(hatEtiketi('139T'));
        p.appendChild(document.createTextNode(' dönüşü geçti (' + son + '). Taksi: '));
        var a = el('a', null, '0216 711 21 27');
        a.href = 'tel:+902167112127';
        p.appendChild(a);
      }
      kutu.appendChild(p);
    }

    kutu.appendChild(el('p', 'not', 'Saatler hattın ilk durağından kalkıştır; otobüs kampüsten daha sonra geçer. Resmi tatillerde plan değişebilir.'));
    kutu.hidden = false;
  }

  // Pencere özetindeki tek satır: "Sıradaki: 139T 14:20 · son dönüş 21:00 (6 sa 40 dk kaldı)"
  function seferOzetiniDoldur(p, simdi) {
    var hatlar = p.dataset.hatlar.split(',');
    var donus = SEFERLER.donus139T[simdi.gun] || [];
    var en = Hesap.enYakinKalkis(SEFERLER.sile, hatlar, simdi.gun, simdi.dakika);
    p.textContent = '';
    if (en) {
      p.appendChild(document.createTextNode('Sıradaki: '));
      p.appendChild(hatEtiketi(en.hat));
      p.appendChild(document.createTextNode(' ' + en.saat));
    } else {
      p.appendChild(document.createTextNode('Bugün başka planlı kalkış yok'));
    }
    if (donus.length) {
      var son = donus[donus.length - 1], kalan = Hesap.kalan(son, simdi.dakika);
      p.appendChild(document.createTextNode(kalan !== null
        ? ' · son dönüş ' + son + ' (' + Hesap.sureMetni(kalan) + ' kaldı)'
        : ' · son dönüş geçti (' + son + ')'));
    }
    p.hidden = false;
    var yedek = p.parentNode.querySelector('.canli-yedek');
    if (yedek) yedek.hidden = true;
  }

  function seferKutusunuKur() {
    var kutular = document.querySelectorAll('.canli-sefer');
    var ozetler = document.querySelectorAll('.canli-ozet');
    if ((!kutular.length && !ozetler.length) || typeof SEFERLER === 'undefined') return;
    function yenile() {
      var simdi = Hesap.istanbulSaati(new Date());
      [].forEach.call(kutular, function (k) { seferKutusunuDoldur(k, simdi); });
      [].forEach.call(ozetler, function (p) { seferOzetiniDoldur(p, simdi); });
    }
    yenile();
    setInterval(yenile, 60 * 1000);
  }

  filtreyiKur();
  seferKutusunuKur();
})();
