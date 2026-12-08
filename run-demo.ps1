# Starts the whole demo. Each part opens in its own window; close the windows to stop it.
#   Emulator:    powershell -ExecutionPolicy Bypass -File run-demo.ps1
#   Real phone:  powershell -ExecutionPolicy Bypass -File run-demo.ps1 -LaptopIp 192.168.43.10
#                (phone and laptop on the same Wi-Fi or hotspot; find the IP with ipconfig)
# The database keeps running in Docker: docker compose --env-file .env -f database\docker-compose.yml stop

param([string]$LaptopIp = "")

$root = $PSScriptRoot
$sdk = "$env:LOCALAPPDATA\Android\Sdk"
$adb = "$sdk\platform-tools\adb.exe"

# The command is sent Base64-encoded, so quotes inside it reach the new window unchanged.
function Start-Window($title, $folder, $command) {
    $script = "`$Host.UI.RawUI.WindowTitle = '$title'; Set-Location '$folder'; $command"
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($script))
    Start-Process powershell -ArgumentList '-NoExit', '-EncodedCommand', $encoded
}

Write-Host "1/5  Database (Docker)..."
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    Start-Process "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe"
    Write-Host "     Waiting for Docker Desktop to start..."
    do { Start-Sleep 3; docker info *> $null } until ($LASTEXITCODE -eq 0)
}
docker compose --env-file "$root\.env" -f "$root\database\docker-compose.yml" up -d

# The demo profile sends warranty reminders every 30 seconds.
Write-Host "2/5  Fawateer backend (port 8080)..."
Start-Window "Fawateer backend - 8080" "$root\backend" '.\mvnw spring-boot:run "-Dspring-boot.run.profiles=demo"'
Write-Host "3/5  Mock POS page (port 8081) and Hub (port 8082)..."
Start-Window "Mock POS - 8081" "$root\pos" '.\mvnw spring-boot:run'
Start-Window "Hub - 8082" "$root\hub" '.\mvnw spring-boot:run'

if ($LaptopIp -ne "") {
    Write-Host "4/5  Real phone: skipping the emulator."
    Write-Host "5/5  Mobile application on the phone (USB debugging on)..."
    $run = "flutter run --dart-define=API_BASE_URL=http://${LaptopIp}:8080 --dart-define=HUB_BASE_URL=http://${LaptopIp}:8082"
    Start-Window "Fawateer app" "$root\mobile" $run
} else {
    Write-Host "4/5  Android emulator (Pixel_8)..."
    if (-not ((& $adb devices) -match 'emulator-')) {
        Start-Process "$sdk\emulator\emulator.exe" -ArgumentList '-avd', 'Pixel_8'
    }
    Write-Host "5/5  Mobile application (waits for the emulator to finish starting, then builds it)..."
    $run = "& '$adb' wait-for-device; while ((& '$adb' shell getprop sys.boot_completed) -notmatch '1') { Start-Sleep 2 }; flutter run -d emulator-5554"
    Start-Window "Fawateer app" "$root\mobile" $run
}

Write-Host "Waiting for the Mock POS page and the Hub to start (about a minute)..."
foreach ($port in 8081, 8082) {
    do {
        Start-Sleep 3
        try { Invoke-WebRequest "http://localhost:$port" -UseBasicParsing -TimeoutSec 3 | Out-Null; $up = $true }
        catch { $up = $false }
    } until ($up)
    Start-Process "http://localhost:$port"
}
Write-Host ""
Write-Host "Ready. Mock POS: http://localhost:8081   Hub: http://localhost:8082   pgAdmin: http://localhost:5050"
Write-Host "The app appears on the emulator or phone when its window says 'Flutter run key commands'."
