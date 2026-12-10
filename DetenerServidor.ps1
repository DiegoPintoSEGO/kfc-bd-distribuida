param(
    [switch]$Silent
)

$ErrorActionPreference = 'SilentlyContinue'
$projectRoot = $PSScriptRoot
$pidFile = Join-Path $PSScriptRoot 'estado\servidores.json'

function Stop-KfcNodeProcess {
    param([int]$TargetPid)
    if ($TargetPid -le 0) { return $false }
    $proc = Get-CimInstance Win32_Process -Filter "ProcessId = $TargetPid" -ErrorAction SilentlyContinue
    if (-not $proc) { return $false }
    if ($proc.Name -eq 'node.exe' -and ($proc.CommandLine -match 'server\.js|vite\.js|npm-cli\.js')) {
        # Detener hijos (ej. pyodbc_bridge.py o esbuild) y el proceso node
        $children = Get-CimInstance Win32_Process -Filter "ParentProcessId = $TargetPid" -ErrorAction SilentlyContinue
        foreach ($c in $children) {
            Stop-Process -Id ([int]$c.ProcessId) -Force -ErrorAction SilentlyContinue
        }
        Stop-Process -Id $TargetPid -Force -ErrorAction SilentlyContinue
        return $true
    }
    return $false
}

$stoppedAny = $false

# 1. Detener PIDs guardados en estado\servidores.json
if (Test-Path -LiteralPath $pidFile) {
    try {
        $pids = Get-Content -LiteralPath $pidFile -Raw | ConvertFrom-Json
        foreach ($pId in @($pids.backendPid, $pids.frontendPid)) {
            if ($pId -and (Stop-KfcNodeProcess -TargetPid ([int]$pId))) {
                $stoppedAny = $true
            }
        }
    } catch { }
    Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
}

# 2. Detener cualquier listener huerfano de este proyecto en puertos 3001 y 5173
foreach ($port in @(3001, 5173)) {
    $listeners = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
    foreach ($l in $listeners) {
        if (Stop-KfcNodeProcess -TargetPid ([int]$l.OwningProcess)) {
            $stoppedAny = $true
        }
    }
}

# 3. Limpiar wrappers npm/vite huerfanos de Parcial 2
$extraNodes = Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -match [regex]::Escape($projectRoot) -and $_.CommandLine -match 'server\.js|vite\.js' }
foreach ($n in $extraNodes) {
    if (Stop-KfcNodeProcess -TargetPid ([int]$n.ProcessId)) {
        $stoppedAny = $true
    }
}

if (-not $Silent) {
    Add-Type -AssemblyName PresentationFramework
    $msg = if ($stoppedAny) {
        'Servidor KFC detenido correctamente (puertos 3001 y 5173 libres).'
    } else {
        'No habia servidores KFC activos en los puertos 3001 o 5173.'
    }
    [System.Windows.MessageBox]::Show($msg, 'Servidor KFC') | Out-Null
}
