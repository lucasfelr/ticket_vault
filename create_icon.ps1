Add-Type -AssemblyName 'System.Drawing'
$bitmap = New-Object System.Drawing.Bitmap(1024, 1024)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)

# Cores
$darkBg = [System.Drawing.Color]::FromArgb(26, 26, 46)
$pink = [System.Drawing.Color]::FromArgb(233, 69, 96)
$cyan = [System.Drawing.Color]::FromArgb(0, 212, 255)
$darkCard = [System.Drawing.Color]::FromArgb(22, 33, 62)

# Fundo
$graphics.Clear($darkBg)

# Pincéis e canetas
$pinkPen = New-Object System.Drawing.Pen($pink, 12)
$cyanPen = New-Object System.Drawing.Pen($cyan, 8)
$darkBrush = New-Object System.Drawing.SolidBrush($darkCard)
$pinkBrush = New-Object System.Drawing.SolidBrush($pink)
$cyanBrush = New-Object System.Drawing.SolidBrush($cyan)
$fontLarge = New-Object System.Drawing.Font('Arial', 80, [System.Drawing.FontStyle]::Bold)
$fontSmall = New-Object System.Drawing.Font('Arial', 40)

# Desenhar ingresso/ticket (retângulo principal)
$graphics.DrawRectangle($pinkPen, 100, 150, 824, 724)
$graphics.FillRectangle($darkBrush, 115, 165, 794, 694)

# Linha pontilhada no meio (rasgar)
$dashPen = New-Object System.Drawing.Pen($cyan, 6)
$dashPen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$graphics.DrawLine($dashPen, 150, 512, 874, 512)

# Círculos decorativos na parte superior
for ($i = 0; $i -lt 5; $i++) {
    $x = 250 + ($i * 130)
    $graphics.FillEllipse($pinkBrush, $x - 25, 220, 50, 50)
}

# Texto "TICKET"
$font = New-Object System.Drawing.Font('Arial', 72, [System.Drawing.FontStyle]::Bold)
$stringFormat = New-Object System.Drawing.StringFormat
$stringFormat.Alignment = [System.Drawing.StringAlignment]::Center
$graphics.DrawString('TICKET', $font, $cyanBrush, 512, 350, $stringFormat)

# Nota musical
$font2 = New-Object System.Drawing.Font('Arial', 100)
$graphics.DrawString('♪', $font2, $pinkBrush, 512, 480, $stringFormat)

# Linhas decorativas laterais
for ($i = 0; $i -lt 6; $i++) {
    $y = 250 + ($i * 100)
    $graphics.DrawLine($cyanPen, 150, $y, 210, $y)
    $graphics.DrawLine($cyanPen, 814, $y, 874, $y)
}

# Salvar PNG
$bitmap.Save('assets/icon/icon.png', [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bitmap.Dispose()
Write-Host 'Ícone melhorado criado!'
