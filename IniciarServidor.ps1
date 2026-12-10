param(
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework

function Show-KfcError {
    param([string]$Message)
    [System.Windows.MessageBox]::Show($Message, 'Servidor KFC - Error', 'OK', 'Error') | Out-Null
}

try {
    $projectRoot = $PSScriptRoot
    $stateDir = Join-Path $PSScriptRoot 'estado'
    $logDir = Join-Path $stateDir 'logs'
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $pidFile = Join-Path $stateDir 'servidores.json'
    $urlsFile = Join-Path $stateDir 'urls_acceso_red.txt'

    # Si los puertos ya estan siendo usados por una instancia previa de este proyecto, reiniciar limpio
    $stopScript = Join-Path $PSScriptRoot 'DetenerServidor.ps1'
    if (Test-Path -LiteralPath $stopScript) {
        & $stopScript -Silent
        Start-Sleep -Milliseconds 500
    }

    foreach ($port in @(3001, 5173)) {
        $listener = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($listener) {
            $owner = Get-CimInstance Win32_Process -Filter "ProcessId = $([int]$listener.OwningProcess)" -ErrorAction SilentlyContinue
            $ownerName = if ($owner) { "$($owner.Name) (PID $($listener.OwningProcess))" } else { "PID $($listener.OwningProcess)" }
            Show-KfcError "El puerto $port esta ocupado por otro programa ($ownerName). Cierralo e intentalo de nuevo."
            exit 1
        }
    }

    $nodeCmd = Get-Command node.exe -ErrorAction SilentlyContinue
    if (-not $nodeCmd) {
        Show-KfcError 'No se encontro node.exe en el sistema. Instala Node.js e intentalo de nuevo.'
        exit 1
    }
    $node = $nodeCmd.Source

    $backendDir = Join-Path $projectRoot 'backend'
    $frontendDir = Join-Path $projectRoot 'frontend'
    $backendOut = Join-Path $logDir 'backend.log'
    $backendErr = Join-Path $logDir 'backend-error.log'
    $frontendOut = Join-Path $logDir 'frontend.log'
    $frontendErr = Join-Path $logDir 'frontend-error.log'

    $backend = Start-Process -FilePath $node -ArgumentList 'src/server.js' -WorkingDirectory $backendDir -WindowStyle Hidden -PassThru -RedirectStandardOutput $backendOut -RedirectStandardError $backendErr
    $frontend = Start-Process -FilePath $node -ArgumentList 'node_modules/vite/bin/vite.js --port 5173 --host 0.0.0.0' -WorkingDirectory $frontendDir -WindowStyle Hidden -PassThru -RedirectStandardOutput $frontendOut -RedirectStandardError $frontendErr

    @{
        backendPid  = $backend.Id
        frontendPid = $frontend.Id
        startedAt   = (Get-Date).ToString('s')
    } | ConvertTo-Json | Set-Content -LiteralPath $pidFile -Encoding UTF8

    # Esperar hasta 10s a que ambos respondan HTTP
    $readyBack = $false
    $readyFront = $false
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 500
        if (-not $readyBack) {
            try {
                $r1 = Invoke-WebRequest -Uri 'http://127.0.0.1:3001/api/health' -UseBasicParsing -TimeoutSec 2
                if ($r1.StatusCode -eq 200) { $readyBack = $true }
            } catch { }
        }
        if (-not $readyFront) {
            try {
                $r2 = Invoke-WebRequest -Uri 'http://127.0.0.1:5173/' -UseBasicParsing -TimeoutSec 2
                if ($r2.StatusCode -eq 200) { $readyFront = $true }
            } catch { }
        }
        if ($readyBack -and $readyFront) { break }
    }

    if (-not ($readyBack -and $readyFront)) {
        $errDetail = ''
        if ((Test-Path $backendErr) -and ((Get-Item $backendErr).Length -gt 0)) {
            $errDetail += "`n[Backend]: " + ((Get-Content $backendErr -Raw).Trim())
        }
        if ((Test-Path $frontendErr) -and ((Get-Item $frontendErr).Length -gt 0)) {
            $errDetail += "`n[Frontend]: " + ((Get-Content $frontendErr -Raw).Trim())
        }
        Show-KfcError "El servidor tardo en responder (Backend=$readyBack, Frontend=$readyFront).$errDetail"
        exit 1
    }

    # Guardar URLs de acceso en red para otras PCs
    $lanIps = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object {
            $_.IPAddress -notlike '127.*' -and
            $_.IPAddress -notlike '169.254*' -and
            $_.InterfaceAlias -notlike '*VMnet*' -and
            $_.InterfaceAlias -notlike '*vEthernet*' -and
            $_.InterfaceAlias -notlike '*Cloudflare*'
        } |
        Select-Object InterfaceAlias, IPAddress

    $lines = @('URLs del Kiosco KFC (esta PC y red local):', 'Local: http://localhost:5173')
    foreach ($ip in $lanIps) {
        $lines += "$($ip.InterfaceAlias): http://$($ip.IPAddress):5173"
    }
    $lines | Set-Content -LiteralPath $urlsFile -Encoding UTF8

    if (-not $NoBrowser) {
        Start-Process 'http://localhost:5173'
    }
} catch {
    Show-KfcError "No se pudo iniciar el Servidor KFC:`n$($_.Exception.Message)"
    exit 1
}
