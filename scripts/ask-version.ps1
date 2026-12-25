# Ventana que pregunta el tipo de actualización. Escribe major, minor o patch;
# si se cancela no escribe nada. La usa .githooks/pre-push.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$last = $null
try {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $r = Invoke-RestMethod 'https://api.github.com/repos/oswydevops/offlineipvreleases/releases/latest' -TimeoutSec 10
  $last = [version]$r.tag_name.TrimStart('v')
} catch { }

$next = @{ patch = ''; minor = ''; major = '' }
$title = 'No se pudo consultar la última versión; se calculará al publicar.'
if ($last) {
  $title = "Última versión publicada: $last"
  $next.patch = "   ->  $($last.Major).$($last.Minor).$($last.Build + 1)"
  $next.minor = "   ->  $($last.Major).$($last.Minor + 1).0"
  $next.major = "   ->  $($last.Major + 1).0.0"
}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'FerreStock - Tipo de actualización'
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$form.ClientSize = New-Object System.Drawing.Size(500, 310)
$form.FormBorderStyle = 'FixedDialog'
$form.StartPosition = 'CenterScreen'
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.TopMost = $true

$label = New-Object System.Windows.Forms.Label
$label.Text = "$title`r`n¿Qué tipo de actualización vas a subir?"
$label.SetBounds(16, 12, 468, 44)
$form.Controls.Add($label)

$options = @(
  @('patch', 'Corrección de errores'),
  @('minor', 'Nuevas funcionalidades'),
  @('major', 'Incompatibilidad o rediseño de arquitectura')
)
$y = 64
foreach ($o in $options) {
  $b = New-Object System.Windows.Forms.Button
  $b.Text = $o[1] + $next[$o[0]]
  $b.Tag = $o[0]
  $b.TextAlign = 'MiddleLeft'
  $b.SetBounds(16, $y, 468, 52)
  $b.Add_Click({ $form.Tag = $this.Tag; $form.Close() })
  $form.Controls.Add($b)
  $y += 60
}

$cancel = New-Object System.Windows.Forms.Button
$cancel.Text = 'Cancelar push'
$cancel.SetBounds(354, 258, 130, 36)
$cancel.Add_Click({ $form.Close() })
$form.Controls.Add($cancel)
$form.CancelButton = $cancel

$form.Add_Shown({ $form.Activate() })
[void]$form.ShowDialog()
if ($form.Tag) { Write-Output $form.Tag }
