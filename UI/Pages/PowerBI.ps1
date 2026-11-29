# PowerBI.ps1 - Detección de Power BI Desktop e instalación opcional en segundo plano con winget.
# Nunca se instala nada sin que el usuario lo acepte en un aviso que indica origen, tamaño y duración.
# Identificadores fijos: Power BI Desktop de Microsoft Store y, si no está disponible, el instalador oficial.

$script:Winget = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe'

function Test-CsPowerBI {
    <# $true si Power BI Desktop está instalado (Microsoft Store o instalador). #>
    foreach ($d in $env:ProgramW6432, $env:ProgramFiles, ${env:ProgramFiles(x86)}) {
        if ($d -and (Test-Path -LiteralPath (Join-Path $d 'Microsoft Power BI Desktop\bin\PBIDesktop.exe'))) { return $true }
    }
    try { if (Get-AppxPackage -Name 'Microsoft.MicrosoftPowerBIDesktop' -ErrorAction Stop) { return $true } } catch { }
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    return [bool](Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like 'Microsoft Power*BI Desktop*' } | Select-Object -First 1)
}

# Tamaño real del instalador (URL oficial que da winget) y velocidad de una muestra de 12 MB que se descarta
$script:PbiEstimateJob = {
    param([string]$Winget)
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $size = 900MB; $mbps = 0.0
    try {
        $out = (& $Winget show --id Microsoft.PowerBI --exact --source winget --disable-interactivity 2>$null) -join "`n"
        $url = [regex]::Match($out, 'https://download\.microsoft\.com/\S+\.exe').Value
        if ($url) {
            $rq = [Net.HttpWebRequest]::Create($url); $rq.Timeout = 10000; $rq.ReadWriteTimeout = 10000; $rq.AddRange(0, 12MB - 1)
            $rs = $rq.GetResponse()
            try {
                $m = [regex]::Match([string]$rs.Headers['Content-Range'], '/(\d+)$'); if ($m.Success) { $size = [long]$m.Groups[1].Value }
                $s = $rs.GetResponseStream(); $buf = New-Object byte[] 65536; $total = 0L; $sw = [Diagnostics.Stopwatch]::StartNew()
                while ($total -lt 12MB -and $sw.Elapsed.TotalSeconds -lt 6 -and ($n = $s.Read($buf, 0, $buf.Length)) -gt 0) { $total += $n }
                if ($sw.Elapsed.TotalSeconds -gt 0.05) { $mbps = $total * 8 / 1e6 / $sw.Elapsed.TotalSeconds }
            }
            finally { $rs.Close() }
        }
    }
    catch { }
    # Descarga (con margen: la muestra es corta) más unos 3 minutos de instalación; sin medida, 10 minutos
    $min = $(if ($mbps -gt 0) { [math]::Ceiling($size * 8 / 1e6 / [math]::Min(400, $mbps) / 60 * 1.3 + 3) } else { 10 })
    [pscustomobject]@{ SizeMB = [math]::Round($size / 1MB); Minutes = [int]$min }
}

$script:PbiInstallJob = {
    param([string]$Winget)
    function Invoke-Winget([string]$Arguments) {
        $i = New-Object Diagnostics.ProcessStartInfo $Winget, $Arguments
        $i.UseShellExecute = $false; $i.CreateNoWindow = $true
        $p = [Diagnostics.Process]::Start($i); $p.WaitForExit(); return $p.ExitCode
    }
    $common = '--exact --silent --accept-package-agreements --accept-source-agreements --disable-interactivity'
    $code = Invoke-Winget "install --id 9NTXR16HNW1T --source msstore $common"
    if ($code -ne 0) { $code = Invoke-Winget "install --id Microsoft.PowerBI --source winget $common" }
    $code
}

function Request-CsPowerBI([int]$Rows, [string]$Workbook, [string]$Folder) {
    <# Power BI Desktop no está instalado: calcula la duración y ofrece descargarlo e instalarlo. #>
    if ($script:Pbi -and $script:Pbi.Running) { Show-CsMessage 'La instalación de Power BI Desktop ya está en curso.'; return }
    $script:Pbi = @{ Running = $false; Rows = $Rows; Folder = $Folder; LastText = '' }
    if (-not (Test-Path -LiteralPath $script:Winget)) {
        $t = T "Los datos para Power BI están listos, pero Power BI Desktop no está instalado en este equipo y Windows no tiene winget para instalarlo.`n`n¿Abrir la página oficial de descarga de Microsoft?"
        if (Confirm-CsAction $t) { Start-Process 'https://www.microsoft.com/download/details.aspx?id=58494' }
        return
    }
    $script:Ui.BtnPowerBI.IsEnabled = $false
    [void](Start-CsJob -Status 'Power BI Desktop no está instalado: calculando el tamaño y la duración de la descarga…' -Arguments @($script:Winget) -Script $script:PbiEstimateJob -OnDone {
            param($res, $err)
            $script:Ui.BtnPowerBI.IsEnabled = $true
            $e = @($res | Where-Object { $_.Minutes })[0]
            if (-not $e) { $e = [pscustomobject]@{ SizeMB = 900; Minutes = 10 } }
            $t = TF "Los datos para Power BI están listos ({0} mediciones), pero Power BI Desktop no está instalado en este equipo.`n`n¿Descargarlo e instalarlo ahora?`n`n• Es gratuito y se obtiene de Microsoft (Microsoft Store; si no está disponible, el instalador oficial).`n• Descarga aproximada: {1} MB. Estará disponible en unos {2} minutos con tu conexión.`n• Se hace en segundo plano, sin ventanas: puedes seguir usando Eureka_CloudSpeed y te avisará al terminar.`n• Si hace falta el instalador oficial, Windows pedirá permiso de administrador.`n• Al continuar aceptas la licencia de Microsoft (https://powerbi.microsoft.com/desktop-eula/) y las condiciones de Microsoft Store." $script:Pbi.Rows $e.SizeMB $e.Minutes
            if (Confirm-CsAction $t) { Start-CsPowerBIInstall $e.Minutes }
            else { Set-CsStatus 'Power BI Desktop no se ha instalado. Los datos exportados siguen en la carpeta PowerBI.' }
        })
}

function Start-CsPowerBIInstall([int]$Minutes) {
    $script:Pbi.Running = $true; $script:Pbi.Start = Get-Date; $script:Pbi.Minutes = $Minutes
    [void](Start-CsJob -Arguments @($script:Winget) -Script $script:PbiInstallJob -OnDone {
            param($res, $err)
            $script:Pbi.Running = $false
            $code = @($res)[-1]
            if (Test-CsPowerBI) {
                Set-CsStatus 'Power BI Desktop instalado.'
                if (Confirm-CsAction (T "Power BI Desktop se ha instalado correctamente.`n`n¿Abrir ahora los datos exportados?`nMarca las tablas Mediciones, Regiones y Sesiones y pulsa Cargar.")) { Invoke-Item (Join-Path $script:Pbi.Folder 'Abrir_en_Power_BI.pbids') }
                return
            }
            Set-CsStatus 'No se pudo instalar Power BI Desktop.'
            $t = TF "No se pudo instalar Power BI Desktop (código {0}). Puede que la instalación se haya cancelado o que tu organización la bloquee.`n`n¿Abrir la página oficial de descarga de Microsoft?" $(if ($err) { $err } else { $code })
            if (Confirm-CsAction $t) { Start-Process 'https://www.microsoft.com/download/details.aspx?id=58494' }
        })
    Invoke-CsPowerBITick
}

function Confirm-CsAction([string]$Text) {
    return [System.Windows.MessageBox]::Show($script:Ui.Window, $Text, 'Eureka_CloudSpeed', 'YesNo', 'Question') -eq 'Yes'
}

# Avance en la barra inferior: se llama en cada ciclo del temporizador
function Invoke-CsPowerBITick {
    if (-not $script:Pbi -or -not $script:Pbi.Running -or $script:G.Running) { return }
    $min = [int][math]::Floor(((Get-Date) - $script:Pbi.Start).TotalMinutes)
    $txt = TF 'Instalando Power BI Desktop en segundo plano: {0} min de unos {1}. Puedes seguir usando la aplicación.' $min $script:Pbi.Minutes
    if ($txt -ne $script:Pbi.LastText) { $script:Pbi.LastText = $txt; Set-CsStatus $txt }
}
