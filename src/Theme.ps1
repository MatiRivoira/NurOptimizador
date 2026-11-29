# ---------- Theme: sistema de diseño (estilo macOS), tema claro/oscuro, confirmación (sheet) y toasts ----------
# Se concatena entre Core.ps1 y UI.ps1. Necesita $script:XamlControls / $script:XamlLight / $script:XamlDark (los define Build.ps1).

$script:NurWindow      = $null
$script:NurPalettes    = @{}
$script:NurIsDark      = $true
$script:NurSheetFrame  = $null
$script:NurSheetResult = $false
$script:NurToastTimer  = $null
$script:ThemePrefFile  = Join-Path $script:AppDir 'theme.txt'     # solo guarda "Light" o "Dark"; el backup no se toca

$script:NurRisk = @{
    Bajo  = @{ Style = 'Nur.Badge.Low';    Icon = 0xE73E; Text = 'Riesgo bajo'  }
    Medio = @{ Style = 'Nur.Badge.Medium'; Icon = 0xE7BA; Text = 'Riesgo medio' }
    Alto  = @{ Style = 'Nur.Badge.High';   Icon = 0xEA39; Text = 'Riesgo alto'  }
}
$script:NurToastKinds = @{
    Success = @{ Icon = 0xE73E; Brush = 'Nur.Success' }
    Error   = @{ Icon = 0xEA39; Brush = 'Nur.Danger'  }
    Info    = @{ Icon = 0xE946; Brush = 'Nur.Accent'  }
    Restart = @{ Icon = 0xE72C; Brush = 'Nur.Warning' }
}

# ---------- Helpers de estilo ----------
function Set-NurStyle {
    param($Element, [string]$Key)
    $Element.SetResourceReference([Windows.FrameworkElement]::StyleProperty, $Key)
}

# ---------- Temas ----------
function Get-NurSystemTheme {
    try {
        $v = Get-ItemPropertyValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name AppsUseLightTheme -ErrorAction Stop
        if ($v -eq 0) { 'Dark' } else { 'Light' }
    } catch { 'Dark' }
}

function Set-NurTheme {
    param(
        [ValidateSet('Light', 'Dark', 'System')][string]$Mode = 'System',
        [switch]$Save
    )
    $eff = if ($Mode -eq 'System') { Get-NurSystemTheme } else { $Mode }
    $md = $script:NurWindow.Resources.MergedDictionaries
    foreach ($p in $script:NurPalettes.Values) { [void]$md.Remove($p) }
    [void]$md.Add($script:NurPalettes[$eff])
    $script:NurIsDark = ($eff -eq 'Dark')
    if ($Save) { try { Set-Content -Path $script:ThemePrefFile -Value $eff -Encoding ASCII } catch { } }

    # Si la ventana ya existe en pantalla, actualizar también la barra de título y el acrílico
    try {
        $h = (New-Object System.Windows.Interop.WindowInteropHelper($script:NurWindow)).Handle
        if ($h -ne [IntPtr]::Zero -and ('NurGlass' -as [type])) { [NurGlass]::SetDark($h, $script:NurIsDark) }
    } catch { }
}

function Initialize-NurTheme {
    param([Parameter(Mandatory)][System.Windows.Window]$Window)
    $script:NurWindow = $Window
    $script:NurPalettes = @{
        Light = [Windows.Markup.XamlReader]::Parse($script:XamlLight)
        Dark  = [Windows.Markup.XamlReader]::Parse($script:XamlDark)
    }
    [void]$Window.Resources.MergedDictionaries.Add([Windows.Markup.XamlReader]::Parse($script:XamlControls))

    $mode = 'System'
    try {
        if (Test-Path $script:ThemePrefFile) {
            $m = (Get-Content $script:ThemePrefFile -Raw).Trim()
            if ($m -in 'Light', 'Dark') { $mode = $m }
        }
    } catch { }
    Set-NurTheme -Mode $mode

    $btn = $Window.FindName('BtnTheme')
    if ($btn) {
        $btn.Add_Click({ Set-NurTheme -Mode $(if ($script:NurIsDark) { 'Light' } else { 'Dark' }) -Save })
    }

    # Sheet: los handlers se enganchan una sola vez
    $Window.FindName('NurSheetCancel').Add_Click({  Close-NurSheet $false })
    $Window.FindName('NurSheetConfirm').Add_Click({ Close-NurSheet $true })
    $Window.FindName('NurSheetHost').Add_PreviewKeyDown({
        param($s, $e)
        if ($e.Key -eq 'Escape') { Close-NurSheet $false; $e.Handled = $true }
    })
}

# ---------- Animación ----------
function Start-NurAnim {
    param($Target, $Property, [double]$From, [double]$To, [int]$Ms = 180)
    $a = [Windows.Media.Animation.DoubleAnimation]::new($From, $To, [Windows.Duration]::new([TimeSpan]::FromMilliseconds($Ms)))
    $e = New-Object Windows.Media.Animation.CubicEase
    $e.EasingMode = 'EaseOut'
    $a.EasingFunction = $e
    $Target.BeginAnimation($Property, $a)
}

# ---------- Sheet de confirmación (bloqueante: devuelve $true / $false) ----------
function Close-NurSheet {
    param([bool]$Result)
    $script:NurSheetResult = $Result
    $script:NurWindow.FindName('NurSheetHost').Visibility = 'Collapsed'
    if ($script:NurSheetFrame) { $script:NurSheetFrame.Continue = $false }
}

function Show-NurConfirm {
    param(
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Message,
        [string]$ConfirmText = 'Continuar',
        [string]$CancelText  = 'Cancelar',
        [switch]$Destructive
    )
    $w = $script:NurWindow
    $w.FindName('NurSheetTitle').Text     = $Title
    $w.FindName('NurSheetMessage').Text   = $Message
    $w.FindName('NurSheetCancel').Content = $CancelText
    $ok = $w.FindName('NurSheetConfirm')
    $ok.Content = $ConfirmText
    Set-NurStyle $ok $(if ($Destructive) { 'Nur.Button.Danger' } else { 'Nur.Button.Primary' })
    $icon = $w.FindName('NurSheetIcon')
    $icon.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, $(if ($Destructive) { 'Nur.Danger' } else { 'Nur.Warning' }))

    $overlay = $w.FindName('NurSheetHost')
    $overlay.Visibility = 'Visible'
    [void]$overlay.Focus()
    Start-NurAnim $overlay ([Windows.UIElement]::OpacityProperty) 0 1
    $tr = $w.FindName('NurSheetCard').RenderTransform
    Start-NurAnim $tr ([Windows.Media.ScaleTransform]::ScaleXProperty) 0.96 1
    Start-NurAnim $tr ([Windows.Media.ScaleTransform]::ScaleYProperty) 0.96 1

    $script:NurSheetFrame = New-Object Windows.Threading.DispatcherFrame
    [Windows.Threading.Dispatcher]::PushFrame($script:NurSheetFrame)
    $script:NurSheetFrame = $null
    return $script:NurSheetResult
}

# ---------- Toast ----------
function Show-NurToast {
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('Success', 'Error', 'Info', 'Restart')][string]$Kind = 'Info',
        [int]$Seconds = 3
    )
    $w = $script:NurWindow
    $toast = $w.FindName('NurToastHost')
    $k = $script:NurToastKinds[$Kind]
    $w.FindName('NurToastText').Text = $Message
    $icon = $w.FindName('NurToastIcon')
    $icon.Text = [string][char]$k.Icon
    $icon.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, $k.Brush)

    Start-NurAnim $toast ([Windows.UIElement]::OpacityProperty) 0 1
    Start-NurAnim $toast.RenderTransform ([Windows.Media.TranslateTransform]::YProperty) 12 0

    if ($script:NurToastTimer) { $script:NurToastTimer.Stop() }
    $t = New-Object Windows.Threading.DispatcherTimer
    $t.Interval = [TimeSpan]::FromSeconds($Seconds)
    $t.Add_Tick({
        $script:NurToastTimer.Stop()
        Start-NurAnim $script:NurWindow.FindName('NurToastHost') ([Windows.UIElement]::OpacityProperty) 1 0 220
    })
    $script:NurToastTimer = $t
    $t.Start()
}

# ---------- Badge de riesgo (ícono + texto + color semántico). Devuelve $null si el nivel no se conoce ----------
function New-NurRiskBadge {
    param([string]$Level)
    if (-not $Level) { return $null }
    $m = $script:NurRisk[$Level.Trim()]
    if (-not $m) { return $null }
    $b = New-Object Windows.Controls.Border
    Set-NurStyle $b $m.Style
    $sp = New-Object Windows.Controls.StackPanel
    $sp.Orientation = 'Horizontal'
    $ico = New-Object Windows.Controls.TextBlock
    $ico.Text = [string][char]$m.Icon
    $ico.SetResourceReference([Windows.Controls.TextBlock]::FontFamilyProperty, 'Nur.Icons')
    $ico.Margin = [Windows.Thickness]::new(0, 1, 5, 0)
    $ico.VerticalAlignment = 'Center'
    $txt = New-Object Windows.Controls.TextBlock
    $txt.Text = $m.Text
    [void]$sp.Children.Add($ico)
    [void]$sp.Children.Add($txt)
    $b.Child = $sp
    return $b
}
