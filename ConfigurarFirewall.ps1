$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework

try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        [System.Windows.MessageBox]::Show(
            'Debes aceptar el aviso de Administrador (Control de Cuentas de Usuario) para abrir los puertos en el Firewall de Windows.',
            'Servidor KFC - Permisos requeridos',
            'OK',
            'Warning'
        ) | Out-Null
        exit 1
    }

    $portRuleName = 'KFC Kiosco acceso red local'
    $nodeRuleName = 'KFC Kiosco Node.js Red Local'
    $remoteSubnets = @('LocalSubnet', '192.168.0.0/16', '10.0.0.0/8', '172.16.0.0/12')

    # 1. Regla por puertos TCP 5173 (Frontend Vite) y 3001 (Backend Express) para cualquier perfil (Publico/Privado/Dominio)
    Remove-NetFirewallRule -DisplayName $portRuleName -ErrorAction SilentlyContinue
    New-NetFirewallRule -DisplayName $portRuleName `
        -Direction Inbound `
        -Action Allow `
        -Protocol TCP `
        -LocalPort @('5173', '3001') `
        -LocalAddress Any `
        -RemoteAddress $remoteSubnets `
        -Profile Any `
        -Enabled True | Out-Null

    # 2. Regla por ejecutable node.exe en perfil Any (Publico y Privado, incluyendo Wi-Fi y ZeroTier)
    $nodePath = (Get-Command node.exe -ErrorAction SilentlyContinue).Source
    if ($nodePath) {
        Remove-NetFirewallRule -DisplayName $nodeRuleName -ErrorAction SilentlyContinue
        New-NetFirewallRule -DisplayName $nodeRuleName `
            -Direction Inbound `
            -Action Allow `
            -Program $nodePath `
            -LocalAddress Any `
            -RemoteAddress $remoteSubnets `
            -Profile Any `
            -Enabled True | Out-Null
    }

    # 3. Mostrar las URLs exactas para abrir desde la otra PC
    $lanUrls = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object {
            $_.IPAddress -notlike '127.*' -and
            $_.IPAddress -notlike '169.254*' -and
            $_.InterfaceAlias -notlike '*VMnet*' -and
            $_.InterfaceAlias -notlike '*vEthernet*' -and
            $_.InterfaceAlias -notlike '*Cloudflare*'
        } |
        ForEach-Object { "- $($_.InterfaceAlias): http://$($_.IPAddress):5173" }

    $urlListText = if ($lanUrls) { $lanUrls -join "`n" } else { '(No se detecto IP de red activa)' }
    $msg = "Listo. Firewall configurado en perfiles Publico y Privado para los puertos 5173 y 3001.`n`nAbre cualquiera de estas URLs en el navegador de la otra PC (conectada a la misma red):`n$urlListText`n`nNota: Si Cloudflare WARP esta activado y bloquea la red local Wi-Fi, pausalo un momento o usa la IP de ZeroTier."
    [System.Windows.MessageBox]::Show($msg, 'Servidor KFC - Red Local Lista', 'OK', 'Information') | Out-Null
} catch {
    [System.Windows.MessageBox]::Show(
        "Error configurando firewall:`n$($_.Exception.Message)",
        'Servidor KFC - Error',
        'OK',
        'Error'
    ) | Out-Null
    exit 1
}
