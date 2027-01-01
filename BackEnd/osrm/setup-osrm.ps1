$ErrorActionPreference = 'Stop'

$osrmDirectory = $PSScriptRoot
$dataDirectory = Join-Path $osrmDirectory 'data'
$pbfPath = Join-Path $dataDirectory 'java-latest.osm.pbf'
$partialPbfPath = "$pbfPath.partial"
$pbfUrl = 'https://download.geofabrik.de/asia/indonesia/java-latest.osm.pbf'

New-Item -ItemType Directory -Path $dataDirectory -Force | Out-Null

if (-not (Test-Path -LiteralPath $pbfPath)) {
  Write-Host 'Mengunduh data OSM Pulau Jawa (sekitar 858 MB)...'
  & curl.exe --fail --location --retry 3 --output $partialPbfPath $pbfUrl
  if ($LASTEXITCODE -ne 0) {
    Remove-Item -LiteralPath $partialPbfPath -Force -ErrorAction SilentlyContinue
    throw 'Unduhan PBF gagal.'
  }
  $download = Get-Item -LiteralPath $partialPbfPath
  if ($download.Length -lt 100MB) {
    Remove-Item -LiteralPath $partialPbfPath -Force
    throw 'Berkas PBF terlalu kecil; unduhan kemungkinan tidak lengkap.'
  }
  Move-Item -LiteralPath $partialPbfPath -Destination $pbfPath -Force
}

Write-Host 'Membangun graph rute OSRM dengan pipeline MLD...'
Push-Location $osrmDirectory
try {
  & docker compose -f docker-compose.yml --profile prepare run --rm osrm-prepare
  if ($LASTEXITCODE -ne 0) { throw 'Persiapan graph OSRM gagal.' }

  Write-Host 'Menjalankan server OSRM lokal pada 127.0.0.1:5000...'
  & docker compose -f docker-compose.yml up -d osrm
  if ($LASTEXITCODE -ne 0) { throw 'Server OSRM gagal dijalankan.' }
}
finally {
  Pop-Location
}

Write-Host 'OSRM aktif. Endpoint: http://127.0.0.1:5000'
Write-Host 'Tambahkan MAP_PROVIDER=osrm dan MAP_ROUTING_BASE_URL=http://127.0.0.1:5000 ke BackEnd/.env.'
