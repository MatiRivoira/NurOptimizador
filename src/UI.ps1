# ---------- UI: layout tipo Winhance con estilo glassmorphism ----------
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# Acrílico real de Windows 11 (22H2+) vía DWM. En versiones viejas se usa un fondo de respaldo.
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
    public static bool Enable(IntPtr hwnd) {
        try {
            int dark = 1;   DwmSetWindowAttribute(hwnd, 20, ref dark, 4);   // modo oscuro
            int round = 2;  DwmSetWindowAttribute(hwnd, 33, ref round, 4);  // esquinas redondeadas
            MARGINS m = new MARGINS(); m.L = -1; m.R = -1; m.T = -1; m.B = -1;
            DwmExtendFrameIntoClientArea(hwnd, ref m);
            int acrylic = 3;                                                // 3 = acrílico
            return DwmSetWindowAttribute(hwnd, 38, ref acrylic, 4) == 0;
        } catch { return false; }
    }
}
'@
}

# ---------- Ícono de la aplicación (barra de tareas) ----------
# Se dibuja acá mismo, así no hace falta un archivo aparte.
function New-AppIcon {
    $S = 256
    $dv = New-Object System.Windows.Media.DrawingVisual
    $dc = $dv.RenderOpen()

    $body = New-Object System.Windows.Media.LinearGradientBrush
    $body.StartPoint = [Windows.Point]::new(0, 0); $body.EndPoint = [Windows.Point]::new(1, 1)
    [void]$body.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromRgb(0x46, 0x46, 0x4A), 0))
    [void]$body.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromRgb(0x1A, 0x1A, 0x1C), 1))

    $edge = New-Object System.Windows.Media.LinearGradientBrush
    $edge.StartPoint = [Windows.Point]::new(0, 0); $edge.EndPoint = [Windows.Point]::new(0, 1)
    [void]$edge.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromArgb(0xCC, 255, 255, 255), 0))
    [void]$edge.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromArgb(0x22, 255, 255, 255), 1))
    $pen = New-Object System.Windows.Media.Pen($edge, 6)
    $dc.DrawRoundedRectangle($body, $pen, [Windows.Rect]::new(10, 10, 236, 236), 60, 60)

    # brillo de vidrio en la mitad de arriba
    $gloss = New-Object System.Windows.Media.LinearGradientBrush
    $gloss.StartPoint = [Windows.Point]::new(0, 0); $gloss.EndPoint = [Windows.Point]::new(0, 1)
    [void]$gloss.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromArgb(0x40, 255, 255, 255), 0))
    [void]$gloss.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromArgb(0x00, 255, 255, 255), 1))
    $dc.DrawRoundedRectangle($gloss, $null, [Windows.Rect]::new(10, 10, 236, 120), 60, 60)

    # la "N"
    $face = New-Object System.Windows.Media.FontFamily('Segoe UI')
    $tf = New-Object System.Windows.Media.Typeface($face, [Windows.FontStyles]::Normal, [Windows.FontWeights]::Bold, [Windows.FontStretches]::Normal)
    $ft = New-Object System.Windows.Media.FormattedText('N', [System.Globalization.CultureInfo]::InvariantCulture, [Windows.FlowDirection]::LeftToRight, $tf, 176, [Windows.Media.Brushes]::White)
    $dc.DrawText($ft, [Windows.Point]::new(($S - $ft.Width) / 2, ($S - $ft.Height) / 2))
    $dc.Close()

    $bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap($S, $S, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($dv)
    $bmp.Freeze()
    return $bmp
}

# Identidad propia: sin esto Windows agrupa la ventana con PowerShell y muestra el ícono de PowerShell en la barra de tareas
if (-not ('NurShell' -as [type])) {
    Add-Type -TypeDefinition @'
using System.Runtime.InteropServices;
public static class NurShell {
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    public static extern int SetCurrentProcessExplicitAppUserModelID(string appId);
}
'@
}
try { [void][NurShell]::SetCurrentProcessExplicitAppUserModelID('MatiRivoira.NurOptimizador') } catch { }

$reader = New-Object System.Xml.XmlNodeReader ([xml]$script:Xaml)
$script:window = [Windows.Markup.XamlReader]::Load($reader)
try { $script:window.Icon = New-AppIcon } catch { }

$script:Tint         = $script:window.FindName('Tint')
$script:LogBox       = $script:window.FindName('LogBox')
$script:PageTitle    = $script:window.FindName('PageTitle')
$script:PageSub      = $script:window.FindName('PageSub')
$script:SearchBox    = $script:window.FindName('SearchBox')
$script:SearchHint   = $script:window.FindName('SearchHint')
$script:SearchBorder = $script:window.FindName('SearchBorder')

$script:PageUI = @{
    Optimizar    = $script:window.FindName('PageOptimizar')
    Personalizar = $script:window.FindName('PagePersonalizar')
    Mantenimiento = $script:window.FindName('PageMantenimiento')
    Comandos     = $script:window.FindName('PageComandos')
    Registro     = $script:window.FindName('PageRegistro')
}
$script:Nav = @{
    Optimizar    = $script:window.FindName('NavOptimizar')
    Personalizar = $script:window.FindName('NavPersonalizar')
    Mantenimiento = $script:window.FindName('NavMantenimiento')
    Comandos     = $script:window.FindName('NavComandos')
    Registro     = $script:window.FindName('NavRegistro')
}
$script:Panels = @{
    Optimizar    = $script:window.FindName('PanelOptimizar')
    Personalizar = $script:window.FindName('PanelPersonalizar')
    Mantenimiento = $script:window.FindName('PanelMantenimiento')
}
$script:PageInfo = @{
    Optimizar    = @('Optimizar', 'Privacidad, rendimiento y limpieza de Windows')
    Personalizar = @('Personalizar', 'Cómo se ve y se comporta el Explorador y el sistema')
    Mantenimiento = @('Mantenimiento', 'Limpieza y reparación del sistema')
    Comandos     = @('Comandos', 'Tus propios comandos: los editás a mano y los ejecutás cuando quieras')
    Registro     = @('Registro', 'Todo lo que hizo la app en esta sesión')
}
# Qué categoría del JSON va en qué página
$script:CategoryPage = @{
    'Privacidad' = 'Optimizar'; 'Rendimiento' = 'Optimizar'; 'Debloat' = 'Optimizar'
    'Interfaz'   = 'Personalizar'; 'Barra de tareas' = 'Personalizar'; 'Menú Inicio' = 'Personalizar'; 'Sonido' = 'Personalizar'
    'Limpieza'   = 'Mantenimiento'; 'Reparación' = 'Mantenimiento'
}
$script:CurrentPage  = 'Optimizar'
$script:RestoreDone  = $false
$script:Sections     = New-Object System.Collections.ArrayList
$script:Controls     = @{}
$script:TweakById    = @{}

# ---------- Helpers ----------
function Get-Brush([string]$Hex) {
    (New-Object System.Windows.Media.BrushConverter).ConvertFromString($Hex)
}

function Update-UI {
    $script:window.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Render)
}

function Show-Page([string]$Name) {
    $script:CurrentPage = $Name
    foreach ($k in $script:PageUI.Keys) {
        $script:PageUI[$k].Visibility = if ($k -eq $Name) { 'Visible' } else { 'Collapsed' }
    }
    $script:PageTitle.Text = $script:PageInfo[$Name][0]
    $script:PageSub.Text   = $script:PageInfo[$Name][1]
    $script:SearchBorder.Visibility = if ($Name -in 'Registro', 'Comandos') { 'Collapsed' } else { 'Visible' }
}

function New-TweakRow($Tweak, [bool]$ShowSeparator) {
    $grid = New-Object Windows.Controls.Grid
    $c1 = New-Object Windows.Controls.ColumnDefinition
    $c1.Width = [Windows.GridLength]::new(1, [Windows.GridUnitType]::Star)
    $c2 = New-Object Windows.Controls.ColumnDefinition
    $c2.Width = [Windows.GridLength]::Auto
    [void]$grid.ColumnDefinitions.Add($c1)
    [void]$grid.ColumnDefinitions.Add($c2)

    $left = New-Object Windows.Controls.StackPanel

    $name = New-Object Windows.Controls.TextBlock
    $name.Text = $Tweak.Name
    $name.FontSize = 14
    $name.FontWeight = [Windows.FontWeights]::SemiBold
    $name.Foreground = [Windows.Media.Brushes]::White

    $desc = New-Object Windows.Controls.TextBlock
    $desc.Text = $Tweak.Description
    $desc.TextWrapping = 'Wrap'
    $desc.FontSize = 12
    $desc.Foreground = Get-Brush '#B3FFFFFF'
    $desc.Margin = [Windows.Thickness]::new(0, 3, 0, 0)

    switch ($Tweak.Risk) {
        'Bajo'  { $chipBg = '#1AFFFFFF'; $chipFg = '#FFD0D0D0' }
        'Medio' { $chipBg = '#33D9A441'; $chipFg = '#FFEBC66E' }
        default { $chipBg = '#33E05555'; $chipFg = '#FFF29A9A' }
    }
    $chip = New-Object Windows.Controls.Border
    $chip.CornerRadius = [Windows.CornerRadius]::new(8)
    $chip.Padding = [Windows.Thickness]::new(8, 2, 8, 2)
    $chip.Margin = [Windows.Thickness]::new(0, 8, 0, 0)
    $chip.HorizontalAlignment = 'Left'
    $chip.Background = Get-Brush $chipBg
    $chip.BorderBrush = Get-Brush '#33FFFFFF'
    $chip.BorderThickness = [Windows.Thickness]::new(1)
    $chipText = New-Object Windows.Controls.TextBlock
    $chipText.Text = "Riesgo $($Tweak.Risk)"
    $chipText.FontSize = 11
    $chipText.Foreground = Get-Brush $chipFg
    $chip.Child = $chipText

    [void]$left.Children.Add($name)
    [void]$left.Children.Add($desc)
    [void]$left.Children.Add($chip)

    if ($Tweak.Kind -eq 'action') {
        # Acción de un solo uso: botón en lugar de interruptor
        $sw = New-Object Windows.Controls.Button
        $sw.Style = $script:window.FindResource('GlassButton')
        $sw.Content = 'Ejecutar'
        $sw.MinWidth = 100
        $sw.VerticalAlignment = 'Center'
        $sw.Margin = [Windows.Thickness]::new(20, 0, 0, 0)
        $sw.Tag = $Tweak
        $sw.Add_Click({
            param($sender, $e)
            $t = $sender.Tag
            if ($t.Confirm) {
                $ans = [Windows.MessageBox]::Show($t.Confirm, 'NurOptimizador', 'YesNo', 'Question')
                if ($ans -ne 'Yes') { return }
            }
            $sender.IsEnabled = $false
            $sender.Content = 'Trabajando...'
            Update-UI
            $res = Invoke-Action -Tweak $t
            $ok = [bool]($res | Select-Object -Last 1)
            $sender.Content = if ($ok) { 'Hecho' } else { 'Reintentar' }
            $sender.IsEnabled = $true
        })
    }
    else {
        $sw = New-Object Windows.Controls.Primitives.ToggleButton
        $sw.Style = $script:window.FindResource('Switch')
        $sw.VerticalAlignment = 'Center'
        $sw.Margin = [Windows.Thickness]::new(20, 0, 0, 0)
        $sw.Tag = $Tweak
        $sw.IsChecked = [bool](Test-TweakApplied $Tweak)   # antes de enganchar el evento Click

        # Click solo se dispara por acción del usuario: ON = aplicar, OFF = revertir
        $sw.Add_Click({
            param($sender, $e)
            $t = $sender.Tag
            $want = [bool]$sender.IsChecked
            $res = if ($want) { Invoke-Tweak -Tweak $t } else { Invoke-Tweak -Tweak $t -Undo }
            $ok = [bool]($res | Select-Object -Last 1)
            if (-not $ok) { $sender.IsChecked = -not $want }   # volver atrás si falló
            elseif ($t.SignOutHint) {
                $ans = [Windows.MessageBox]::Show("Para que se vea bien este cambio a veces hace falta cerrar sesión (o reiniciar).`n`n¿Cerrar sesión ahora?", 'NurOptimizador', 'YesNo', 'Question')
                if ($ans -eq 'Yes') { shutdown.exe /l }
            }
        })
    }

    $script:Controls[$Tweak.Id] = $sw
    [Windows.Controls.Grid]::SetColumn($sw, 1)
    [void]$grid.Children.Add($left)
    [void]$grid.Children.Add($sw)

    $row = New-Object Windows.Controls.Border
    $row.Padding = [Windows.Thickness]::new(20, 14, 20, 14)
    if ($ShowSeparator) {
        $row.BorderThickness = [Windows.Thickness]::new(0, 0, 0, 1)
        $row.BorderBrush = Get-Brush '#1AFFFFFF'
    }
    $row.Child = $grid
    return $row
}

# ---------- Construir las páginas desde tweaks.json ----------
foreach ($group in ($script:Tweaks | Group-Object Category)) {
    $pageKey = if ($script:CategoryPage.ContainsKey($group.Name)) { $script:CategoryPage[$group.Name] } else { 'Optimizar' }

    $section = New-Object Windows.Controls.StackPanel
    $section.Margin = [Windows.Thickness]::new(0, 0, 0, 20)

    $title = New-Object Windows.Controls.TextBlock
    $title.Text = $group.Name
    $title.FontSize = 16
    $title.FontWeight = [Windows.FontWeights]::SemiBold
    $title.Foreground = [Windows.Media.Brushes]::White
    $title.Margin = [Windows.Thickness]::new(6, 0, 0, 8)

    $card = New-Object Windows.Controls.Border
    $card.Style = $script:window.FindResource('GlassCard')
    $stack = New-Object Windows.Controls.StackPanel
    $card.Child = $stack

    $items = @($group.Group)
    $rows = New-Object System.Collections.ArrayList
    for ($i = 0; $i -lt $items.Count; $i++) {
        $row = New-TweakRow $items[$i] ($i -lt $items.Count - 1)
        [void]$stack.Children.Add($row)
        [void]$rows.Add(@{
            Element = $row
            Text    = ("$($items[$i].Name) $($items[$i].Description) $($group.Name)").ToLower()
        })
    }

    [void]$section.Children.Add($title)
    [void]$section.Children.Add($card)
    [void]$script:Panels[$pageKey].Children.Add($section)
    [void]$script:Sections.Add(@{ Element = $section; Rows = $rows; Page = $pageKey })
}

# ---------- Eventos ----------
foreach ($k in @($script:Nav.Keys)) {
    $script:Nav[$k].Add_Checked({
        param($sender, $e)
        Show-Page $sender.Name.Substring(3)    # NavOptimizar -> Optimizar
    })
}

$script:SearchBox.Add_TextChanged({
    $q = $script:SearchBox.Text.Trim().ToLower()
    $script:SearchHint.Visibility = if ($q) { 'Collapsed' } else { 'Visible' }
    $hits = @{ Optimizar = 0; Personalizar = 0; Mantenimiento = 0 }
    foreach ($s in $script:Sections) {
        $vis = 0
        foreach ($r in $s.Rows) {
            $match = ($q -eq '') -or $r.Text.Contains($q)
            $r.Element.Visibility = if ($match) { 'Visible' } else { 'Collapsed' }
            if ($match) { $vis++ }
        }
        $s.Element.Visibility = if ($vis -gt 0) { 'Visible' } else { 'Collapsed' }
        $hits[$s.Page] += $vis
    }
    # Si la página actual no tiene resultados, saltar a la primera que sí
    if ($q -and $hits.ContainsKey($script:CurrentPage) -and $hits[$script:CurrentPage] -eq 0) {
        $first = $hits.Keys | Where-Object { $hits[$_] -gt 0 } | Select-Object -First 1
        if ($first) { $script:Nav[$first].IsChecked = $true }
    }
})

$script:window.FindName('TitleBar').Add_MouseLeftButtonDown({ $script:window.DragMove() })
$script:window.FindName('BtnMin').Add_Click({ $script:window.WindowState = 'Minimized' })
$script:window.FindName('BtnClose').Add_Click({ $script:window.Close() })
$script:window.FindName('BtnRestore').Add_Click({
    Write-Log 'Creando punto de restauración (puede tardar unos segundos)...'
    Update-UI
    New-RestorePoint
    $script:RestoreDone = $true
})

# Acrílico: se activa cuando la ventana ya tiene handle
$script:window.Add_SourceInitialized({
    $ok = $false
    if ([Environment]::OSVersion.Version.Build -ge 22621) {
        $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper($script:window)).Handle
        $src = [System.Windows.Interop.HwndSource]::FromHwnd($hwnd)
        $src.CompositionTarget.BackgroundColor = [System.Windows.Media.Colors]::Transparent
        $ok = [NurGlass]::Enable($hwnd)
    }
    if (-not $ok) {
        $script:Tint.Background = $script:window.FindResource('FallbackBg')
        Write-Log 'Acrílico no disponible en esta versión de Windows: usando fondo de respaldo.'
    }
})

# ---------- Asistente de inicio: punto de restauración -> modo rápido / avanzado ----------
foreach ($tw in $script:Tweaks) { $script:TweakById[$tw.Id] = $tw }
$script:BatchOk    = 0
$script:BatchFail  = New-Object System.Collections.ArrayList
$script:ActionDone = @{}
$script:OptChecks  = @()
$script:Dirty      = $false
$script:SignOutNeeded = $false

$script:Wizard      = $script:window.FindName('Wizard')
$script:WzProgBar   = $script:window.FindName('WzProgBar')
$script:WzProgText  = $script:window.FindName('WzProgText')
$script:WzProgCount = $script:window.FindName('WzProgCount')
$script:WzProgTitle = $script:window.FindName('WzProgTitle')
$script:WzOptList   = $script:window.FindName('WzOptList')
$script:WzOptTitle  = $script:window.FindName('WzOptTitle')
$script:WzOptSub    = $script:window.FindName('WzOptSub')
$script:WzEdgeUpdNote = $script:window.FindName('WzEdgeUpdNote')
$script:OptStage    = 'Optimizar'
$script:AppChecks    = @()
$script:InstalledNames = New-Object System.Collections.ArrayList
$script:WzAppsList  = $script:window.FindName('WzAppsList')
$script:WzDoneText  = $script:window.FindName('WzDoneText')
$script:WzPages = @{}
foreach ($n in 'Restore', 'Mode', 'Progress', 'Optional', 'Edge', 'EdgeUpd', 'Apps', 'Done') { $script:WzPages[$n] = $script:window.FindName("Wz$n") }

function Show-WizardPage([string]$Name) {
    foreach ($k in $script:WzPages.Keys) {
        $script:WzPages[$k].Visibility = if ($k -eq $Name) { 'Visible' } else { 'Collapsed' }
    }
}

# Después de aplicar cosas en el asistente, deja los interruptores del modo avanzado en su estado real
function Sync-Controls {
    foreach ($id in @($script:Controls.Keys)) {
        $c = $script:Controls[$id]
        $t = $script:TweakById[$id]
        if ($t.Kind -eq 'action') { if ($script:ActionDone.ContainsKey($id)) { $c.Content = 'Hecho' } }
        else { $c.IsChecked = [bool](Test-TweakApplied $t) }
    }
}

function Enter-Advanced {
    if ($script:Dirty) { Sync-Controls; $script:Dirty = $false }
    $script:Wizard.Visibility = 'Collapsed'
    $script:window.FindName('Sidebar').Visibility = 'Visible'
    $script:window.FindName('ContentArea').Visibility = 'Visible'
}

# Aplica una lista de ajustes mostrando la barra de progreso
function Invoke-BatchCore([string[]]$Ids) {
    $total = $Ids.Count
    $i = 0
    foreach ($id in $Ids) {
        $t = $script:TweakById[$id]
        if (-not $t) { continue }
        $script:WzProgBar.Value  = [math]::Round(100 * $i / $total)
        $script:WzProgText.Text  = $t.Name
        $script:WzProgCount.Text = "$($i + 1) de $total"
        Update-UI
        $res = if ($t.Kind -eq 'action') { Invoke-Action -Tweak $t } else { Invoke-Tweak -Tweak $t }
        if ([bool]($res | Select-Object -Last 1)) {
            $script:BatchOk++
            if ($t.SignOutHint) { $script:SignOutNeeded = $true }
            if ($t.Kind -eq 'action') { $script:ActionDone[$id] = $true }
        }
        else { [void]$script:BatchFail.Add($t.Name) }
        $i++
    }
    $script:Dirty = $true
    $script:WzProgBar.Value = 100
    $script:WzProgText.Text = 'Terminando...'
    Update-UI
}

function Start-Batch([string[]]$Ids) {
    $script:DeferExplorer = $true      # varios ajustes reinician el Explorador: se hace una sola vez al final
    try { Invoke-BatchCore $Ids }
    finally {
        $script:DeferExplorer = $false
        if ($script:ExplorerPending) {
            $script:WzProgText.Text = 'Reiniciando el Explorador...'
            Update-UI
            Invoke-ExplorerRestart
        }
    }
}

function Show-Done {
    $txt = "Se aplicaron $($script:BatchOk) ajustes."
    if ($script:BatchFail.Count -gt 0) {
        $txt += "`n`nNo se pudieron aplicar ($($script:BatchFail.Count)): " + ($script:BatchFail -join ', ') + ".`nMirá la pestaña Registro del modo avanzado para ver el motivo."
    }
    $txt += "`n`nAlgunos cambios se ven recién al cerrar sesión o reiniciar la PC."
    if ($script:InstalledNames.Count -gt 0) { $txt += "`n`nProgramas instalados: " + ($script:InstalledNames -join ', ') + "." }
    if ($script:SignOutNeeded) { $txt += "`n`nPara que se vea bien la flecha de los accesos directos, cerrá sesión y volvé a entrar." }
    $script:WzDoneText.Text = $txt
    Show-WizardPage 'Done'
}

function New-OptionRow($Tweak, [bool]$ShowSeparator) {
    $grid = New-Object Windows.Controls.Grid
    $c1 = New-Object Windows.Controls.ColumnDefinition
    $c1.Width = [Windows.GridLength]::new(1, [Windows.GridUnitType]::Star)
    $c2 = New-Object Windows.Controls.ColumnDefinition
    $c2.Width = [Windows.GridLength]::Auto
    [void]$grid.ColumnDefinitions.Add($c1)
    [void]$grid.ColumnDefinitions.Add($c2)

    $left = New-Object Windows.Controls.StackPanel
    $name = New-Object Windows.Controls.TextBlock
    $name.Text = $Tweak.Name
    $name.FontSize = 14
    $name.FontWeight = [Windows.FontWeights]::SemiBold
    $name.Foreground = [Windows.Media.Brushes]::White
    $desc = New-Object Windows.Controls.TextBlock
    $desc.Text = $Tweak.Description
    $desc.TextWrapping = 'Wrap'
    $desc.FontSize = 12
    $desc.Foreground = Get-Brush '#B3FFFFFF'
    $desc.Margin = [Windows.Thickness]::new(0, 3, 0, 0)
    [void]$left.Children.Add($name)
    [void]$left.Children.Add($desc)

    $sw = New-Object Windows.Controls.Primitives.ToggleButton
    $sw.Style = $script:window.FindResource('Switch')
    $sw.VerticalAlignment = 'Center'
    $sw.Margin = [Windows.Thickness]::new(20, 0, 0, 0)
    $sw.Tag = $Tweak
    $sw.IsChecked = $false

    [Windows.Controls.Grid]::SetColumn($sw, 1)
    [void]$grid.Children.Add($left)
    [void]$grid.Children.Add($sw)

    $row = New-Object Windows.Controls.Border
    $row.Padding = [Windows.Thickness]::new(18, 12, 18, 12)
    if ($ShowSeparator) {
        $row.BorderThickness = [Windows.Thickness]::new(0, 0, 0, 1)
        $row.BorderBrush = Get-Brush '#1AFFFFFF'
    }
    $row.Child = $grid
    $row.Tag = $sw          # para poder leer el interruptor desde la fila
    return $row
}

# Etapas del final del modo rápido: Optimización opcional -> Personalización opcional -> pregunta de Edge
function Show-OptionalPage([string]$Stage) {
    $script:OptStage = $Stage
    $opt = @($script:Tweaks | Where-Object { $_.Optional -and $_.OptionalPage -eq $Stage })
    if ($opt.Count -eq 0) { Complete-OptionalStage; return }
    if ($Stage -eq 'Optimizar') {
        $script:WzOptTitle.Text = 'Optimización opcional'
        $script:WzOptSub.Text   = 'Estos ajustes dependen de cómo uses tu PC, por eso no se aplicaron solos. Marcá los que quieras.'
    }
    else {
        $script:WzOptTitle.Text = 'Personalización opcional'
        $script:WzOptSub.Text   = 'Cambios de aspecto y de comportamiento que son cuestión de gusto. Marcá los que quieras.'
    }
    $script:WzOptList.Children.Clear()
    $script:OptChecks = @()
    foreach ($g in ($opt | Group-Object OptionalGroup)) {
        $title = New-Object Windows.Controls.TextBlock
        $title.Text = $g.Name
        $title.FontSize = 15
        $title.FontWeight = [Windows.FontWeights]::SemiBold
        $title.Foreground = [Windows.Media.Brushes]::White
        $title.Margin = [Windows.Thickness]::new(4, 8, 0, 6)
        [void]$script:WzOptList.Children.Add($title)

        $card = New-Object Windows.Controls.Border
        $card.Style = $script:window.FindResource('GlassCard')
        $card.Margin = [Windows.Thickness]::new(0, 0, 0, 8)
        $stack = New-Object Windows.Controls.StackPanel
        $card.Child = $stack
        $items = @($g.Group)
        for ($i = 0; $i -lt $items.Count; $i++) {
            $row = New-OptionRow $items[$i] ($i -lt $items.Count - 1)
            [void]$stack.Children.Add($row)
            $script:OptChecks += $row.Tag
        }
        [void]$script:WzOptList.Children.Add($card)
    }
    Show-WizardPage 'Optional'
}

function Complete-OptionalStage {
    if ($script:OptStage -eq 'Optimizar') { Show-OptionalPage 'Personalizar' }
    else { Show-EdgeQuestion }
}

function Show-EdgeQuestion {
    if (Test-EdgeInstalled) { Show-WizardPage 'Edge' } else { Show-Done }
}

# Pantalla de selección: navegadores arriba y programas opcionales abajo (solo lo que no está instalado)
function Show-AppsPage {
    $script:WzAppsList.Children.Clear()
    $script:AppChecks = @()
    foreach ($grp in 'Navegadores', 'Programas opcionales') {
        $apps = @($script:AppCatalog | Where-Object { $_.Group -eq $grp -and -not (& $_.Detect) })
        if ($apps.Count -eq 0) { continue }
        $title = New-Object Windows.Controls.TextBlock
        $title.Text = $grp
        $title.FontSize = 15
        $title.FontWeight = [Windows.FontWeights]::SemiBold
        $title.Foreground = [Windows.Media.Brushes]::White
        $title.Margin = [Windows.Thickness]::new(4, 8, 0, 6)
        [void]$script:WzAppsList.Children.Add($title)

        $card = New-Object Windows.Controls.Border
        $card.Style = $script:window.FindResource('GlassCard')
        $card.Margin = [Windows.Thickness]::new(0, 0, 0, 8)
        $stack = New-Object Windows.Controls.StackPanel
        $card.Child = $stack
        for ($k = 0; $k -lt $apps.Count; $k++) {
            $row = New-OptionRow $apps[$k] ($k -lt $apps.Count - 1)
            [void]$stack.Children.Add($row)
            $script:AppChecks += $row.Tag
        }
        [void]$script:WzAppsList.Children.Add($card)
    }
    Show-WizardPage 'Apps'
}

# Instala los programas elegidos mostrando la barra de progreso
function Start-AppInstalls($Apps) {
    $total = @($Apps).Count
    $n = 0
    foreach ($a in $Apps) {
        $script:WzProgBar.Value  = [math]::Round(100 * $n / $total)
        $script:WzProgText.Text  = "Instalando $($a.Name)..."
        $script:WzProgCount.Text = "$($n + 1) de $total"
        Update-UI
        $res = Install-App $a
        if ([bool]($res | Select-Object -Last 1)) { [void]$script:InstalledNames.Add($a.Name) }
        else { [void]$script:BatchFail.Add("Instalar $($a.Name)") }
        $n++
    }
    $script:WzProgBar.Value = 100
    Update-UI
}

function Start-QuickMode {
    $ids = @($script:Tweaks | Where-Object { $_.Quick } | ForEach-Object { $_.Id })
    $msg = "El modo rápido va a aplicar $($ids.Count) ajustes, entre ellos:`n`n" +
           "  - Quitar OneDrive, apps preinstaladas y características heredadas`n" +
           "  - Quitar IA de Windows, Edge y Office`n" +
           "  - Desanclar todo de la barra de tareas y del menú Inicio, y quitar Widgets`n" +
           "  - Desactivar servicios como Escritorio remoto, zona móvil y administración de radio (modo avión)`n`n" +
           "Casi todo se puede revertir desde el modo avanzado, pero quitar apps y OneDrive no.`n`n¿Continuar?"
    $ans = [Windows.MessageBox]::Show($msg, 'NurOptimizador', 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }
    $script:WzProgTitle.Text = 'Optimizando tu PC...'
    Show-WizardPage 'Progress'
    Update-UI
    Start-Batch $ids
    Show-OptionalPage 'Optimizar'
}

$quickCount = @($script:Tweaks | Where-Object { $_.Quick }).Count
$script:window.FindName('WzQuickDesc').Text = "Aplica $quickCount ajustes recomendados de una vez, con una barra de progreso. Al final te pregunta por los opcionales y por Edge."
$script:window.FindName('WzAdvDesc').Text   = 'Elegí ajuste por ajuste con interruptores, viendo qué hace cada uno. Cada uno se puede revertir.'

$script:window.FindName('WzRestoreYes').Add_Click({
    $script:window.FindName('WzRestoreButtons').Visibility = 'Collapsed'
    $script:window.FindName('WzRestoreBusy').Visibility = 'Visible'
    Write-Log 'Creando punto de restauración (puede tardar unos segundos)...'
    Update-UI
    New-RestorePoint
    $script:RestoreDone = $true
    Show-WizardPage 'Mode'
})
$script:window.FindName('WzRestoreNo').Add_Click({ Show-WizardPage 'Mode' })
$script:window.FindName('WzQuick').Add_Click({ Start-QuickMode })
$script:window.FindName('WzAdvanced').Add_Click({ Enter-Advanced })
$script:window.FindName('WzOptApply').Add_Click({
    $ids = @($script:OptChecks | Where-Object { $_.IsChecked } | ForEach-Object { $_.Tag.Id })
    if ($ids.Count -gt 0) {
        $script:WzProgTitle.Text = 'Aplicando ajustes opcionales...'
        Show-WizardPage 'Progress'
        Update-UI
        Start-Batch $ids
    }
    Complete-OptionalStage
})
$script:window.FindName('WzOptSkip').Add_Click({ Complete-OptionalStage })

# Edge: si se elige quitarlo no se pregunta por sus actualizaciones (salvo que Windows no lo deje quitar)
$script:window.FindName('WzEdgeYes').Add_Click({
    $script:WzProgTitle.Text = 'Quitando Microsoft Edge...'
    Show-WizardPage 'Progress'
    Update-UI
    Start-Batch @('RemoveEdge')
    if (Test-EdgeInstalled) {
        $script:WzEdgeUpdNote.Text = 'No se pudo quitar Edge: Windows lo protege en esta versión.'
        $script:WzEdgeUpdNote.Visibility = 'Visible'
        Show-WizardPage 'EdgeUpd'
    }
    elseif (-not ((Test-ChromeInstalled) -or (Test-BraveInstalled))) { Show-AppsPage }
    else { Show-Done }
})
$script:window.FindName('WzEdgeNo').Add_Click({
    $script:WzEdgeUpdNote.Text = ''
    $script:WzEdgeUpdNote.Visibility = 'Collapsed'
    Show-WizardPage 'EdgeUpd'
})
$script:window.FindName('WzEdgeUpdYes').Add_Click({
    $script:WzProgTitle.Text = 'Desactivando las actualizaciones de Edge...'
    Show-WizardPage 'Progress'
    Update-UI
    Start-Batch @('DisableEdgeUpdate')
    Show-Done
})
$script:window.FindName('WzEdgeUpdNo').Add_Click({ Show-Done })

# Pantalla de navegadores y programas opcionales (aparece si se quitó Edge y no hay Chrome ni Brave)
$script:window.FindName('WzAppsInstall').Add_Click({
    $sel = @($script:AppChecks | Where-Object { $_.IsChecked } | ForEach-Object { $_.Tag })
    if ($sel.Count -gt 0) {
        $script:WzProgTitle.Text = 'Instalando programas...'
        Show-WizardPage 'Progress'
        Update-UI
        Start-AppInstalls $sel
    }
    Show-Done
})
$script:window.FindName('WzAppsSkip').Add_Click({ Show-Done })
$script:window.FindName('WzDoneAdvanced').Add_Click({ Enter-Advanced })
$script:window.FindName('WzDoneClose').Add_Click({ $script:window.Close() })

Show-WizardPage 'Restore'

# ---------- Pestaña Comandos: lista propia, editable a mano ----------
$script:CmdFile   = Join-Path $script:AppDir 'comandos.json'
$script:CmdChecks = @()

function Get-DefaultCommands {
    return @(
        [pscustomobject]@{ Nombre = 'Vaciar la caché DNS'; Descripcion = 'Soluciona páginas que no cargan por datos viejos de DNS.'; Comando = 'ipconfig /flushdns'; Tipo = 'cmd' },
        [pscustomobject]@{ Nombre = 'Ver el estado de los servicios de impresión'; Descripcion = 'Solo muestra información, no cambia nada.'; Comando = 'Get-Service Spooler, PrintNotify | Format-Table Name, Status, StartType -AutoSize'; Tipo = 'powershell' },
        [pscustomobject]@{ Nombre = 'Ver los últimos puntos de restauración'; Descripcion = 'Solo muestra información, no cambia nada.'; Comando = 'Get-ComputerRestorePoint | Select-Object -Last 5 | Format-Table SequenceNumber, Description, CreationTime -AutoSize'; Tipo = 'powershell' }
    )
}

function Save-Commands($List) {
    $json = ConvertTo-Json -InputObject @($List) -Depth 5
    # PowerShell 5.1 escribe ' & < > como \uXXXX: se deshace para que el archivo sea cómodo de editar a mano
    $json = $json -replace '\\u0027', "'" -replace '\\u0026', '&' -replace '\\u003c', '<' -replace '\\u003e', '>'
    [System.IO.File]::WriteAllText($script:CmdFile, $json, (New-Object System.Text.UTF8Encoding $true))
}

function Read-Commands {
    if (-not (Test-Path $script:CmdFile)) { Save-Commands (Get-DefaultCommands) }
    try { return @((Get-Content $script:CmdFile -Raw -Encoding UTF8) | ConvertFrom-Json) }
    catch {
        Write-Log "No se pudo leer comandos.json (revisá que el formato sea correcto): $($_.Exception.Message)"
        return @()
    }
}

function New-CommandRow($Cmd, [bool]$ShowSeparator) {
    $grid = New-Object Windows.Controls.Grid
    $c1 = New-Object Windows.Controls.ColumnDefinition
    $c1.Width = [Windows.GridLength]::new(1, [Windows.GridUnitType]::Star)
    $c2 = New-Object Windows.Controls.ColumnDefinition
    $c2.Width = [Windows.GridLength]::Auto
    [void]$grid.ColumnDefinitions.Add($c1)
    [void]$grid.ColumnDefinitions.Add($c2)

    $left = New-Object Windows.Controls.StackPanel
    $name = New-Object Windows.Controls.TextBlock
    $name.Text = [string]$Cmd.Nombre
    $name.FontSize = 14
    $name.FontWeight = [Windows.FontWeights]::SemiBold
    $name.Foreground = [Windows.Media.Brushes]::White
    [void]$left.Children.Add($name)

    if ($Cmd.Descripcion) {
        $desc = New-Object Windows.Controls.TextBlock
        $desc.Text = [string]$Cmd.Descripcion
        $desc.TextWrapping = 'Wrap'
        $desc.FontSize = 12
        $desc.Foreground = Get-Brush '#B3FFFFFF'
        $desc.Margin = [Windows.Thickness]::new(0, 3, 0, 0)
        [void]$left.Children.Add($desc)
    }

    $code = New-Object Windows.Controls.TextBlock
    $code.Text = [string]$Cmd.Comando
    $code.FontFamily = New-Object Windows.Media.FontFamily('Consolas')
    $code.FontSize = 12
    $code.TextWrapping = 'Wrap'
    $code.Foreground = Get-Brush '#FFCFCFCF'
    $code.Margin = [Windows.Thickness]::new(0, 6, 0, 0)
    [void]$left.Children.Add($code)

    $kind = if ($Cmd.Tipo -eq 'cmd') { 'CMD' } else { 'PowerShell' }
    $chip = New-Object Windows.Controls.Border
    $chip.CornerRadius = [Windows.CornerRadius]::new(8)
    $chip.Padding = [Windows.Thickness]::new(8, 2, 8, 2)
    $chip.Margin = [Windows.Thickness]::new(0, 8, 0, 0)
    $chip.HorizontalAlignment = 'Left'
    $chip.Background = Get-Brush '#1AFFFFFF'
    $chip.BorderBrush = Get-Brush '#33FFFFFF'
    $chip.BorderThickness = [Windows.Thickness]::new(1)
    $chipText = New-Object Windows.Controls.TextBlock
    $chipText.Text = $kind
    $chipText.FontSize = 11
    $chipText.Foreground = Get-Brush '#FFD0D0D0'
    $chip.Child = $chipText
    [void]$left.Children.Add($chip)

    $right = New-Object Windows.Controls.StackPanel
    $right.Orientation = 'Horizontal'
    $right.VerticalAlignment = 'Center'
    $right.Margin = [Windows.Thickness]::new(20, 0, 0, 0)

    $rm = New-Object Windows.Controls.Button
    $rm.Style = $script:window.FindResource('GlassButton')
    $rm.Content = 'Quitar'
    $rm.Margin = [Windows.Thickness]::new(0, 0, 14, 0)
    $rm.Tag = $Cmd
    $rm.Add_Click({
        param($sender, $e)
        $c = $sender.Tag
        $ans = [Windows.MessageBox]::Show(('¿Quitar el comando "{0}" de la lista?' -f $c.Nombre), 'NurOptimizador', 'YesNo', 'Question')
        if ($ans -ne 'Yes') { return }
        $rest = @(Read-Commands | Where-Object { -not ($_.Nombre -eq $c.Nombre -and $_.Comando -eq $c.Comando) })
        Save-Commands $rest
        Show-Commands
    })

    $sw = New-Object Windows.Controls.Primitives.ToggleButton
    $sw.Style = $script:window.FindResource('Switch')
    $sw.VerticalAlignment = 'Center'
    $sw.Tag = $Cmd
    $sw.IsChecked = $false

    [void]$right.Children.Add($rm)
    [void]$right.Children.Add($sw)
    [Windows.Controls.Grid]::SetColumn($right, 1)
    [void]$grid.Children.Add($left)
    [void]$grid.Children.Add($right)

    $row = New-Object Windows.Controls.Border
    $row.Padding = [Windows.Thickness]::new(20, 14, 20, 14)
    if ($ShowSeparator) {
        $row.BorderThickness = [Windows.Thickness]::new(0, 0, 0, 1)
        $row.BorderBrush = Get-Brush '#1AFFFFFF'
    }
    $row.Child = $grid
    $row.Tag = $sw
    return $row
}

function Show-Commands {
    $panel = $script:window.FindName('PanelComandos')
    $panel.Children.Clear()
    $script:CmdChecks = @()
    $script:window.FindName('CmdFilePath').Text = "Archivo: $($script:CmdFile)"
    $cmds = @(Read-Commands)
    if ($cmds.Count -eq 0) {
        $empty = New-Object Windows.Controls.TextBlock
        $empty.Text = 'No hay comandos en la lista. Agregá uno abajo o editá el archivo y tocá Recargar.'
        $empty.Foreground = Get-Brush '#B3FFFFFF'
        $empty.TextWrapping = 'Wrap'
        $empty.Margin = [Windows.Thickness]::new(6, 0, 0, 0)
        [void]$panel.Children.Add($empty)
        return
    }
    $card = New-Object Windows.Controls.Border
    $card.Style = $script:window.FindResource('GlassCard')
    $stack = New-Object Windows.Controls.StackPanel
    $card.Child = $stack
    for ($k = 0; $k -lt $cmds.Count; $k++) {
        $row = New-CommandRow $cmds[$k] ($k -lt $cmds.Count - 1)
        [void]$stack.Children.Add($row)
        $script:CmdChecks += $row.Tag
    }
    [void]$panel.Children.Add($card)
}

# Corre un comando en un proceso aparte (así no puede tumbar la app), captura lo que imprime y lo pasa al Registro
function Invoke-UserCommand($Cmd) {
    Write-Log "Ejecutando: $($Cmd.Nombre)"
    $id     = [guid]::NewGuid().ToString('N')
    $outF   = Join-Path $env:TEMP "nur-cmd-$id.out"
    $errF   = Join-Path $env:TEMP "nur-cmd-$id.err"
    try {
        if ($Cmd.Tipo -eq 'cmd') {
            $exe  = Join-Path $env:SystemRoot 'System32\cmd.exe'
            $argLine = '/c chcp 65001 >nul & ' + $Cmd.Comando
        }
        else {
            $exe  = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $text = '[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; ' + $Cmd.Comando
            $argLine = '-NoProfile -ExecutionPolicy Bypass -EncodedCommand ' + [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($text))
        }
        $p  = Start-Process -FilePath $exe -ArgumentList $argLine -NoNewWindow -PassThru -RedirectStandardOutput $outF -RedirectStandardError $errF
        $null = $p.Handle      # sin esto, ExitCode puede salir vacío en procesos que terminan rápido
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        while (-not $p.HasExited) {
            Start-Sleep -Milliseconds 300
            Update-UI
            if ($sw.Elapsed.TotalMinutes -gt 15) { $p.Kill(); Write-Log '  Se detuvo: pasaron 15 minutos sin terminar.'; break }
        }
        foreach ($f in $outF, $errF) {
            $txt = if (Test-Path $f) { Get-Content $f -Raw -Encoding UTF8 -ErrorAction SilentlyContinue } else { $null }
            if ($txt) {
                $lines = @(($txt -split "`r?`n") | Where-Object { $_.Trim() })
                foreach ($line in ($lines | Select-Object -First 80)) { Write-Log "    $line" }
                if ($lines.Count -gt 80) { Write-Log "    ... ($($lines.Count - 80) líneas más)" }
            }
        }
        Write-Log "  Terminó con código $($p.ExitCode)."
    }
    catch { Write-Log "  ERROR: $($_.Exception.Message)" }
    finally { Remove-Item $outF, $errF -Force -ErrorAction SilentlyContinue }
}

function Invoke-SelectedCommands {
    $sel = @($script:CmdChecks | Where-Object { $_.IsChecked } | ForEach-Object { $_.Tag })
    if ($sel.Count -eq 0) {
        [void][Windows.MessageBox]::Show('Marcá al menos un comando.', 'NurOptimizador', 'OK', 'Information')
        return
    }
    $list = ($sel | ForEach-Object {
        $cmdText = [string]$_.Comando
        if ($cmdText.Length -gt 220) { $cmdText = $cmdText.Substring(0, 220) + '...' }
        "- $($_.Nombre)`n    $cmdText"
    }) -join "`n`n"
    $ans = [Windows.MessageBox]::Show("¿Querés ejecutar estos comandos?`n`n$list`n`nVan a correr con permisos de administrador.", 'NurOptimizador', 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }
    foreach ($c in $sel) { Invoke-UserCommand $c }
    Write-Log 'Comandos terminados.'
    $script:Nav['Registro'].IsChecked = $true      # mostrar el resultado
}

$script:window.FindName('CmdRun').Add_Click({ Invoke-SelectedCommands })
$script:window.FindName('CmdReload').Add_Click({ Show-Commands })
$script:window.FindName('CmdOpen').Add_Click({
    if (-not (Test-Path $script:CmdFile)) { Save-Commands (Get-DefaultCommands) }
    Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\notepad.exe') -ArgumentList ('"' + $script:CmdFile + '"')
})
$script:window.FindName('CmdAdd').Add_Click({
    $nameBox = $script:window.FindName('CmdNewName')
    $descBox = $script:window.FindName('CmdNewDesc')
    $textBox = $script:window.FindName('CmdNewText')
    $isCmd   = $script:window.FindName('CmdNewIsCmd')
    if (-not $nameBox.Text.Trim() -or -not $textBox.Text.Trim()) {
        [void][Windows.MessageBox]::Show('Falta el nombre o el comando.', 'NurOptimizador', 'OK', 'Information')
        return
    }
    $all = @(Read-Commands)
    $all += [pscustomobject]@{
        Nombre      = $nameBox.Text.Trim()
        Descripcion = $descBox.Text.Trim()
        Comando     = $textBox.Text.Trim()
        Tipo        = $(if ($isCmd.IsChecked) { 'cmd' } else { 'powershell' })
    }
    Save-Commands $all
    $nameBox.Text = ''; $descBox.Text = ''; $textBox.Text = ''; $isCmd.IsChecked = $false
    Show-Commands
})
Show-Commands

# Versión visible: debajo del nombre (barra lateral y pantalla de inicio) y en el Registro
function Set-AppText([string]$Name, [string]$Text) {
    $el = $script:window.FindName($Name)
    if ($el) { $el.Text = $Text }
}
Set-AppText 'SideVersion' "v$($script:AppVersion)"
Set-AppText 'WzVersion'   "v$($script:AppVersion)"
Write-Log "NurOptimizador v$($script:AppVersion)"

$script:UiReady = $true
Show-Page 'Optimizar'
Write-Log 'Listo. Cada interruptor aplica o revierte el ajuste al instante.'
[void]$script:window.ShowDialog()
