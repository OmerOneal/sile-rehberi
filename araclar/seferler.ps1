# İETT planlı sefer saatlerini (139, 139A, 139T) İBB açık veri servisinden çekip
# veri\seferler.csv'ye yazar. Saatler hattın ilk durağından kalkış saatidir.
# yon: G = Şile yönü (gidiş), D = Şile'den dönüş. gun: I = hafta içi, C = Cumartesi, P = Pazar.
# Kullanım:  powershell -ExecutionPolicy Bypass -File araclar\seferler.ps1
# Not: Dosya UTF-8 (BOM'lu) kaydedilmeli.
$ErrorActionPreference = 'Stop'
$u = 'https://api.ibb.gov.tr/iett/UlasimAnaVeri/PlanlananSeferSaati.asmx'
$satir = @()
foreach ($h in '139', '139A', '139T') {
  $govde = "<?xml version=`"1.0`" encoding=`"utf-8`"?><soap:Envelope xmlns:soap=`"http://schemas.xmlsoap.org/soap/envelope/`"><soap:Body><GetPlanlananSeferSaati_json xmlns=`"http://tempuri.org/`"><HatKodu>$h</HatKodu></GetPlanlananSeferSaati_json></soap:Body></soap:Envelope>"
  $r = Invoke-WebRequest -Uri $u -Method Post -Body ([Text.Encoding]::UTF8.GetBytes($govde)) -ContentType 'text/xml; charset=utf-8' -Headers @{ SOAPAction = '"http://tempuri.org/GetPlanlananSeferSaati_json"' } -UseBasicParsing
  $x = [xml][Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
  $j = $x.Envelope.Body.GetPlanlananSeferSaati_jsonResponse.GetPlanlananSeferSaati_jsonResult | ConvertFrom-Json
  foreach ($s in $j) {
    $satir += [pscustomobject]@{ hat = $s.SHATKODU; yon = $s.SYON; gun = $s.SGUNTIPI; saat = $s.DT; guzergah = $s.SGUZERAH; hatadi = $s.HATADI }
  }
  "$h : $(@($j).Count) sefer"
  Start-Sleep -Seconds 1
}
$cikti = Join-Path $PSScriptRoot 'veri\seferler.csv'
$metin = ($satir | Sort-Object hat, yon, gun, saat | ConvertTo-Csv -NoTypeInformation) -join "`r`n"
[IO.File]::WriteAllText($cikti, $metin + "`r`n", (New-Object Text.UTF8Encoding $false))
"Yazıldı: $cikti ($($satir.Count) satır)"
