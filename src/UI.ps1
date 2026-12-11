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
    public static void SetDark(IntPtr hwnd, bool isDark) {
        try {
            int dark = isDark ? 1 : 0;  DwmSetWindowAttribute(hwnd, 20, ref dark, 4);   // modo oscuro / claro
            int acrylic = 3;            DwmSetWindowAttribute(hwnd, 38, ref acrylic, 4);
        } catch { }
    }
    public static bool Enable(IntPtr hwnd, bool isDark) {
        try {
            int dark = isDark ? 1 : 0;   DwmSetWindowAttribute(hwnd, 20, ref dark, 4);   // modo oscuro / claro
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
Initialize-NurTheme -Window $script:window     # Theme.ps1: estilos + paleta clara/oscura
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
    $ph = $script:window.FindName('PageHeader')
    if ($ph) { $ph.Visibility = if ($Name -eq 'Optimizar') { 'Collapsed' } else { 'Visible' } }
}

# ---------- Filas horizontales de tweaks (lista vertical de ancho completo) ----------
function New-TweakRow($Tweak, [bool]$ShowSeparator) {
    $grid = New-Object Windows.Controls.Grid
    foreach ($w in @([Windows.GridLength]::new(1, [Windows.GridUnitType]::Star), [Windows.GridLength]::Auto, [Windows.GridLength]::Auto)) {
        $c = New-Object Windows.Controls.ColumnDefinition
        $c.Width = $w
        [void]$grid.ColumnDefinitions.Add($c)
    }

    # Izquierda: título + descripción completa (sin recortar)
    $left = New-Object Windows.Controls.StackPanel
    $left.VerticalAlignment = 'Center'
    $name = New-Object Windows.Controls.TextBlock
    $name.Text = $Tweak.Name
    Set-NurStyle $name 'Nur.Name'
    $name.FontSize = 15
    $name.TextWrapping = 'Wrap'
    $desc = New-Object Windows.Controls.TextBlock
    $desc.Text = $Tweak.Description
    Set-NurStyle $desc 'Nur.Desc'
    $desc.TextWrapping = 'Wrap'
    $desc.Margin = [Windows.Thickness]::new(0, 4, 0, 0)
    [void]$left.Children.Add($name)
    [void]$left.Children.Add($desc)
    [void]$grid.Children.Add($left)

    # Derecha: badge de riesgo + interruptor / botón
    $badge = New-NurRiskBadge $Tweak.Risk
    if ($badge) {
        $badge.VerticalAlignment = 'Center'
        $badge.Margin = [Windows.Thickness]::new(20, 0, 16, 0)
        [Windows.Controls.Grid]::SetColumn($badge, 1)
        [void]$grid.Children.Add($badge)
    }

    if ($Tweak.Kind -eq 'action') {
        # Acción de un solo uso: botón en lugar de interruptor
        $sw = New-Object Windows.Controls.Button
        Set-NurStyle $sw 'Nur.Button'
        $sw.Content = 'Ejecutar'
        $sw.MinWidth = 100
        $sw.VerticalAlignment = 'Center'
        $sw.Tag = $Tweak
        $sw.Add_Click({
            param($sender, $e)
            $t = $sender.Tag
            if ($t.Confirm -or $t.Risk -eq 'Alto') {
                $msg = if ($t.Confirm) { $t.Confirm } else { $t.Description }
                if (-not (Show-NurConfirm -Title $t.Name -Message $msg -ConfirmText 'Continuar' -Destructive:($t.Risk -eq 'Alto'))) { return }
            }
            $sender.IsEnabled = $false
            $sender.Content = 'Trabajando...'
            Update-UI
            $res = Invoke-Action -Tweak $t
            $ok = [bool]($res | Select-Object -Last 1)
            $sender.Content = if ($ok) { 'Hecho' } else { 'Reintentar' }
            $sender.IsEnabled = $true
            if ($ok) { Show-NurToast -Message "Hecho: $($t.Name)" -Kind Success }
            else     { Show-NurToast -Message "No se pudo: $($t.Name). Mirá el Registro." -Kind Error -Seconds 5 }
        })
    }
    else {
        $sw = New-Object Windows.Controls.Primitives.ToggleButton
        Set-NurStyle $sw 'Switch'
        $sw.VerticalAlignment = 'Center'
        $sw.Tag = $Tweak
        $sw.IsChecked = [bool](Test-TweakApplied $Tweak)   # antes de enganchar el evento Click

        # Click solo se dispara por acción del usuario: ON = aplicar, OFF = revertir
        $sw.Add_Click({
            param($sender, $e)
            $t = $sender.Tag
            $want = [bool]$sender.IsChecked
            $sender.IsEnabled = $false          # feedback inmediato mientras se aplica
            Update-UI
            $res = if ($want) { Invoke-Tweak -Tweak $t } else { Invoke-Tweak -Tweak $t -Undo }
            $ok = [bool]($res | Select-Object -Last 1)
            $sender.IsEnabled = $true
            if (-not $ok) {
                $sender.IsChecked = -not $want   # volver atrás si falló
                Show-NurToast -Message "No se pudo cambiar: $($t.Name). Mirá el Registro." -Kind Error -Seconds 5
            }
            else {
                Show-NurToast -Message $(if ($want) { "Aplicado: $($t.Name)" } else { "Revertido: $($t.Name)" }) -Kind Success
                if ($t.SignOutHint) {
                    if (Show-NurConfirm -Title 'Falta cerrar sesión' -Message 'Para que se vea bien este cambio a veces hace falta cerrar sesión (o reiniciar).' -ConfirmText 'Cerrar sesión' -CancelText 'Más tarde') { shutdown.exe /l }
                }
            }
        })
    }

    $script:Controls[$Tweak.Id] = $sw
    [Windows.Controls.Grid]::SetColumn($sw, 2)
    [void]$grid.Children.Add($sw)

    $row = New-Object Windows.Controls.Border
    Set-NurStyle $row 'Nur.TweakCard'
    $row.Child = $grid
    $row.Tag = $sw
    # Toda la fila es clicable para los interruptores (las acciones piden clic explícito en el botón)
    $row.Add_MouseLeftButtonUp({
        param($s, $e)
        $c = $s.Tag
        if ($c -is [Windows.Controls.Primitives.ToggleButton] -and $c.IsEnabled -and -not $c.IsMouseOver) {
            $c.IsChecked = -not [bool]$c.IsChecked
            $c.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent))
        }
    })
    return $row
}

# ---------- Construir las páginas desde tweaks.json (lista vertical por grupo) ----------
foreach ($group in ($script:Tweaks | Group-Object Category)) {
    $pageKey = if ($script:CategoryPage.ContainsKey($group.Name)) { $script:CategoryPage[$group.Name] } else { 'Optimizar' }

    $section = New-Object Windows.Controls.StackPanel
    $section.Margin = [Windows.Thickness]::new(0, 0, 0, 14)

    $title = New-Object Windows.Controls.TextBlock
    $title.Text = $group.Name
    Set-NurStyle $title 'Nur.GroupTitle'
    $title.Margin = [Windows.Thickness]::new(2, 0, 0, 10)

    $list = New-Object Windows.Controls.StackPanel

    $items = @($group.Group)
    $rows = New-Object System.Collections.ArrayList
    for ($i = 0; $i -lt $items.Count; $i++) {
        $row = New-TweakRow $items[$i] $false
        $row.Margin = [Windows.Thickness]::new(0, 0, 0, 10)
        [void]$list.Children.Add($row)
        [void]$rows.Add(@{
            Element = $row
            Text    = ("$($items[$i].Name) $($items[$i].Description) $($group.Name)").ToLower()
        })
    }

    [void]$section.Children.Add($title)
    [void]$section.Children.Add($list)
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
        $ok = [NurGlass]::Enable($hwnd, $script:NurIsDark)
    }
    if (-not $ok) {
        $script:Tint.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Nur.Bg.Solid')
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
foreach ($n in 'Restore', 'Mode', 'Progress', 'Optional', 'Edge', 'EdgeUpd', 'Apps', 'Activate', 'Done') { $script:WzPages[$n] = $script:window.FindName("Wz$n") }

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
        $script:WzProgCount.Text = "$i de $total"   # terminados: el actual todavía no cuenta
        Update-UI
        $res = if ($t.Kind -eq 'action') { Invoke-Action -Tweak $t } else { Invoke-Tweak -Tweak $t }
        if ([bool]($res | Select-Object -Last 1)) {
            $script:BatchOk++
            if ($t.SignOutHint) { $script:SignOutNeeded = $true }
            if ($t.Kind -eq 'action') { $script:ActionDone[$id] = $true }
        }
        else { [void]$script:BatchFail.Add($t.Name) }
        $i++
        $script:WzProgBar.Value  = [math]::Round(100 * $i / $total)
        $script:WzProgCount.Text = "$i de $total"   # recién ahora el ajuste cuenta como hecho
        Update-UI
    }
    $script:Dirty = $true
    $script:WzProgBar.Value = 100
    $script:WzProgCount.Text = "$total de $total"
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

function Show-DoneFinal {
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

# Última pestaña del modo rápido: activar Windows (estado, atajo a Configuración o clave propia). Después sigue la pantalla "Listo".
function Get-WindowsActivated {
    try {
        $p = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationId='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction Stop | Select-Object -First 1
        return [bool]($p -and $p.LicenseStatus -eq 1)
    }
    catch { return $null }
}

function Update-ActivateStatus {
    $st = $script:window.FindName('WzActStatus')
    $act = Get-WindowsActivated
    if ($act -eq $true) {
        $st.Text = 'Windows ya está activado.'
        $st.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Nur.Success.Text')
    }
    elseif ($act -eq $false) {
        $st.Text = 'Windows no está activado.'
        $st.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Nur.Warning.Text')
    }
    else {
        $st.Text = 'No se pudo comprobar el estado de activación.'
        $st.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Nur.Text2')
    }
    return $act
}


# ==========================================================================================
# PESTAÑA PERSONALIZADA DEL ASISTENTE (plantilla para editar)
# Pantalla XAML: WzCustom (MainWindow.xaml). Aquí vive su lógica.
# Qué hace: muestra un ajuste del modo avanzado (por su Id en tweaks.json) y lo aplica con un botón.
# ==========================================================================================

function Show-Done {
    Remove-WingetSourcePackage   # fin del modo rápido: si se usó winget (programas, Edge, OneDrive), se quita lo que dejó
    [void](Update-ActivateStatus)
    Show-WizardPage 'Activate'
}

function New-OptionRow($Tweak, [bool]$ShowSeparator) {
    $grid = New-Object Windows.Controls.Grid
    foreach ($w in @([Windows.GridLength]::new(1, [Windows.GridUnitType]::Star), [Windows.GridLength]::Auto)) {
        $c = New-Object Windows.Controls.ColumnDefinition
        $c.Width = $w
        [void]$grid.ColumnDefinitions.Add($c)
    }

    $left = New-Object Windows.Controls.StackPanel
    $left.VerticalAlignment = 'Center'
    $name = New-Object Windows.Controls.TextBlock
    $name.Text = $Tweak.Name
    Set-NurStyle $name 'Nur.Name'
    $desc = New-Object Windows.Controls.TextBlock
    $desc.Text = $Tweak.Description
    Set-NurStyle $desc 'Nur.Desc'
    $desc.Margin = [Windows.Thickness]::new(0, 3, 0, 0)
    [void]$left.Children.Add($name)
    [void]$left.Children.Add($desc)

    $sw = New-Object Windows.Controls.Primitives.ToggleButton
    Set-NurStyle $sw 'Switch'
    $sw.VerticalAlignment = 'Center'
    $sw.Margin = [Windows.Thickness]::new(20, 0, 0, 0)
    $sw.Tag = $Tweak
    $sw.IsChecked = $false

    [Windows.Controls.Grid]::SetColumn($sw, 1)
    [void]$grid.Children.Add($left)
    [void]$grid.Children.Add($sw)

    $row = New-Object Windows.Controls.Border
    Set-NurStyle $row 'Nur.Row'
    $row.Padding = [Windows.Thickness]::new(18, 12, 18, 12)
    if ($ShowSeparator) { $row.BorderThickness = [Windows.Thickness]::new(0, 0, 0, 1) }
    $row.Child = $grid
    $row.Tag = $sw          # para poder leer el interruptor desde la fila
    $row.Add_MouseLeftButtonUp({
        param($s, $e)
        if (-not $s.Tag.IsMouseOver) { $s.Tag.IsChecked = -not [bool]$s.Tag.IsChecked }
    })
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
        Set-NurStyle $title 'Nur.GroupTitle'
        $title.Margin = [Windows.Thickness]::new(16, 8, 0, 6)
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

function Complete-EdgeRemovalFlow {
    if (-not (Test-EdgeInstalled)) {
        $script:window.FindName('WzEdgeRetry').Visibility = 'Collapsed'
        if (-not ((Test-ChromeInstalled) -or (Test-BraveInstalled))) { Show-AppsPage }
        else { Show-Done }
        return
    }

    $msg = 'No se pudo quitar Microsoft Edge tras 2 intentos (Windows lo protege en esta versión). Podés volver a intentarlo o desactivarlo.'
    $script:WzEdgeUpdNote.Text = $msg
    $script:WzEdgeUpdNote.Visibility = 'Visible'
    $script:window.FindName('WzEdgeRetry').Visibility = 'Visible'
    Show-NurToast -Message $msg -Kind Error -Seconds 5
    Show-WizardPage 'EdgeUpd'
}

$script:window.FindName('WzEdgeYes').Add_Click({
    $script:WzProgTitle.Text = 'Quitando Microsoft Edge...'
    $script:WzProgText.Text  = 'Intento 1 de 2...'
    Show-WizardPage 'Progress'
    Update-UI
    $null = Invoke-EdgeRemovalWithRetry
    Complete-EdgeRemovalFlow
})

$script:window.FindName('WzEdgeRetry').Add_Click({
    $btn = $script:window.FindName('WzEdgeRetry')
    $btn.IsEnabled = $false
    $script:WzProgTitle.Text = 'Reintentando quitar Microsoft Edge...'
    $script:WzProgText.Text  = 'Intento 1 de 2...'
    Show-WizardPage 'Progress'
    Update-UI
    try {
        $ok = Invoke-EdgeRemovalWithRetry
        if ($ok) { Show-NurToast -Message 'Microsoft Edge se quitó correctamente.' -Kind Success }
        Complete-EdgeRemovalFlow
    }
    finally {
        $btn.IsEnabled = $true
    }
})

# Pantalla de selección: navegadores arriba y programas opcionales abajo (solo lo que no está instalado)
function Show-AppsPage {
    $script:WzAppsList.Children.Clear()
    $script:AppChecks = @()
    foreach ($grp in 'Navegadores', 'Programas opcionales') {
        $apps = @($script:AppCatalog | Where-Object { $_.Group -eq $grp -and -not (& $_.Detect) })
        if ($apps.Count -eq 0) { continue }
        $title = New-Object Windows.Controls.TextBlock
        $title.Text = $grp
        Set-NurStyle $title 'Nur.GroupTitle'
        $title.Margin = [Windows.Thickness]::new(16, 8, 0, 6)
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
        $script:WzProgCount.Text = "$n de $total"   # terminados: el actual todavía no cuenta
        Update-UI
        $res = Install-App $a
        if ([bool]($res | Select-Object -Last 1)) { [void]$script:InstalledNames.Add($a.Name) }
        else { [void]$script:BatchFail.Add("Instalar $($a.Name)") }
        $n++
        $script:WzProgBar.Value  = [math]::Round(100 * $n / $total)
        $script:WzProgCount.Text = "$n de $total"   # recién ahora la instalación cuenta como hecha
        Update-UI
    }
    $script:WzProgBar.Value = 100
    $script:WzProgCount.Text = "$total de $total"
    Update-UI
}

function Start-QuickMode {
    $ids = @($script:Tweaks | Where-Object { $_.Quick } | ForEach-Object { $_.Id })
    $msg = "El modo rápido va a aplicar $($ids.Count) ajustes, entre ellos:`n`n" +
           "  - Quitar OneDrive, apps preinstaladas y características heredadas`n" +
           "  - Quitar IA de Windows, Edge y Office`n" +
           "  - Desanclar todo de la barra de tareas y del menú Inicio, y quitar Widgets`n" +
           "  - Desactivar servicios como Escritorio remoto, zona móvil y administración de radio (modo avión)`n" +
           "  - Desactivar Reanudar (continuar en la PC lo que hacías en otros dispositivos)`n`n" +
           "Casi todo se puede revertir desde el modo avanzado, pero quitar apps y OneDrive no.`n`n¿Continuar?"
    if (-not (Show-NurConfirm -Title 'Modo rápido' -Message $msg -ConfirmText 'Aplicar')) { return }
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
    $script:WzProgTitle.Text = 'Desactivando Microsoft Edge...'
    Show-WizardPage 'Progress'
    Update-UI
    Start-Batch @('DisableEdge')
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
$script:window.FindName('WzActApply').Add_Click({
    $btn = $script:window.FindName('WzActApply')
    $btn.IsEnabled = $false
    $prevContent = $btn.Content
    $btn.Content = 'Activando...'
    Update-UI

    try {
        Invoke-SelectedCommands
        [void](Update-ActivateStatus)
        Show-NurToast -Message 'Proceso de activación finalizado.' -Kind Success
    }
    finally {
        $btn.Content = $prevContent
        $btn.IsEnabled = $true
    }
})

# Continuar de Activar Windows: sigue con la pestaña personalizada (cambiá Show-CustomStep por Show-DoneFinal para saltearla).
$script:window.FindName('WzActNext').Add_Click({ Show-DoneFinal })
$script:window.FindName('WzDoneAdvanced').Add_Click({ Enter-Advanced })
$script:window.FindName('WzDoneClose').Add_Click({ $script:window.Close() })

Show-WizardPage 'Restore'

# ---------- Pestaña Activar windows: solo botón de ejecución automática ----------
$script:CmdChecks = @()

function Invoke-AllCommands {
    foreach ($cmd in @($script:HardcodedCommands)) {
        if (-not $cmd -or -not $cmd.Comando) { continue }
        if ($cmd.Tipo -eq 'cmd') {
            $proc = Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', $cmd.Comando -Wait -PassThru -NoNewWindow
            if ($proc.ExitCode -ne 0) {
                if (Get-Command Write-Log -ErrorAction SilentlyContinue) {
                    Write-Log "Falló comando CMD ($($cmd.Nombre)): código $($proc.ExitCode)"
                }
            }
        }
        else {
            try {
                $sb = [scriptblock]::Create($cmd.Comando)
                & $sb | Out-Null
            }
            catch {
                if (Get-Command Write-Log -ErrorAction SilentlyContinue) {
                    Write-Log "Error en PowerShell ($($cmd.Nombre)): $($_.Exception.Message)"
                }
            }
        }
    }
}

# Si en XAML tenés un contenedor para la lista de comandos (ej. CmdList o CmdPanel), ocultalo:
$cmdContainer = $script:window.FindName('CmdList')
if ($cmdContainer) { $cmdContainer.Visibility = 'Collapsed' }

# Conectá el botón de ejecutar (cambiá 'BtnActivar' por el x:Name real de tu botón en XAML)
$btnActivar = $script:window.FindName('BtnActivar')
if ($btnActivar) {
    $btnActivar.Add_Click({
        param($sender, $e)
        if ($script:CommandsTab.Confirmar) {
            if (-not (Show-NurConfirm -Title 'NurOptimizador' -Message $script:CommandsTab.Confirmar -ConfirmText 'Continuar')) { return }
        }
        $sender.IsEnabled = $false
        $sender.Content = 'Activando...'
        Update-UI

        Invoke-AllCommands

        $sender.Content = if ($script:CommandsTab.BotonEjecutar) { $script:CommandsTab.BotonEjecutar } else { 'Activar' }
        $sender.IsEnabled = $true
    })
} 
function Show-Commands {
    $panel = $script:window.FindName('PanelComandos')
    $panel.Children.Clear()
    $script:CmdChecks = @()
    $cmds = @($script:HardcodedCommands)
    if ($cmds.Count -eq 0) {
        $empty = New-Object Windows.Controls.TextBlock
        $empty.Text = 'No hay comandos todavía. Agregalos en la ZONA EDITABLE de src/Core.ps1.'
        $empty.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Nur.Text2')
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
    $id   = [guid]::NewGuid().ToString('N')
    $outF = Join-Path $env:TEMP "nur-cmd-$id.out"
    $errF = Join-Path $env:TEMP "nur-cmd-$id.err"
    try {
        if ($Cmd.Tipo -eq 'cmd') {
            $exe     = Join-Path $env:SystemRoot 'System32\cmd.exe'
            $argLine = '/c chcp 65001 >nul & ' + $Cmd.Comando
        }
        else {
            $exe     = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $text    = '[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; ' + $Cmd.Comando
            $argLine = '-NoProfile -ExecutionPolicy Bypass -EncodedCommand ' + [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($text))
        }
        $p = Start-Process -FilePath $exe -ArgumentList $argLine -NoNewWindow -PassThru -RedirectStandardOutput $outF -RedirectStandardError $errF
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
    $sel = @(
        @{
            Nombre      = 'Paso 1: Configuración de clave'
            Descripcion = 'Instalando clave de producto'
            Tipo        = 'powershell'
            Comando     = 'slmgr /ipk W269N-WFGWX-YVC9B-4J6C9-T83GX'
        }
        @{
            Nombre      = 'Paso 2: Servidor de activación'
            Descripcion = 'Configurando servidor KMS'
            Tipo        = 'powershell'
            Comando     = 'slmgr /skms kms.digiboy.ir'
        }
        @{
            Nombre      = 'Paso 3: Verificación'
            Descripcion = 'Activando licencia de Windows'
            Tipo        = 'powershell'
            Comando     = 'slmgr /ato'
        }
    )

    foreach ($c in $sel) { Invoke-UserCommand $c }
    Write-Log 'Proceso de activación finalizado.'
}

# Textos de la pestaña, tomados de la ZONA EDITABLE
$script:window.FindName('NavComandos').Content = [string]$script:CommandsTab.Menu
$script:PageInfo['Comandos'] = @([string]$script:CommandsTab.Titulo, [string]$script:CommandsTab.Subtitulo)
$script:window.FindName('CmdHeading').Text = [string]$script:CommandsTab.Pregunta
$script:window.FindName('CmdIntro').Text   = [string]$script:CommandsTab.Texto
$script:window.FindName('CmdRun').Content  = [string]$script:CommandsTab.BotonEjecutar
$script:window.FindName('CmdRun').Add_Click({ Invoke-SelectedCommands })
# Show-Commands   (desactivado: New-CommandRow no existe y la lista queda oculta)

# Versión visible: debajo del nombre (barra lateral y pantalla de inicio) y en el Registro
function Set-AppText([string]$Name, [string]$Text) {
    $el = $script:window.FindName($Name)
    if ($el) { $el.Text = $Text }
}
Set-AppText 'SideVersion' "v$($script:AppVersion)"
Set-AppText 'WzVersion'   "v$($script:AppVersion)"
Write-Log "NurOptimizador v$($script:AppVersion)"

# ---------- Hero (perfil recomendado), botones del header y maximizar ----------
function Update-Hero {
    $tog = @($script:Controls.Values | Where-Object { $_ -is [Windows.Controls.Primitives.ToggleButton] })
    $script:HeroOn    = @($tog | Where-Object { [bool]$_.IsChecked }).Count
    $script:HeroTotal = $tog.Count
    Set-AppText 'HeroActive' "$($script:HeroOn) / $($script:HeroTotal)"
}

function Invoke-HeroApply {
    $script:window.FindName('Sidebar').Visibility = 'Collapsed'
    $script:window.FindName('ContentArea').Visibility = 'Collapsed'
    $script:Wizard.Visibility = 'Visible'
    Show-WizardPage 'Mode'
    Start-QuickMode
}

Set-AppText 'HeroQuick'  "$quickCount ajustes"
Set-AppText 'HeroSystem' "Build $([Environment]::OSVersion.Version.Build)"
foreach ($c in @($script:Controls.Values)) {
    if ($c -is [Windows.Controls.Primitives.ToggleButton]) {
        $c.Add_Checked({ Update-Hero })
        $c.Add_Unchecked({ Update-Hero })
    }
}
Update-Hero
$avail = 0
foreach ($sec in $script:Sections) { if ($sec.Page -eq 'Optimizar') { $avail += $sec.Rows.Count } }
Set-AppText 'AvailCount' "$avail ajustes"

$script:window.FindName('HeroApply').Add_Click({ Invoke-HeroApply })
$script:window.FindName('BtnLog').Add_Click({ $script:Nav['Registro'].IsChecked = $true })
$script:UiReady = $true
Show-Page 'Optimizar'
Write-Log 'Listo. Cada interruptor aplica o revierte el ajuste al instante.'
[void]$script:window.ShowDialog()
# Red de seguridad al cerrar la app (cubre el modo avanzado y cualquier camino que no pase por Show-Done)
$script:UiReady = $false
Remove-WingetSourcePackage
