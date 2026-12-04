# Cifra los CSV del tablero para que solo se puedan leer con la contraseña.
# Uso:  powershell -File herramientas\cifrar.ps1 -Origen C:\ruta\a\los\csv -Destino datos
# Pide la contraseña sin mostrarla. Formato de cada .enc: sal (16 bytes) + iv (16) + AES-256-CBC(PKCS7).
# Clave: PBKDF2-SHA256, 250.000 iteraciones (igual que en index.html).
param(
  [Parameter(Mandatory = $true)][string]$Origen,
  [string]$Destino = (Join-Path $PSScriptRoot '..\datos'),
  [string]$Clave
)
if (-not $Clave) {
  $s = Read-Host 'Contraseña' -AsSecureString
  $Clave = [Runtime.InteropServices.Marshal]::PtrToStringUni([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
}
$Iter = 250000
New-Item -ItemType Directory -Force $Destino | Out-Null
foreach ($n in 'diario', 'geocercas_camion', 'estado_equipos') {
  $plano = [IO.File]::ReadAllBytes((Join-Path $Origen "$n.csv"))
  $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $sal = New-Object byte[] 16; $rng.GetBytes($sal)
  $iv = New-Object byte[] 16; $rng.GetBytes($iv)
  $kdf = New-Object Security.Cryptography.Rfc2898DeriveBytes($Clave, $sal, $Iter, [Security.Cryptography.HashAlgorithmName]::SHA256)
  $aes = [Security.Cryptography.Aes]::Create()
  $aes.KeySize = 256; $aes.Mode = 'CBC'; $aes.Padding = 'PKCS7'
  $aes.Key = $kdf.GetBytes(32); $aes.IV = $iv
  $cif = $aes.CreateEncryptor().TransformFinalBlock($plano, 0, $plano.Length)
  [IO.File]::WriteAllBytes((Join-Path $Destino "$n.enc"), [byte[]]($sal + $iv + $cif))
  Write-Host "$n.enc listo ($($cif.Length) bytes)"
}
