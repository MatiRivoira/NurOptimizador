# ---------- Theme: sistema de diseño (estilo macOS), tema claro/oscuro, confirmación (sheet) y toasts ----------
# Se concatena entre Core.ps1 y UI.ps1. Necesita $script:XamlControls / $script:XamlDark (los define Build.ps1).

$script:NurWindow      = $null
$script:NurPalettes    = @{}
$script:NurIsDark      = $true
$script:NurSheetFrame  = $null
$script:NurSheetResult = $false
$script:NurToastTimer  = $null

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

# ---------- DWM: material nativo de Windows 11 (SystemBackdrop). Se define aquí (antes que UI.ps1), que ya no lo redefine ----------
# Backdrop: 2 = Mica (DWMSBT_MAINWINDOW), 3 = Acrylic (DWMSBT_TRANSIENTWINDOW). Si el SO no lo soporta (Windows 10 / Win11 < 22621) devuelve $false.
if (-not ('NurGlass' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class NurGlass {
    [StructLayout(LayoutKind.Sequential)]
    struct MARGINS { public int L, R, T, B; }
    [DllImport("dwmapi.dll")]
    static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);
    [DllImport("dwmapi.dll")]
    static extern int DwmExtendFrameIntoClientArea(IntPtr hwnd, ref MARGINS m);
    public static int Backdrop = 3;
    public static bool Supported = false;
    public static bool SetBackdrop(IntPtr hwnd, int type) {
        try { int v = type; Supported = (DwmSetWindowAttribute(hwnd, 38, ref v, 4) == 0); }
        catch { Supported = false; }
        return Supported;
    }
    public static void SetDark(IntPtr hwnd, bool isDark) {
        try {
            int d = isDark ? 1 : 0;
            if (DwmSetWindowAttribute(hwnd, 20, ref d, 4) != 0) DwmSetWindowAttribute(hwnd, 19, ref d, 4);
        } catch { }
        SetBackdrop(hwnd, Backdrop);
    }
    public static bool Enable(IntPtr hwnd, bool isDark) {
        try {
            int round = 2; DwmSetWindowAttribute(hwnd, 33, ref round, 4);          // esquinas redondeadas
            MARGINS m = new MARGINS(); m.L = -1; m.R = -1; m.T = -1; m.B = -1;
            DwmExtendFrameIntoClientArea(hwnd, ref m);                              // el cristal llega a todo el cliente
        } catch { }
        SetDark(hwnd, isDark);
        return Supported;
    }
}
'@
}

# ---------- Helpers de estilo ----------
function Set-NurStyle {
    param($Element, [string]$Key)
    $Element.SetResourceReference([Windows.FrameworkElement]::StyleProperty, $Key)
}

# ---------- Ícono de la ventana (barra de tareas) a partir del DrawingImage 'Nur.AppIcon' de Controls.xaml ----------
# Window.Icon no siempre acepta un DrawingImage: se rasteriza a un bitmap congelado de 256x256.
function Set-NurWindowIcon {
    param([Parameter(Mandatory)]$Window)
    try {
        $src = $Window.TryFindResource('Nur.AppIcon')
        if (-not $src) { return }
        $S  = 256
        $dv = New-Object Windows.Media.DrawingVisual
        $dc = $dv.RenderOpen()
        $dc.DrawImage($src, [Windows.Rect]::new(0, 0, $S, $S))
        $dc.Close()
        $bmp = New-Object Windows.Media.Imaging.RenderTargetBitmap($S, $S, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
        $bmp.Render($dv)
        $bmp.Freeze()
        $Window.Icon = $bmp
    } catch { }
}

# ---------- Tema (solo oscuro) + material DWM ----------
# La app es solo oscura: Theme.Light.xaml sigue embebido por Build.ps1 pero no se carga.
function Set-NurTheme {
    param([string]$Mode = 'Dark', [switch]$Save)    # parámetros aceptados por compatibilidad; siempre oscuro
    $script:NurIsDark = $true
    try {
        $h = (New-Object System.Windows.Interop.WindowInteropHelper($script:NurWindow)).Handle
        if ($h -ne [IntPtr]::Zero -and ('NurGlass' -as [type])) {
            [NurGlass]::SetDark($h, $true)      # DWMWA_USE_IMMERSIVE_DARK_MODE = 1 + SYSTEMBACKDROP_TYPE
            Update-NurTint
        }
    } catch { }
}

# Tinte de la ventana: translúcido si el material DWM está activo, opaco si no (fallback Windows 10)
function Update-NurTint {
    $t = $script:NurWindow.FindName('Tint')
    if (-not $t) { return }
    $key = if ([NurGlass]::Supported) { 'Nur.Bg.Window' } else { 'Nur.Bg.Solid' }
    $t.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, $key)
}

# 'Acrylic' (SYSTEMBACKDROP_TYPE = 3, difumina el escritorio) o 'Mica' (= 2)
function Set-NurBackdrop {
    param([ValidateSet('Acrylic', 'Mica')][string]$Type = 'Acrylic')
    [NurGlass]::Backdrop = if ($Type -eq 'Mica') { 2 } else { 3 }
    $h = (New-Object System.Windows.Interop.WindowInteropHelper($script:NurWindow)).Handle
    if ($h -eq [IntPtr]::Zero) { return }
    [void][NurGlass]::SetBackdrop($h, [NurGlass]::Backdrop)
    Update-NurTint
}

function Initialize-NurTheme {
    param([Parameter(Mandatory)][System.Windows.Window]$Window)
    $script:NurWindow = $Window
    $script:NurIsDark = $true
    $Window.Background = [Windows.Media.Brushes]::Transparent      # el cristal lo pone DWM; el tinte lo pone Nur.Bg.Window

    $dark = [Windows.Markup.XamlReader]::Parse($script:XamlDark)
    $script:NurPalettes = @{ Dark = $dark }
    [void]$Window.Resources.MergedDictionaries.Add([Windows.Markup.XamlReader]::Parse($script:XamlControls))
    [void]$Window.Resources.MergedDictionaries.Add($dark)

    # Ícono de la app: ahora y de nuevo en SourceInitialized (pisa el ícono que UI.ps1 asigna justo después de esta función)
    Set-NurWindowIcon $Window
    $Window.Add_SourceInitialized({ Set-NurWindowIcon $script:NurWindow })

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