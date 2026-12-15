# Rota tablosunu yeniden hesaplar (OSRM, routing.openstreetmap.de; © OpenStreetMap katkıcıları)
# Başlangıç: IŞIK ÜNİVERSİTESİ KAMPÜSÜ durağı, Şile yönü (202232)
# Çıktı: veri\rotalar.csv  (süreler tahminidir: trafik/bekleme yok)
$ErrorActionPreference = 'Stop'
$veri = Join-Path $PSScriptRoot 'veri'
$g = Get-Content -Raw -Encoding UTF8 "$veri\google.json" | ConvertFrom-Json
$iett = Import-Csv "$veri\iett.csv" -Encoding UTF8
$bas = $iett | ? { $_.kod -eq '202232' } | select -First 1
$BASLANGIC = "$($bas.lat),$($bas.lon)"
# Kampüsten sonra Şile yönündeki duraklar (139/139A: sıra 46-55, 139T: 26 ve sonrası)
$duraklar = @($iett | ? { $_.yon -eq 'G' -and $_.kod -ne '202232' -and ( ($_.hat -eq '139T' -and [int]$_.sira -ge 26) -or ($_.hat -ne '139T' -and [int]$_.sira -ge 46 -and [int]$_.sira -le 55) ) } | sort kod -Unique)
$mekanlar = @($g.PSObject.Properties.Name | ? { $_ -ne 'sile-taksi' })

function LL($s) { $a = $s.Split(','); "$($a[1]),$($a[0])" }
$kaynaklar = @($BASLANGIC) + ($duraklar | % { "$($_.lat),$($_.lon)" })
$hedefler = $mekanlar | % { "$($g.$_.lat),$($g.$_.lng)" }
$coords = (($kaynaklar + $hedefler) | % { LL $_ }) -join ';'
$si = (0..($kaynaklar.Count - 1)) -join ';'
$di = ($kaynaklar.Count..($kaynaklar.Count + $hedefler.Count - 1)) -join ';'
$ds = (1..$duraklar.Count) -join ';'
$yaya = Invoke-RestMethod "https://routing.openstreetmap.de/routed-foot/table/v1/foot/$coords`?sources=$si&destinations=$di&annotations=duration,distance" -TimeoutSec 120
$arac = Invoke-RestMethod "https://routing.openstreetmap.de/routed-car/table/v1/driving/$coords`?sources=0&destinations=$di;$ds&annotations=duration,distance" -TimeoutSec 120

$sonuc = for ($j = 0; $j -lt $mekanlar.Count; $j++) {
  $bi = 1; for ($i = 1; $i -lt $kaynaklar.Count; $i++) { if ($yaya.durations[$i][$j] -lt $yaya.durations[$bi][$j]) { $bi = $i } }
  $d = $duraklar[$bi - 1]
  [pscustomobject]@{
    mekan = $mekanlar[$j]
    araba_dk = [math]::Round($arac.durations[0][$j] / 60); araba_km = [math]::Round($arac.distances[0][$j] / 1000, 1)
    yuru_dk = [math]::Round($yaya.durations[0][$j] / 60); yuru_km = [math]::Round($yaya.distances[0][$j] / 1000, 1)
    durak = "$($d.ad)|$($d.kod)|$($d.hat)"
    otobus_dk = [math]::Round($arac.durations[0][$mekanlar.Count + $bi - 1] / 60)
    otobus_km = [math]::Round($arac.distances[0][$mekanlar.Count + $bi - 1] / 1000, 1)
    duraktan_m = [math]::Round($yaya.distances[$bi][$j] / 10) * 10; duraktan_dk = [math]::Round($yaya.durations[$bi][$j] / 60)
  }
}
$sonuc | Export-Csv -Encoding UTF8 -NoTypeInformation "$veri\rotalar.csv"
$t = $g.'sile-taksi'
$tk = Invoke-RestMethod "https://routing.openstreetmap.de/routed-car/route/v1/driving/$(LL "$($t.lat),$($t.lng)");$(LL $BASLANGIC)?overview=false"
"Taksi durağı -> başlangıç: $([math]::Round($tk.routes[0].distance/1000,1)) km, $([math]::Round($tk.routes[0].duration/60)) dk"
$sonuc | Format-Table -AutoSize | Out-String -Width 220
