# Güvenlik Politikası

Şile Mekan Rehberi, GitHub Pages üzerinde yayınlanan statik bir sitedir (HTML, CSS ve kütüphanesiz düz JavaScript). Sitede form, kullanıcı girişi, çerez, veritabanı veya sunucu tarafı kod yoktur; ziyaretçilerden hiçbir kişisel veri toplanmaz.

JavaScript yalnızca şunları yapar: ana sayfada arama ve sıralama, İETT planından sıradaki otobüs saatini hesaplama ve hava durumunu [Open-Meteo](https://open-meteo.com/)'dan çekme. Tarayıcı başka hiçbir yere istek göndermez. `sessionStorage`'a yalnızca 15 dakikalık hava önbelleği yazılır. Dış kaynaktan gelen veri sayfaya `innerHTML` ile değil, düz metin olarak yazılır.

## Desteklenen sürüm

Yalnızca `master` dalındaki ve GitHub Pages'te yayında olan güncel sürüm desteklenir. Eski commit'ler için düzeltme yayınlanmaz.

## Kapsam

Kapsamda olanlar:

- Bu depodaki HTML, CSS ve JavaScript dosyaları (`index.html`, `mekanlar/*.html`, `css/style.css`, `js/*.js`)
- Sayfaların başka sitelere verdiği bağlantılar ve gömülü Google Haritalar çerçeveleri (ör. bozuk, ele geçirilmiş ya da zararlı bir adrese yönlenen bağlantı)
- `araclar/` klasöründeki PowerShell betikleri ve test sayfaları (siteye dahil değildir; sayfaları ve verileri yerelde üretmek ve denemek için kullanılır)
- Depoya yanlışlıkla eklenmiş gizli bilgi (anahtar, parola, kişisel veri vb.)

Kapsam dışında olanlar:

- GitHub Pages, Google Haritalar, İBB/İETT açık veri, OSRM ve Open-Meteo gibi üçüncü taraf hizmetlerin kendi açıkları: bunları ilgili hizmet sağlayıcıya bildirin.
- Statik bir sitede etkisi olmayan bulgular (ör. yalnızca tarayıcı başlıklarının eksikliği; GitHub Pages bu başlıkların ayarlanmasına izin vermez).
- Hizmet engelleme (DoS) denemeleri ve otomatik tarama çıktıları.

## Açık bildirme

Lütfen güvenlik açıklarını **herkese açık bir issue ile bildirmeyin.**

Bunun yerine GitHub'ın gizli bildirim özelliğini kullanın: depo sayfasında **Security → Report a vulnerability** adımlarını izleyin.

Bildiriminizde şunlar olursa işimiz kolaylaşır:

- Etkilenen dosya ya da sayfa adresi
- Sorunun kısa açıklaması ve olası etkisi
- Sorunu yeniden oluşturma adımları

## Yanıt süreci

Bu proje bir üniversite ders projesidir ve gönüllü olarak sürdürülür; bu nedenle kesin süre taahhüt edilmez. Hedef, bildirimi bir hafta içinde yanıtlamak ve doğrulanan sorunları makul sürede düzeltmektir. Düzeltme yayınlandıktan sonra, isterseniz katkınız belirtilir.

## Veri ve içerik hataları

Yanlış adres, telefon, puan veya ulaşım bilgisi gibi içerik hataları güvenlik açığı değildir; bunları normal bir issue ile bildirebilirsiniz. Verilerin kaynakları `DOGRULAMA.md` dosyasında listelenmiştir.

Bir sayfada size ait kişisel bilginin (ör. Google yorumundan alınan bir alıntı) kaldırılmasını istiyorsanız da gizli bildirim kanalını kullanabilirsiniz.
