# I18n.ps1 - Traducción de la interfaz de Eureka_CloudSpeed (mismo sistema que Eureka_Utils).
# Las traducciones están en Lang\*.tsv (se leen todos): una fila por texto (columna "es" = texto original tal
# como aparece en la interfaz) y una columna por idioma, separadas por "|". "\n" es un salto de línea. Si falta
# una traducción se muestra el texto en español (y en valenciano, primero el catalán).

$script:Languages = @(
    [pscustomobject]@{ Code = 'es';          Name = 'Español';   Culture = 'es-ES' }
    [pscustomobject]@{ Code = 'en';          Name = 'English';   Culture = 'en-US' }
    [pscustomobject]@{ Code = 'eu';          Name = 'Euskara';   Culture = 'eu-ES' }
    [pscustomobject]@{ Code = 'ca';          Name = 'Català';    Culture = 'ca-ES' }
    [pscustomobject]@{ Code = 'ca-valencia'; Name = 'Valencià';  Culture = 'ca-ES-valencia' }
    [pscustomobject]@{ Code = 'gl';          Name = 'Galego';    Culture = 'gl-ES' }
    [pscustomobject]@{ Code = 'fr';          Name = 'Français';  Culture = 'fr-FR' }
    [pscustomobject]@{ Code = 'pt';          Name = 'Português'; Culture = 'pt-PT' }
)

$script:I18n = @{ Lang = 'es'; Tables = @{}; Records = (New-Object System.Collections.ArrayList); Combos = (New-Object System.Collections.ArrayList) }

function Import-CsTranslations {
    param([Parameter(Mandatory)][string]$Root)
    foreach ($file in @(Get-ChildItem (Join-Path $Root 'Lang') -Filter '*.tsv' -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $lines = [IO.File]::ReadAllLines($file.FullName, [Text.Encoding]::UTF8)
        if (-not $lines.Count) { continue }
        $header = @($lines[0].Split('|') | ForEach-Object { $_.Trim() })
        for ($j = 1; $j -lt $header.Count; $j++) {
            if (-not $script:I18n.Tables.ContainsKey($header[$j])) { $script:I18n.Tables[$header[$j]] = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal) }
        }
        for ($i = 1; $i -lt $lines.Count; $i++) {
            $l = $lines[$i]
            if (-not $l.Trim() -or $l.StartsWith('#')) { continue }
            $cols = $l.Split('|')
            $es = $cols[0].Trim().Replace('\n', "`n")
            for ($j = 1; $j -lt [math]::Min($cols.Count, $header.Count); $j++) {
                $v = $cols[$j].Trim().Replace('\n', "`n")
                if ($v) { $script:I18n.Tables[$header[$j]][$es] = $v }
            }
        }
    }
}

function Get-CsDefaultLanguage {
    $ui = (Get-UICulture).Name
    if ($ui -eq 'ca-ES-valencia') { return 'ca-valencia' }
    $two = $ui.Split('-')[0]
    if (@($script:Languages | Where-Object { $_.Code -eq $two }).Count) { return $two }
    return 'es'
}

function T([string]$Text) {
    <# Traduce un texto de la interfaz al idioma actual. #>
    return [CloudSpeed.Loc]::T($Text)
}

function TF([string]$Text) {
    <# Traduce un texto con huecos ({0}, {1}…) y los rellena con el resto de argumentos. #>
    # Sin el envoltorio de PowerShell, para que los números usen el formato del idioma
    $v = New-Object object[] $args.Count
    for ($i = 0; $i -lt $v.Length; $i++) { if ($null -ne $args[$i]) { $v[$i] = $args[$i].PSObject.BaseObject } }
    return [CloudSpeed.Loc]::F($Text, $v)
}

function Select-CsLanguageTable([string]$Code) {
    <# Activa la tabla de un idioma (español si no existe) y devuelve el idioma elegido. #>
    $lang = $script:Languages | Where-Object { $_.Code -eq $Code } | Select-Object -First 1
    if (-not $lang) { $lang = $script:Languages[0] }
    $script:I18n.Lang = $lang.Code
    $second = $null
    if ($lang.Code -eq 'ca-valencia') { $second = $script:I18n.Tables['ca'] }
    [CloudSpeed.Loc]::Set($script:I18n.Tables[$lang.Code], $second, $lang.Culture)
    return $lang
}

function Add-CsI18nRecord($Obj, [string]$Prop) {
    $v = $Obj.$Prop
    if ($v -is [string] -and $v.Trim()) { [void]$script:I18n.Records.Add(@{ O = $Obj; P = $Prop; Es = $v; Last = $v }) }
}

function Register-CsI18nTree($Node) {
    <# Recorre el árbol lógico y guarda los textos originales de la interfaz. #>
    if (-not ($Node -is [System.Windows.DependencyObject])) { return }
    if ($Node -is [System.Windows.FrameworkElement]) { Add-CsI18nRecord $Node 'ToolTip' }
    if ($Node -is [System.Windows.Controls.TextBlock]) {
        if ($Node.Inlines.Count -le 1) { Add-CsI18nRecord $Node 'Text' }
        else { foreach ($i in $Node.Inlines) { if ($i -is [System.Windows.Documents.Run]) { Add-CsI18nRecord $i 'Text' } } }
        return
    }
    if ($Node -is [System.Windows.Controls.HeaderedContentControl]) { Add-CsI18nRecord $Node 'Header'; Add-CsI18nRecord $Node 'Content' }
    elseif ($Node -is [System.Windows.Controls.ContentControl]) { Add-CsI18nRecord $Node 'Content' }
    if ($Node -is [System.Windows.Controls.DataGrid]) { foreach ($c in $Node.Columns) { Add-CsI18nRecord $c 'Header' } }
    if ($Node -is [System.Windows.Controls.ComboBox]) { [void]$script:I18n.Combos.Add($Node) }
    foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($Node)) { Register-CsI18nTree $child }
}

function Update-CsI18nTree {
    <# Aplica el idioma actual a los textos registrados que el programa no ha cambiado. #>
    foreach ($r in $script:I18n.Records) {
        $cur = [string]$r.O.($r.P)
        if ($cur -ceq [string]$r.Last) {
            $n = T $r.Es
            if ($n -cne $cur) { $r.O.($r.P) = $n }
            $r.Last = $n
        }
    }
}

function Update-CsI18nCombos {
    <# Un desplegable no vuelve a pintar su elemento elegido al cambiar el texto: se elige de nuevo. #>
    foreach ($c in $script:I18n.Combos) {
        $i = $c.SelectedIndex
        if ($c.SelectedItem -is [System.Windows.Controls.ComboBoxItem]) { $c.SelectedIndex = -1; $c.SelectedIndex = $i }
    }
}
