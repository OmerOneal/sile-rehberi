// js/hesap.js birim testleri. Sonuç #sonuc içine "GECTI|KALDI: ad" satırları ve "SONUC: n gecti, m kaldi" olarak yazılır.
var satirlar = [], gecen = 0, kalan = 0;
function test(ad, fn) {
  try { fn(); gecen++; satirlar.push('GECTI: ' + ad); }
  catch (e) { kalan++; satirlar.push('KALDI: ' + ad + ' -> ' + e.message); }
}
function esit(gercek, beklenen) {
  var g = JSON.stringify(gercek), b = JSON.stringify(beklenen);
  if (g !== b) throw new Error('beklenen ' + b + ', gelen ' + g);
}

// --- Arama ve sıralama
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

// --- Sefer saatleri (İstanbul saatine göre)
test('istanbul pazar gece', () => { const s = Hesap.istanbulSaati(new Date('2026-12-19T22:30:00Z')); esit([s.gun, s.dakika], ['P', 90]); });
test('istanbul salı', () => { const s = Hesap.istanbulSaati(new Date('2026-12-15T11:05:00Z')); esit([s.gun, s.dakika, s.etiket], ['I', 845, 'Salı 14:05']); });
test('istanbul cumartesi', () => esit(Hesap.istanbulSaati(new Date('2026-12-19T09:00:00Z')).gun, 'C'));
test('sıradaki', () => esit(Hesap.siradaki(['06:20','14:05','14:20','19:10'], 845, 2), ['14:05','14:20']));
test('sıradaki yok', () => esit(Hesap.siradaki(['06:20','19:10'], 1410, 2), []));
test('kalan', () => esit(Hesap.kalan('21:00', 845), 415));
test('kalan geçti', () => esit(Hesap.kalan('21:00', 1290), null));
test('süre', () => esit([45,130,120].map(Hesap.sureMetni), ['45 dk','2 sa 10 dk','2 sa']));

const SILE = { '139T': { I: ['06:20', '14:30'] }, '139A': { I: ['14:10', '20:30'] } };
test('en yakın kalkış hatlar arası', () => esit(Hesap.enYakinKalkis(SILE, ['139T', '139A'], 'I', 845), { hat: '139A', saat: '14:10' }));
test('en yakın kalkış yok', () => esit(Hesap.enYakinKalkis(SILE, ['139T', '139A'], 'I', 1300), null));
test('en yakın kalkış bilinmeyen hat/gün', () => esit(Hesap.enYakinKalkis(SILE, ['999', '139T'], 'P', 0), null));

// --- Hava (Open-Meteo yanıtları: fixture.js)
test('hava metni', () => esit([0,2,63,95,999].map(k => Hesap.havaMetni(k).metin), ['Açık','Az bulutlu','Yağmurlu','Fırtınalı','']));
test('özet tam', () => { const o = Hesap.havaOzet(FIXTURE.coklu[0]); esit([typeof o.sicaklik, typeof o.ruzgar, /^\d\d:\d\d$/.test(o.saat)], ['number','number',true]); });
test('özet bozuk', () => esit([Hesap.havaOzet({}), Hesap.havaOzet({current:{temperature_2m:null}})], [null, null]));
test('dalga', () => esit(typeof Hesap.dalga(FIXTURE.deniz), 'number'));
test('dalga yok', () => esit([Hesap.dalga(null), Hesap.dalga({current:{wave_height:null}})], [null, null]));
test('birleştir', () => esit(Hesap.bolgeleriBirlestir([{ad:'Kumbaba'},{ad:'Ahmetli'},{ad:'Hacıllı'}], FIXTURE.coklu).map(s => s.adlar), [['Kumbaba','Ahmetli'],['Hacıllı']]));
test('birleştir bozuk atlanır', () => esit(Hesap.bolgeleriBirlestir([{ad:'A'},{ad:'B'}], [{}, FIXTURE.coklu[2]]).map(s => s.adlar), [['B']]));

satirlar.push('SONUC: ' + gecen + ' gecti, ' + kalan + ' kaldi');
document.getElementById('sonuc').textContent = satirlar.join('\n');
