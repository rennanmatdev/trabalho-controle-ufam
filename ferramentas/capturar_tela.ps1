# capturar_tela.ps1 — print da tela inteira (Windows). Reserva para quando o scope_print.m falhar.
# Uso:  powershell -ExecutionPolicy Bypass -File ferramentas\capturar_tela.ps1 -Arquivo figs\q1_tela.png
# Depois recorte/abra o PNG e confira. Escala do Windows em 100% evita print cortado.
param([string]$Arquivo = "figs\tela.png")
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
$dir = Split-Path -Parent $Arquivo
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$bmp.Save($Arquivo, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Output "OK tela: $Arquivo ($($b.Width)x$($b.Height))"
