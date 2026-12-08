# Levanta las APIs de Voltio (3000) y Biblioteca (3001), cada una en su ventana.
# Los APK tienen grabada la IP de abajo: si el PC recibe otra, hay que recompilarlos.
$ipDeLosApk = '10.40.79.87'

$ipsActuales = (Get-NetIPAddress -AddressFamily IPv4).IPAddress
if ($ipsActuales -notcontains $ipDeLosApk) {
    Write-Warning "El PC ya no tiene la IP $ipDeLosApk. Los APK no podran conectarse sin recompilar."
    Write-Warning "IPs actuales: $($ipsActuales -join ', ')"
}

$apis = @(
    @{ Carpeta = 'tarea2_3_compras\api'; Puerto = 3000 },
    @{ Carpeta = 'tarea2_2_biblioteca\api'; Puerto = 3001 }
)

foreach ($api in $apis) {
    $ruta = Join-Path $PSScriptRoot $api.Carpeta
    $comando = "`$env:PORT = '$($api.Puerto)'; npm start"
    Start-Process powershell -WorkingDirectory $ruta -ArgumentList '-NoExit', '-Command', $comando
}
