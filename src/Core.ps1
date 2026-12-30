# ---------- Core: lógica de tweaks con snapshot + undo ----------
$script:AppDir     = Join-Path $env:LOCALAPPDATA 'NurOptimizador'
$script:BackupFile = Join-Path $script:AppDir 'backup.clixml'
$script:LogBox     = $null
$script:UiReady    = $false
$script:AppVersion = '2.8'   # se sube con cada cambio, así se ve si la app se actualizó

# =====================================================================================================
#  ZONA EDITABLE: PESTAÑA "COMANDOS"
#
#  Acá definís qué comandos aparecen en la pestaña y qué texto lleva la pestaña.
#  Después de cambiar algo: guardá el archivo, corré .\Build.ps1 y subí el cambio (git push).
#
#  REGLAS
#   - Cada comando es un bloque  @{ ... }  con estas claves:
#        Nombre       lo que se ve en la lista
#        Descripcion  texto chico debajo del nombre (dejalo '' si no querés)
#        Tipo         'powershell'  o  'cmd'
#        Marcado      $true = aparece ya marcado,  $false = desmarcado
#        Comando      el comando. Una línea: entre comillas simples '...'
#                     Varias líneas (solo PowerShell): entre  @'  y  '@  como en el ejemplo 3
#   - Un comando por bloque. No hace falta poner comas entre los bloques.
#   - Si el texto lleva una comilla simple ' escribila doble '' (ejemplo: 'It''s')
#   - Un comando de tipo 'cmd' va en una sola línea (para encadenar usá  &  )
#   - Nada que pida escribir una respuesta (Read-Host, pause, etc.): no tiene a dónde recibirla
# =====================================================================================================

# --- Textos de la pestaña ---
# --- Textos de la pestaña ---
$script:CommandsTab = @{
    Menu          = 'Activar Windows'
    Titulo        = 'Activación de Windows'
    Subtitulo     = ''
    Pregunta      = '¿Querés activar Windows ahora?'
    Texto         = "Este proceso configura la licencia correspondiente y verifica la activación del sistema de forma automática."
    BotonEjecutar = 'Activar Windows'
    Confirmar     = 'Se va a iniciar el proceso de activación de Windows.'
}

# --- Tus comandos (se ejecutan todos en orden sin selección previa) ---
$script:HardcodedCommands = @(
    @{
        Nombre      = 'Paso 1 - Clave GVLK'
        Descripcion = 'Instala la clave de producto'
        Tipo        = 'powershell'
        Comando     = 'slmgr /ipk W269N-WFGWX-YVC9B-4J6C9-T83GX'
        Marcado     = $true
    }
    @{
        Nombre      = 'Paso 2 - Servidor KMS'
        Descripcion = 'Configura el host KMS'
        Tipo        = 'powershell'
        Comando     = 'slmgr /skms kms.digiboy.ir'
        Marcado     = $true
    }
    @{
        Nombre      = 'Paso 3 - Activación'
        Descripcion = 'Ejecuta la activación en línea'
        Tipo        = 'powershell'
        Comando     = 'slmgr /ato'
        Marcado     = $true
    }
)

# ===================================== FIN DE LA ZONA EDITABLE =====================================
New-Item $script:AppDir -ItemType Directory -Force | Out-Null

function Write-Log {
    param([string]$Message)
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path (Join-Path $script:AppDir 'log.txt') -Value $line
    if ($script:LogBox) {
        $script:LogBox.AppendText($line + "`r`n")
        $script:LogBox.ScrollToEnd()
        if ($script:UiReady) { Update-UI }   # refresca la ventana durante tareas largas
    }
}

function Get-Backup {
    if (Test-Path $script:BackupFile) { return (Import-Clixml $script:BackupFile) }
    return @{}
}
function Save-Backup($b) { $b | Export-Clixml -Path $script:BackupFile }

function New-RestorePoint {
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description 'NurOptimizador' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
        Write-Log 'Punto de restauración creado.'
    } catch {
        # Windows limita a 1 punto cada 24h por defecto
        Write-Log "No se pudo crear el punto de restauración: $($_.Exception.Message)"
    }
}

function Get-Snapshot($Tweak) {
    $snap = @{ Registry = @(); Services = @(); Tasks = @() }
    foreach ($r in $Tweak.registry) {
        $item = @{ Path = $r.Path; Name = $r.Name; Type = $r.Type; Existed = $false; Value = $null }
        $p = Get-ItemProperty -Path $r.Path -Name $r.Name -ErrorAction SilentlyContinue
        if ($null -ne $p) { $item.Existed = $true; $item.Value = $p.($r.Name) }
        $snap.Registry += $item
    }
    foreach ($s in $Tweak.service) {
        $svc = Get-Service -Name $s.Name -ErrorAction SilentlyContinue
        if ($svc) { $snap.Services += @{ Name = $s.Name; StartType = [string]$svc.StartType } }
    }
    foreach ($t in $Tweak.task) {
        $task = Get-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue
        if ($task) { $snap.Tasks += @{ Path = $t.Path; Name = $t.Name; State = [string]$task.State } }
    }
    return $snap
}

function ConvertTo-RegValue($Type, $Value) {
    switch ($Type) {
        'DWord' { return [int]$Value }
        'QWord' { return [long]$Value }
        'Binary' {
            if ($Value -is [byte[]]) { return ,$Value }
            $bytes = [byte[]](($Value -split ',') | ForEach-Object { [Convert]::ToByte($_.Trim(), 16) })
            return ,$bytes
        }
        default { return [string]$Value }
    }
}

function Set-RegValue($Path, $Name, $Type, $Value) {
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force -ErrorAction Stop | Out-Null }
    Set-ItemProperty -Path $Path -Name $Name -Type $Type -Value (ConvertTo-RegValue $Type $Value) -Force -ErrorAction Stop
}

# Devuelve $true si el tweak ya está aplicado (para mostrar el interruptor en ON al abrir)
function Test-TweakApplied($Tweak) {
    if ($Tweak.commands.test) {
        try { return [bool](& ([scriptblock]::Create($Tweak.commands.test))) } catch { return $false }
    }
    $checked = $false
    if ($Tweak.registry) {
        foreach ($r in $Tweak.registry) {
            $p = Get-ItemProperty -Path $r.Path -Name $r.Name -ErrorAction SilentlyContinue
            if ($null -eq $p) { return $false }
            $cur = $p.($r.Name)
            if ($r.Type -eq 'Binary') {
                $curHex = (@($cur) | ForEach-Object { '{0:x2}' -f $_ }) -join ','
                $want   = (($r.Value -split ',') | ForEach-Object { $_.Trim().ToLower().PadLeft(2, '0') }) -join ','
                if ($curHex -ne $want) { return $false }
            }
            elseif ("$cur" -ne "$($r.Value)") { return $false }
        }
        $checked = $true
    }
    if ($Tweak.service) {
        foreach ($s in $Tweak.service) {
            $svc = Get-Service -Name $s.Name -ErrorAction SilentlyContinue
            if (-not $svc) { continue }   # servicio que no existe en este equipo: se ignora
            if ([string]$svc.StartType -ne $s.StartupType) { return $false }
            $checked = $true
        }
    }
    if ($Tweak.task) {
        foreach ($t in $Tweak.task) {
            $task = Get-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue
            if (-not $task) { continue }   # tarea que no existe en este equipo: se ignora
            if ([string]$task.State -ne 'Disabled') { return $false }
            $checked = $true
        }
    }
    if ($checked) { return $true }
    # Tweaks solo de comandos: se considera aplicado si lo aplicamos nosotros
    return (Get-Backup).ContainsKey($Tweak.Id)
}

# Devuelve $true si salió bien, $false si hubo error
function Invoke-Tweak {
    param($Tweak, [switch]$Undo)
    $backup = Get-Backup
    $mode = if ($Undo) { 'Revirtiendo' } else { 'Aplicando' }
    $regFail = 0
    Write-Log "${mode}: $($Tweak.Name)"

    try {
        if (-not $Undo) {
            # Guardar estado original solo la primera vez
            if (-not $backup.ContainsKey($Tweak.Id)) {
                $backup[$Tweak.Id] = Get-Snapshot $Tweak
                Save-Backup $backup
            }
            foreach ($r in $Tweak.registry) {
                try { Set-RegValue $r.Path $r.Name $r.Type $r.Value }
                catch { $regFail++; Write-Log "  No se pudo escribir $($r.Name): $($_.Exception.Message)" }
            }
            foreach ($s in $Tweak.service) {
                $svc = Get-Service -Name $s.Name -ErrorAction SilentlyContinue
                if (-not $svc) { Write-Log "  Servicio $($s.Name): no existe en este equipo, se omite"; continue }
                Set-Service -Name $s.Name -StartupType $s.StartupType -ErrorAction SilentlyContinue
                if ($s.StartupType -eq 'Disabled') { Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue }
                $now = [string](Get-Service -Name $s.Name -ErrorAction SilentlyContinue).StartType
                if ($now -eq $s.StartupType) { Write-Log "  Servicio $($s.Name): $($s.StartupType)" }
                else {
                    # algunos servicios no dejan cambiarse con Set-Service: se prueba directo en el registro
                    $val = switch ($s.StartupType) { 'Disabled' { 4 } 'Manual' { 3 } default { 2 } }
                    $rk  = "HKLM:\SYSTEM\CurrentControlSet\Services\$($s.Name)"
                    try {
                        Set-ItemProperty -Path $rk -Name Start -Value $val -Type DWord -ErrorAction Stop
                        Write-Log "  Servicio $($s.Name): $($s.StartupType) (se aplica al reiniciar)"
                    }
                    catch { Write-Log "  Servicio $($s.Name): no se pudo cambiar (Windows lo protege)" }
                }
            }
            foreach ($t in $Tweak.task) {
                $task = Get-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue
                if (-not $task) { Write-Log "  Tarea $($t.Name): no existe en este equipo, se omite"; continue }
                Disable-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue | Out-Null
                Write-Log "  Tarea $($t.Name): desactivada"
            }
            if ($Tweak.commands.apply) { & ([scriptblock]::Create($Tweak.commands.apply)) | Out-Null }
        }
        else {
            $snap = $backup[$Tweak.Id]
            if ($snap) {
                foreach ($r in $snap.Registry) {
                    if ($r.Existed) { Set-RegValue $r.Path $r.Name $r.Type $r.Value }
                    else { Remove-ItemProperty -Path $r.Path -Name $r.Name -ErrorAction SilentlyContinue }
                }
                foreach ($s in $snap.Services) {
                    Set-Service -Name $s.Name -StartupType $s.StartType -ErrorAction SilentlyContinue
                    if ($s.StartType -eq 'Automatic') { Start-Service -Name $s.Name -ErrorAction SilentlyContinue }
                }
                foreach ($t in $snap.Tasks) {
                    if ($t.State -ne 'Disabled') { Enable-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue | Out-Null }
                }
                $backup.Remove($Tweak.Id)
                Save-Backup $backup
            }
            else {
                # Sin snapshot: usar OriginalValue del JSON
                foreach ($r in $Tweak.registry) {
                    if ($r.OriginalValue -eq '<RemoveEntry>') { Remove-ItemProperty -Path $r.Path -Name $r.Name -ErrorAction SilentlyContinue }
                    else { Set-RegValue $r.Path $r.Name $r.Type $r.OriginalValue }
                }
                foreach ($s in $Tweak.service) {
                    Set-Service -Name $s.Name -StartupType $s.OriginalType -ErrorAction SilentlyContinue
                }
                foreach ($t in $Tweak.task) {
                    Enable-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue | Out-Null
                }
            }
            if ($Tweak.commands.undo) { & ([scriptblock]::Create($Tweak.commands.undo)) | Out-Null }
        }
        if ($regFail -gt 0) { Write-Log "  Terminó con $regFail error(es) de registro."; return $false }
        Write-Log '  OK'
        return $true
    } catch {
        Write-Log "  ERROR: $($_.Exception.Message)"
        return $false
    }
}

# Borra temporales y devuelve los MB liberados
function Clear-TempFiles {
    $paths = @($env:TEMP, "$env:SystemRoot\Temp") | Select-Object -Unique
    $before = 0
    foreach ($p in $paths) {
        $before += [long](Get-ChildItem $p -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    }
    foreach ($p in $paths) {
        Write-Log "  Limpiando $p"
        Get-ChildItem $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    }
    $after = 0
    foreach ($p in $paths) {
        $after += [long](Get-ChildItem $p -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    }
    $mb = [math]::Round(($before - $after) / 1MB, 1)
    Write-Log "  Espacio liberado: $mb MB"
}

# Acciones de un solo uso (limpieza, reparación): sin undo. Devuelve $true/$false
# Claves opcionales del tweak: appx (patrones con *), capabilities, processes (se cierran antes de quitar), commands.apply
function Invoke-Action {
    param($Tweak)
    Write-Log "Ejecutando: $($Tweak.Name)"
    try {
        # Cerrar procesos que bloquean los paquetes (Dev Home, Enlace Móvil, Game Bar...)
        foreach ($proc in $Tweak.processes) {
            $running = Get-Process -Name $proc -ErrorAction SilentlyContinue
            if ($running) {
                $running | Stop-Process -Force -ErrorAction SilentlyContinue
                Write-Log "  Proceso cerrado: $proc"
            }
        }
        if ($Tweak.appx) {
            # Se consulta una sola vez: Get-AppxProvisionedPackage es lento y antes se llamaba por cada paquete
            $prov = @(Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue)
            foreach ($pkg in $Tweak.appx) {
                foreach ($app in @(Get-AppxPackage -AllUsers -Name $pkg -ErrorAction SilentlyContinue)) {
                    try {
                        $app | Remove-AppxPackage -AllUsers -ErrorAction Stop
                        Write-Log "  Quitada: $($app.Name)"
                    }
                    catch {
                        $errAll = $_.Exception.Message
                        try {
                            # Reintento solo para el usuario actual (a veces -AllUsers falla por dependencias)
                            Remove-AppxPackage -Package $app.PackageFullName -ErrorAction Stop
                            Write-Log "  Quitada (solo usuario actual): $($app.Name)"
                        }
                        catch { Write-Log "  No se pudo quitar $($app.Name): $errAll" }   # no frena el resto del lote
                    }
                }
                foreach ($pp in @($prov | Where-Object { $_.DisplayName -like $pkg })) {
                    try {
                        Remove-AppxProvisionedPackage -Online -PackageName $pp.PackageName -ErrorAction Stop | Out-Null
                        Write-Log "  Quitada de la imagen (usuarios nuevos): $($pp.DisplayName)"
                    }
                    catch { Write-Log "  No se pudo quitar de la imagen $($pp.DisplayName): $($_.Exception.Message)" }
                }
            }
            # Verificación final: avisa de los que Windows protege y siguen instalados
            $quedan = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Where-Object {
                $n = $_.Name; [bool]($Tweak.appx | Where-Object { $n -like $_ })
            } | Select-Object -ExpandProperty Name -Unique)
            if ($quedan.Count -gt 0) { Write-Log "  Siguen instaladas (protegidas por Windows): $($quedan -join ', ')" }
        }
        foreach ($cap in $Tweak.capabilities) {
            Get-WindowsCapability -Online -Name "$cap*" -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Installed' } | ForEach-Object {
                Write-Log "  Quitando capacidad: $($_.Name)"
                Remove-WindowsCapability -Online -Name $_.Name -ErrorAction SilentlyContinue | Out-Null
            }
        }
        if ($Tweak.commands.apply) { & ([scriptblock]::Create($Tweak.commands.apply)) | Out-Null }
        Write-Log '  OK'
        return $true
    } catch {
        Write-Log "  ERROR: $($_.Exception.Message)"
        return $false
    }
}

# ---------- Funciones auxiliares usadas por tweaks y acciones ----------
function Remove-OneDrive {
    Write-Log '  Cerrando OneDrive...'
    Stop-Process -Name OneDrive -Force -ErrorAction SilentlyContinue
    $setup = Join-Path $env:SystemRoot 'SysWOW64\OneDriveSetup.exe'
    if (-not (Test-Path $setup)) { $setup = Join-Path $env:SystemRoot 'System32\OneDriveSetup.exe' }
    if (Test-Path $setup) {
        Write-Log '  Desinstalando OneDrive...'
        Start-Process -FilePath $setup -ArgumentList '/uninstall' -Wait
    }
    elseif (Test-WingetWorks) {
        Write-Log '  Desinstalando OneDrive con winget...'
        Invoke-Winget uninstall --id Microsoft.OneDrive --silent --accept-source-agreements | Out-Null
        Remove-WingetSourcePackage
    }
    else {
        throw 'No se encontró el desinstalador de OneDrive.'
    }
}

function Remove-LegacyFeatures {
    $caps = @('App.StepsRecorder', 'MathRecognizer', 'Print.Fax.Scan', 'Media.WindowsMediaPlayer')
    foreach ($c in $caps) {
        $found = Get-WindowsCapability -Online -Name "$c*" -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Installed' }
        foreach ($f in $found) {
            Write-Log "  Quitando capacidad: $($f.Name)"
            Remove-WindowsCapability -Online -Name $f.Name -ErrorAction SilentlyContinue | Out-Null
        }
    }
    $feats = @('MicrosoftWindowsPowerShellV2Root', 'MicrosoftWindowsPowerShellV2', 'SMB1Protocol', 'WorkFolders-Client', 'Printing-XPSServices-Features')
    foreach ($f in $feats) {
        $o = Get-WindowsOptionalFeature -Online -FeatureName $f -ErrorAction SilentlyContinue
        if ($o -and $o.State -eq 'Enabled') {
            Write-Log "  Desactivando característica: $f"
            Disable-WindowsOptionalFeature -Online -FeatureName $f -NoRestart -ErrorAction SilentlyContinue | Out-Null
        }
    }
    Write-Log '  Algunos cambios pueden requerir reiniciar la PC.'
}

# Menú Inicio: guarda una copia de los anclados y los borra (Windows los regenera según la política)
function Get-StartMenuPaths {
    $dir = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\LocalState'
    $bk  = Join-Path $script:AppDir 'start-backup'
    return @($dir, $bk)
}
function Clear-StartMenuPins {
    $dir, $bk = Get-StartMenuPaths
    New-Item $bk -ItemType Directory -Force | Out-Null
    foreach ($f in 'start.bin', 'start2.bin') {
        $src = Join-Path $dir $f
        if (Test-Path $src) {
            if (-not (Test-Path (Join-Path $bk $f))) { Copy-Item $src $bk -Force }   # no pisar la primera copia
            Remove-Item $src -Force -ErrorAction SilentlyContinue
        }
    }
    Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue
}
function Restore-StartMenuPins {
    $dir, $bk = Get-StartMenuPaths
    foreach ($f in 'start.bin', 'start2.bin') {
        $src = Join-Path $bk $f
        if (Test-Path $src) { Copy-Item $src $dir -Force }
    }
    Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue
}

# ---------- Recomendaciones de la Store en la búsqueda (mismo método que WinUtil de Chris Titus, licencia MIT) ----------
# Niega crear archivos en la carpeta LocalState de la Store y niega todo sobre los catálogos store*.db.
# Los permisos originales quedan guardados en el registro para poder deshacer.
$script:StoreSearchState = 'HKCU:\Software\NurOptimizador\StoreSearch'

function Get-StoreDataPath { return (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsStore_8wekyb3d8bbwe\LocalState') }

# Escribe solo la lista de permisos (DACL), sin tocar dueño ni auditoría
function Set-StoreAcl([string]$Path, $Acl) {
    if ($Acl -is [System.Security.AccessControl.DirectorySecurity]) { $item = [System.IO.DirectoryInfo]::new($Path) }
    else { $item = [System.IO.FileInfo]::new($Path) }
    $item.SetAccessControl($Acl)
}

function Disable-StoreSearch {
    $data = Get-StoreDataPath
    if (-not (Test-Path -LiteralPath $data)) { throw 'No se encontró la carpeta de la Microsoft Store. Abrí la Store una vez y probá de nuevo.' }
    Stop-Process -Name 'WinStore.App' -Force -ErrorAction SilentlyContinue
    if (-not (Test-Path $script:StoreSearchState)) { New-Item -Path $script:StoreSearchState -Force | Out-Null }
    $section  = [System.Security.AccessControl.AccessControlSections]::Access
    $everyone = [System.Security.Principal.SecurityIdentifier]::new('S-1-1-0')

    # Primero la carpeta ('.'), así no se crean catálogos nuevos mientras se bloquean los que ya están
    $names = @('.') + @(Get-ChildItem -LiteralPath $data -File -Force -Filter 'store*.db' | ForEach-Object { $_.Name })
    foreach ($name in $names) {
        if ($name -eq '.') { $path = $data; $rights = [System.Security.AccessControl.FileSystemRights]::WriteData }
        else { $path = Join-Path $data $name; $rights = [System.Security.AccessControl.FileSystemRights]::FullControl }
        $acl = Get-Acl -LiteralPath $path -ErrorAction Stop
        $blocked = $acl.GetAccessRules($true, $false, [System.Security.Principal.SecurityIdentifier]) | Where-Object {
            $_.AccessControlType -eq 'Deny' -and $_.IdentityReference -eq $everyone -and ($_.FileSystemRights -band $rights) -eq $rights
        }
        if ($blocked) { continue }
        # Se guarda el original ANTES de cambiarlo
        $original = $acl.GetSecurityDescriptorSddlForm($section)
        New-ItemProperty -LiteralPath $script:StoreSearchState -Name $name -Value $original -PropertyType String -Force -ErrorAction Stop | Out-Null
        $acl.AddAccessRule([System.Security.AccessControl.FileSystemAccessRule]::new($everyone, $rights, 'Deny'))
        Set-StoreAcl $path $acl
    }
    Stop-Process -Name SearchHost, SearchApp -Force -ErrorAction SilentlyContinue   # la búsqueda guarda resultados en memoria; Windows la vuelve a abrir sola
    Write-Log "  Recomendaciones de la Store bloqueadas (catálogos encontrados: $($names.Count - 1))."
}

function Enable-StoreSearch {
    if (-not (Test-Path $script:StoreSearchState)) { return }
    Stop-Process -Name 'WinStore.App' -Force -ErrorAction SilentlyContinue
    $data    = Get-StoreDataPath
    $section = [System.Security.AccessControl.AccessControlSections]::Access
    $key     = Get-Item -Path $script:StoreSearchState
    foreach ($name in @($key.GetValueNames())) {
        if ($name -eq '.') { $path = $data } else { $path = Join-Path $data $name }
        if (Test-Path -LiteralPath $path) {
            $acl = Get-Acl -LiteralPath $path -ErrorAction Stop
            $acl.SetSecurityDescriptorSddlForm([string]$key.GetValue($name), $section)
            Set-StoreAcl $path $acl
        }
        Remove-ItemProperty -Path $script:StoreSearchState -Name $name -ErrorAction Stop
    }
    Stop-Process -Name SearchHost, SearchApp -Force -ErrorAction SilentlyContinue   # la búsqueda guarda resultados en memoria; Windows la vuelve a abrir sola
    Write-Log '  Permisos de la Store restaurados.'
}

function Test-StoreSearchDisabled {
    $data = Get-StoreDataPath
    if (-not (Test-Path -LiteralPath $data)) { return $false }
    $rights = [System.Security.AccessControl.FileSystemRights]::WriteData
    $deny = (Get-Acl -LiteralPath $data).GetAccessRules($true, $false, [System.Security.Principal.SecurityIdentifier]) | Where-Object {
        $_.AccessControlType -eq 'Deny' -and $_.IdentityReference.Value -eq 'S-1-1-0' -and ($_.FileSystemRights -band $rights) -eq $rights
    }
    return [bool]$deny
}

# Flecha de accesos directos: se reemplaza por un ícono transparente propio, en C:\Windows\blank.ico (como Winhance).
# Detalle importante: si la imagen queda con todos los píxeles en alfa 0, Windows puede entender que "no tiene canal alfa"
# y dibujarla como un cuadrado negro. Un solo píxel con alfa 1 no alcanza: se pierde al reescalar el ícono.
# Por eso TODOS los píxeles van en negro con alfa 1 (invisible), en bitmaps de 32 bits con la máscara AND en "transparente".
function New-BlankIcon([string]$Path) {
    $sizes  = 16, 20, 24, 32, 40, 48, 64, 96, 128, 256
    $images = @()
    foreach ($sz in $sizes) {
        $pix = [byte[]]::new($sz * $sz * 4)
        for ($i = 3; $i -lt $pix.Length; $i += 4) { $pix[$i] = 1 }  # alfa 1 en todos los píxeles
        $row  = [int]([math]::Ceiling($sz / 32.0) * 4)
        $mask = [byte[]]::new($row * $sz)
        for ($i = 0; $i -lt $mask.Length; $i++) { $mask[$i] = 255 }  # máscara AND: todo transparente
        $ms = New-Object System.IO.MemoryStream
        $w  = New-Object System.IO.BinaryWriter($ms)
        $w.Write([uint32]40); $w.Write([int32]$sz); $w.Write([int32]($sz * 2))
        $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]0); $w.Write([uint32]($pix.Length + $mask.Length))
        $w.Write([int32]0); $w.Write([int32]0); $w.Write([uint32]0); $w.Write([uint32]0)
        $w.Write([byte[]]$pix); $w.Write([byte[]]$mask)
        $images += ,($ms.ToArray())
        $ms.Dispose()
    }
    $out = New-Object System.IO.MemoryStream
    $bw  = New-Object System.IO.BinaryWriter($out)
    $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$sizes.Count)           # cabecera ICO
    $offset = 6 + 16 * $sizes.Count
    for ($i = 0; $i -lt $sizes.Count; $i++) {
        $dim = if ($sizes[$i] -ge 256) { 0 } else { $sizes[$i] }                           # 0 significa 256
        $bw.Write([byte]$dim); $bw.Write([byte]$dim); $bw.Write([byte]0); $bw.Write([byte]0)
        $bw.Write([uint16]1); $bw.Write([uint16]32)
        $bw.Write([uint32]$images[$i].Length); $bw.Write([uint32]$offset)
        $offset += $images[$i].Length
    }
    foreach ($img in $images) { $bw.Write([byte[]]$img) }
    [System.IO.File]::WriteAllBytes($Path, $out.ToArray())
}

# Verifica el .ico: cada imagen tiene que ser un bitmap de 32 bits y casi transparente (alfa 1)
function Test-BlankIcon([string]$Path) {
    $b = [System.IO.File]::ReadAllBytes($Path)
    if ($b.Length -lt 22) { return $false }
    if ([BitConverter]::ToUInt16($b, 0) -ne 0 -or [BitConverter]::ToUInt16($b, 2) -ne 1) { return $false }   # cabecera ICO
    $count = [int][BitConverter]::ToUInt16($b, 4)
    if ($count -lt 1) { return $false }
    for ($i = 0; $i -lt $count; $i++) {
        $e   = 6 + 16 * $i
        $len = [int][BitConverter]::ToUInt32($b, $e + 8)
        $off = [int][BitConverter]::ToUInt32($b, $e + 12)
        if ($len -le 40 -or ($off + $len) -gt $b.Length) { return $false }                                    # entrada dentro del archivo
        if ([BitConverter]::ToUInt32($b, $off) -ne 40 -or [BitConverter]::ToUInt16($b, $off + 14) -ne 32) { return $false }
        $w = [BitConverter]::ToInt32($b, $off + 4)
        $h = [int]([BitConverter]::ToInt32($b, $off + 8) / 2)
        $idx = $off + 40 + ((([int]($h / 2)) * $w + [int]($w / 2)) * 4) + 3
        if ($idx -ge $b.Length -or $b[$idx] -ne 1) { return $false }                                          # píxel central
    }
    return $true
}
function Hide-ShortcutArrow {
    $ico = Join-Path $env:SystemRoot 'blank.ico'
    New-BlankIcon $ico

    # Verificación: el ícono tiene que ser válido y transparente ANTES de tocar el registro
    if (-not (Test-BlankIcon $ico)) { throw 'El ícono transparente no se generó bien. No se cambió nada.' }
    Write-Log "  Ícono transparente verificado ($ico)."

    $key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Shell Icons'
    if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
    Set-ItemProperty -Path $key -Name '29' -Value $ico -Type String -Force
    Restart-Explorer -ClearIconCache
}
function Show-ShortcutArrow {
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Shell Icons' -Name '29' -ErrorAction SilentlyContinue
    Restart-Explorer -ClearIconCache
}
function Test-ShortcutArrowHidden {
    $v = (Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Shell Icons' -Name '29' -ErrorAction SilentlyContinue).'29'
    return [bool]($v -and ($v -eq (Join-Path $env:SystemRoot 'blank.ico')) -and (Test-Path $v))
}

# ---------- Efectos visuales: aplicar en vivo (como la ventana "Opciones de rendimiento") ----------
if (-not ('NurSpi' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class NurSpi {
    [StructLayout(LayoutKind.Sequential)]
    struct ANIMATIONINFO { public uint cbSize; public int iMinAnimate; }
    [DllImport("user32.dll", SetLastError = true)]
    static extern bool SystemParametersInfo(uint action, uint param, IntPtr data, uint flags);
    [DllImport("user32.dll", SetLastError = true)]
    static extern bool SystemParametersInfo(uint action, uint param, ref ANIMATIONINFO data, uint flags);
    const uint SAVE = 0x01 | 0x02;   // SPIF_UPDATEINIFILE | SPIF_SENDCHANGE
    // acciones cuyo valor va en pvParam
    public static bool SetData(uint action, bool on) { return SystemParametersInfo(action, 0, new IntPtr(on ? 1 : 0), SAVE); }
    // acciones cuyo valor va en uiParam
    public static bool SetParam(uint action, bool on) { return SystemParametersInfo(action, on ? 1u : 0u, IntPtr.Zero, SAVE); }
    public static bool SetMinAnimate(bool on) {
        ANIMATIONINFO ai = new ANIMATIONINFO(); ai.cbSize = 8; ai.iMinAnimate = on ? 1 : 0;
        return SystemParametersInfo(0x0049, 8, ref ai, SAVE);
    }
}
'@
}

function Test-MaskBit($Mask, [int]$Index, [int]$Bit) {
    return [bool]($Mask[$Index] -band $Bit)
}

# Lee lo que hay en el registro y lo aplica a la sesión actual (sirve para aplicar y para revertir)
function Update-VisualEffectsLive {
    $d    = Get-ItemProperty 'HKCU:\Control Panel\Desktop' -ErrorAction SilentlyContinue
    $wm   = Get-ItemProperty 'HKCU:\Control Panel\Desktop\WindowMetrics' -ErrorAction SilentlyContinue
    $mask = [byte[]]$d.UserPreferencesMask
    if ($mask -and $mask.Length -ge 5) {
        [void][NurSpi]::SetData(0x1007, (Test-MaskBit $mask 0 0x08))   # desplazamiento suave de cuadros de lista
        [void][NurSpi]::SetData(0x1005, (Test-MaskBit $mask 0 0x04))   # deslizar cuadros combinados
        [void][NurSpi]::SetData(0x1003, (Test-MaskBit $mask 0 0x02))   # atenuar/deslizar menús
        [void][NurSpi]::SetData(0x101B, (Test-MaskBit $mask 1 0x20))   # sombra bajo el puntero
        [void][NurSpi]::SetData(0x1017, (Test-MaskBit $mask 1 0x08))   # atenuar/deslizar tooltips
        [void][NurSpi]::SetData(0x1015, (Test-MaskBit $mask 1 0x04))   # atenuar elementos tras hacer clic
        [void][NurSpi]::SetData(0x1025, (Test-MaskBit $mask 2 0x04))   # sombras bajo las ventanas
        [void][NurSpi]::SetData(0x1043, (Test-MaskBit $mask 4 0x02))   # animar controles dentro de ventanas
    }
    [void][NurSpi]::SetParam(0x0025, ($d.DragFullWindows -eq '1'))     # contenido de la ventana al arrastrar
    [void][NurSpi]::SetParam(0x004B, ($d.FontSmoothing -ne '0'))       # suavizar bordes de fuentes
    [void][NurSpi]::SetMinAnimate(($wm.MinAnimate -eq '1'))            # animar al minimizar/maximizar
    Write-Log '  Efectos aplicados a la sesión actual.'
    Restart-Explorer
}

# Compara por lo que importa (no por los bytes exactos de la máscara, que Windows puede reescribir)
function Test-VisualEffects {
    $d  = Get-ItemProperty 'HKCU:\Control Panel\Desktop' -ErrorAction SilentlyContinue
    $wm = Get-ItemProperty 'HKCU:\Control Panel\Desktop\WindowMetrics' -ErrorAction SilentlyContinue
    $a  = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -ErrorAction SilentlyContinue
    $m  = [byte[]]$d.UserPreferencesMask
    if (-not $m -or $m.Length -lt 5) { return $false }
    if (($m[0] -band 0x0E) -ne 0 -or ($m[1] -band 0x2C) -ne 0 -or ($m[2] -band 0x04) -ne 0 -or ($m[4] -band 0x02) -ne 0) { return $false }
    return ($d.DragFullWindows -eq '1' -and $d.FontSmoothing -eq '2' -and $wm.MinAnimate -eq '0' -and
            $a.ListviewAlphaSelect -eq 1 -and $a.IconsOnly -eq 0 -and $a.ListviewShadow -eq 0 -and $a.TaskbarAnimations -eq 0)
}

# ---------- Reinicio del Explorador ----------
$script:DeferExplorer     = $false   # en un lote (modo rápido) se pospone y se hace una sola vez al final
$script:ExplorerPending   = $false
$script:IconCachePending  = $false

function Invoke-ExplorerRestart {
    $clear = $script:IconCachePending
    $script:ExplorerPending  = $false
    $script:IconCachePending = $false
    Write-Log '  Reiniciando el Explorador...'
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    if ($clear) {
        Remove-Item "$env:LOCALAPPDATA\IconCache.db" -Force -ErrorAction SilentlyContinue
        Remove-Item "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\iconcache_*.db" -Force -ErrorAction SilentlyContinue
    }
    # Windows relanza el shell solo. Si en 10 segundos no volvió, lo lanzamos nosotros.
    $deadline = (Get-Date).AddSeconds(10)
    do { Start-Sleep -Milliseconds 400 } while (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline)
    if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
    if ($clear) {
        # le pide a Windows que vuelva a dibujar los íconos
        Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\ie4uinit.exe') -ArgumentList '-show' -WindowStyle Hidden -ErrorAction SilentlyContinue
    }
}

function Restart-Explorer {
    param([switch]$ClearIconCache)
    if ($ClearIconCache) { $script:IconCachePending = $true }
    if ($script:DeferExplorer) { $script:ExplorerPending = $true; return }
    Invoke-ExplorerRestart
}

# ---------- Widgets ----------
# Ocultar el botón por registro/política no alcanza en las versiones nuevas de Windows 11 (sale "acceso denegado").
# Lo que sí funciona es desinstalar el paquete de Widgets, como hace WinUtil.
function Remove-Widgets {
    Write-Log '  Quitando Widgets...'
    Get-Process -Name 'Widgets', 'WidgetService' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    foreach ($n in 'MicrosoftWindows.Client.WebExperience', 'Microsoft.WidgetsPlatformRuntime') {
        $p = Get-AppxPackage -AllUsers -Name $n -ErrorAction SilentlyContinue
        if ($p) {
            $p | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
            Write-Log "  Quitado: $n"
        }
    }
    try { Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name TaskbarDa -Type DWord -Value 0 -ErrorAction Stop } catch { }
}
function Restore-Widgets {
    try { Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name TaskbarDa -Type DWord -Value 1 -ErrorAction Stop } catch { }
    if (Test-WingetWorks) {
        Write-Log '  Reinstalando Widgets (Windows Web Experience Pack)...'
        Invoke-Winget install --id 9MSSGKG348SP --source msstore --silent --accept-package-agreements --accept-source-agreements | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Log '  No se pudo reinstalar solo: instalá "Windows Web Experience Pack" desde la Microsoft Store.' }
        Remove-WingetSourcePackage
    }
    else { Write-Log '  Para recuperar Widgets, instalá "Windows Web Experience Pack" desde la Microsoft Store.' }
}

# ---------- Microsoft Edge ----------
function Test-EdgeInstalled {
    foreach ($b in "${env:ProgramFiles(x86)}", $env:ProgramFiles) {
        if ($b -and (Test-Path (Join-Path $b 'Microsoft\Edge\Application\msedge.exe'))) { return $true }
    }
    return $false
}

# Comando de desinstalación de Edge: el que Windows guarda en el registro (lleva --msedge --channel=stable) o, si no está, el setup.exe de la carpeta
function Get-EdgeUninstallCommand {
    $k  = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge'
    $us = (Get-ItemProperty -Path $k -Name UninstallString -ErrorAction SilentlyContinue).UninstallString
    if ($us) { return $us }
    $roots = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application", "$env:ProgramFiles\Microsoft\Edge\Application") | Where-Object { Test-Path $_ }
    $st = @($roots | ForEach-Object { Get-ChildItem $_ -Recurse -Filter setup.exe -ErrorAction SilentlyContinue | Where-Object { $_.DirectoryName -like '*\Installer' } }) |
          Sort-Object FullName -Descending | Select-Object -First 1
    if ($st) { return ('"{0}" --uninstall --msedge --channel=stable --system-level --verbose-logging' -f $st.FullName) }
    return $null
}

# Corre el desinstalador con --force-uninstall y devuelve su código de salida
function Invoke-EdgeSetup {
    $cmd = Get-EdgeUninstallCommand
    if (-not $cmd) { Write-Log '    No encontré el desinstalador de Edge.'; return -1 }
    if ($cmd -notmatch '--force-uninstall') { $cmd += ' --force-uninstall' }
    $p = Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\cmd.exe') -ArgumentList '/c', ('"' + $cmd + '"') -Wait -PassThru -WindowStyle Hidden
    Start-Sleep -Seconds 2
    Write-Log "    El desinstalador terminó con código $($p.ExitCode)."
    return $p.ExitCode
}

# Truco conocido: el desinstalador de Edge se deja usar si existe el viejo MicrosoftEdge.exe en SystemApps
function Invoke-EdgeSetupWithLegacyStub {
    $dir  = Join-Path $env:SystemRoot 'SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe'
    $exe  = Join-Path $dir 'MicrosoftEdge.exe'
    $made = -not (Test-Path $dir)
    try {
        if ($made) { New-Item -Path $dir -ItemType Directory -Force -ErrorAction Stop | Out-Null }
        if (-not (Test-Path $exe)) { New-Item -Path $exe -ItemType File -Force -ErrorAction Stop | Out-Null }
        [void](Invoke-EdgeSetup)
    }
    finally {
        Remove-Item $exe -Force -ErrorAction SilentlyContinue
        if ($made) { Remove-Item $dir -Force -ErrorAction SilentlyContinue }
    }
}

# Política regional de Windows: es la que habilita "Desinstalar Edge" en la Unión Europea.
# Es un archivo protegido del sistema: se hace copia de seguridad y SIEMPRE se restaura después.
function Get-EdgeRegionPolicyFile { return (Join-Path $env:SystemRoot 'System32\IntegratedServicesRegionPolicySet.json') }

function Enable-EdgeUninstallRegionPolicy {
    $f = Get-EdgeRegionPolicyFile
    if (-not (Test-Path $f)) { Write-Log '    Este Windows no tiene IntegratedServicesRegionPolicySet.json.'; return $false }
    $bkDir = Join-Path $env:ProgramData 'NurOptimizador'
    New-Item $bkDir -ItemType Directory -Force | Out-Null
    $bk = Join-Path $bkDir 'IntegratedServicesRegionPolicySet.json.bak'
    & takeown.exe /f $f 2>&1 | Out-Null
    & icacls.exe $f /grant '*S-1-5-32-544:(F)' 2>&1 | Out-Null     # grupo Administradores por SID: funciona en cualquier idioma de Windows
    if (-not (Test-Path $bk)) { Copy-Item $f $bk -Force }
    $json   = (Get-Content $f -Raw -Encoding UTF8) | ConvertFrom-Json
    $region = (Get-ItemProperty 'HKCU:\Control Panel\International\Geo' -ErrorAction SilentlyContinue).Name
    $changed = $false
    foreach ($pol in $json.policies) {
        $label = "$($pol.'$comment') $($pol.name)"
        if ($label -match 'Edge' -and $label -match 'uninstall') {
            $pol.defaultState = 'enabled'
            if ($region -and $pol.conditions.region.enabled -and ($pol.conditions.region.enabled -notcontains $region)) {
                $pol.conditions.region.enabled += $region
            }
            $changed = $true
        }
    }
    if (-not $changed) { Write-Log '    No encontré la política "Edge is uninstallable" (Windows cambió el formato del archivo).'; return $false }
    [System.IO.File]::WriteAllText($f, ($json | ConvertTo-Json -Depth 32), (New-Object System.Text.UTF8Encoding $false))   # sin BOM
    Write-Log '    Política regional habilitada (se restaura al terminar).'
    return $true
}

function Restore-EdgeRegionPolicy {
    $f  = Get-EdgeRegionPolicyFile
    $bk = Join-Path $env:ProgramData 'NurOptimizador\IntegratedServicesRegionPolicySet.json.bak'
    if (Test-Path $bk) { Copy-Item $bk $f -Force -ErrorAction SilentlyContinue }
    & icacls.exe $f /setowner 'NT SERVICE\TrustedInstaller' 2>&1 | Out-Null
    & icacls.exe $f /reset 2>&1 | Out-Null
    Write-Log '    Archivo de política regional restaurado.'
}

function Remove-EdgeCore {
    if (-not (Test-EdgeInstalled)) { Write-Log '  Edge no está instalado.'; return }
    $guid = '{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}'          # Microsoft Edge (canal estable)
    $pol  = 'HKLM:\SOFTWARE\Policies\Microsoft\EdgeUpdate'
    Write-Log '  Cerrando Edge (incluido el arranque anticipado)...'
    Get-Process -Name msedge, MicrosoftEdgeUpdate -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

    Write-Log '  Intento 1: desinstalador de Edge...'
    [void](Invoke-EdgeSetup)

    if (Test-EdgeInstalled) {
        Write-Log '  Intento 2: truco del Edge heredado...'
        try { Invoke-EdgeSetupWithLegacyStub } catch { Write-Log "    No se pudo preparar el truco: $($_.Exception.Message)" }
    }

    if (Test-EdgeInstalled) {
        Write-Log '  Intento 3: política de Edge Update...'
        if (-not (Test-Path $pol)) { New-Item -Path $pol -Force | Out-Null }
        Set-ItemProperty -Path $pol -Name "Uninstall$guid" -Value 1 -Type DWord -Force
        $mu = "${env:ProgramFiles(x86)}\Microsoft\EdgeUpdate\MicrosoftEdgeUpdate.exe"
        if (Test-Path $mu) { Start-Process -FilePath $mu -ArgumentList '/ua', '/installsource', 'scheduler' -Wait -WindowStyle Hidden; Start-Sleep -Seconds 5 }
        Remove-ItemProperty -Path $pol -Name "Uninstall$guid" -ErrorAction SilentlyContinue
    }

    if (Test-EdgeInstalled) {
        Write-Log '  Intento 4: política regional de Windows (la de la Unión Europea)...'
        $patched = $false
        try { $patched = [bool](Enable-EdgeUninstallRegionPolicy | Select-Object -Last 1) }
        catch { Write-Log "    No se pudo preparar la política regional: $($_.Exception.Message)" }
        if ($patched) {
            try {
                Set-ItemProperty -Path 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge' -Name NoRemove -Value 0 -Type DWord -ErrorAction SilentlyContinue
                Get-Process -Name msedge -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
                [void](Invoke-EdgeSetup)
                if ((Test-EdgeInstalled) -and (Test-WingetWorks)) {
                    Write-Log '    Probando también con winget...'
                    Invoke-Winget uninstall --id Microsoft.Edge --silent --force --accept-source-agreements | Out-Null
                    Remove-WingetSourcePackage
                    Start-Sleep -Seconds 3
                }
            }
            finally { Restore-EdgeRegionPolicy }
        }
    }

    if (Test-EdgeInstalled) {
        throw 'Windows protege Edge y no dejó quitarlo con ninguno de los 4 métodos (mirá los códigos en el Registro).'
    }

    # Quitado: que no vuelva solo. No se toca InstallDefault para no bloquear el runtime de WebView2.
    if (-not (Test-Path $pol)) { New-Item -Path $pol -Force | Out-Null }
    Set-ItemProperty -Path $pol -Name "Install$guid" -Value 0 -Type DWord -Force
    $upd = 'HKLM:\SOFTWARE\Microsoft\EdgeUpdate'
    if (-not (Test-Path $upd)) { New-Item -Path $upd -Force | Out-Null }
    Set-ItemProperty -Path $upd -Name 'DoNotUpdateToEdgeWithChromium' -Value 1 -Type DWord -Force
    Write-Log '  Edge desinstalado. Se bloqueó su reinstalación automática.'
}

# Si "Desactivar Microsoft Edge" estaba activo, sus servicios, tareas y política de actualización estorban al desinstalar:
# se habilitan solo durante la desinstalación y, si Edge no se pudo quitar, se vuelven a dejar como estaban.
function Remove-Edge {
    if (-not (Test-EdgeInstalled)) { Write-Log '  Edge no está instalado.'; return }
    $guid = '{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}'
    $pol  = 'HKLM:\SOFTWARE\Policies\Microsoft\EdgeUpdate'
    $pname = "Update$guid"
    $prevPol = (Get-ItemProperty -Path $pol -Name $pname -ErrorAction SilentlyContinue).$pname
    $prevSvc = @{}
    foreach ($n in 'edgeupdate', 'edgeupdatem') {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if ($s) { $prevSvc[$n] = [string]$s.StartType; if ($s.StartType -eq 'Disabled') { Set-Service -Name $n -StartupType Manual -ErrorAction SilentlyContinue } }
    }
    $prevTasks = @(Get-ScheduledTask -TaskName 'MicrosoftEdgeUpdate*' -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Disabled' })
    if ($prevTasks.Count -gt 0) { Enable-EdgeUpdateTasks }
    if ($null -ne $prevPol) { Remove-ItemProperty -Path $pol -Name $pname -ErrorAction SilentlyContinue }
    try { Remove-EdgeCore }
    finally {
        if (Test-EdgeInstalled) {
            if ($null -ne $prevPol) { Set-ItemProperty -Path $pol -Name $pname -Value $prevPol -Type DWord -Force -ErrorAction SilentlyContinue }
            foreach ($n in $prevSvc.Keys) { Set-Service -Name $n -StartupType $prevSvc[$n] -ErrorAction SilentlyContinue }
            foreach ($t in $prevTasks) { Disable-ScheduledTask -InputObject $t -ErrorAction SilentlyContinue | Out-Null }
        }
    }
}

function Disable-EdgeUpdateTasks {
    Get-ScheduledTask -TaskName 'MicrosoftEdgeUpdate*' -ErrorAction SilentlyContinue | ForEach-Object {
        Disable-ScheduledTask -InputObject $_ -ErrorAction SilentlyContinue | Out-Null
        Write-Log "  Tarea $($_.TaskName): desactivada"
    }
}
function Enable-EdgeUpdateTasks {
    Get-ScheduledTask -TaskName 'MicrosoftEdgeUpdate*' -ErrorAction SilentlyContinue | ForEach-Object {
        Enable-ScheduledTask -InputObject $_ -ErrorAction SilentlyContinue | Out-Null
    }
}

function Invoke-EdgeRemovalWithRetry {
    for ($attempt = 1; $attempt -le 2; $attempt++) {
        if (-not (Test-EdgeInstalled)) { return $true }
        if ($attempt -eq 2) {
            Write-Log '  Edge sigue instalado: reintentando quitarlo automáticamente (2.º intento)...'
            $script:WzProgText.Text = 'Reintentando quitar Microsoft Edge (2 de 2)...'
            Update-UI
        }
        try {
            Remove-Edge
        }
        catch {
            Write-Log "  Intento $attempt fallido al quitar Edge: $($_.Exception.Message)"
        }
        if (-not (Test-EdgeInstalled)) {
            if ($attempt -eq 2) { Write-Log '  Edge se quitó en el segundo intento.' }
            return $true
        }
    }
    Write-Log '  No se pudo quitar Microsoft Edge tras 2 intentos.'
    return $false
}

# ---------- Google Chrome ----------
function Test-ChromeInstalled {
    $files = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe")
    foreach ($f in $files) { if (Test-Path $f) { return $true } }
    foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe') {
        if (Test-Path $k) { return $true }
    }
    return $false
}

# winget puede existir como acceso directo y aun así no arrancar ("no se puede iniciar la aplicación")
function Test-WingetWorks {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { return $false }
    try { $null = & winget --version 2>&1; return ($LASTEXITCODE -eq 0) }
    catch { return $false }
}

# ---------- winget: dejar todo como estaba ----------
# La primera vez que se usa, winget instala en el perfil del usuario el paquete "Windows Package Manager Source (winget)"
# (un índice de unos 9 MB que aparece en Configuración > Aplicaciones). Todo uso de winget pasa por Invoke-Winget, que
# anota que se usó, y Remove-WingetSourcePackage lo quita después. Si en esta sesión no se usó winget, no hace nada.
$script:WingetUsed = $false

function Invoke-Winget {
    $script:WingetUsed = $true
    & winget @args
    $code = $LASTEXITCODE
    $global:LASTEXITCODE = $code   # quien llama lee $LASTEXITCODE para saber cómo terminó
}

function Remove-WingetSourcePackage {
    if (-not $script:WingetUsed) { return }
    try {
        foreach ($p in @(Get-AppxPackage -Name '*Winget.Source*' -ErrorAction SilentlyContinue)) {
            Remove-AppxPackage -Package $p.PackageFullName -ErrorAction Stop
            Write-Log "  winget: se quitó el paquete de fuentes ($($p.Name))."
        }
        $script:WingetUsed = $false   # solo se da por limpio si no hubo error: si falló, se reintenta en el próximo punto de limpieza
    }
    catch { Write-Log "  winget: no se pudo quitar el paquete de fuentes: $($_.Exception.Message)" }
}

# Descarga un archivo mostrando avance y sin congelar la ventana
function Save-WebFile([string]$Url, [string]$Path) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Remove-Item $Path -Force -ErrorAction SilentlyContinue
    $wc = New-Object System.Net.WebClient
    try {
        $task = $wc.DownloadFileTaskAsync($Url, $Path)
        $last = 0
        while (-not $task.IsCompleted) {
            Start-Sleep -Milliseconds 400
            if ($script:UiReady) { Update-UI }
            if (Test-Path $Path) {
                $mb = [int]((Get-Item $Path).Length / 1MB)
                if ($mb -ge ($last + 20)) { Write-Log "    Descargado: $mb MB"; $last = $mb }
            }
        }
        if ($task.IsFaulted) { throw $task.Exception.InnerException }
    }
    finally { $wc.Dispose() }
}

# ---------- Detección de programas ----------
function Test-BraveInstalled {
    $files = @("$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe", "${env:ProgramFiles(x86)}\BraveSoftware\Brave-Browser\Application\brave.exe", "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\Application\brave.exe")
    foreach ($f in $files) { if (Test-Path $f) { return $true } }
    foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\brave.exe', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\brave.exe') {
        if (Test-Path $k) { return $true }
    }
    return $false
}
function Test-DiscordInstalled {
    if (Test-Path "$env:LOCALAPPDATA\Discord\Update.exe") { return $true }
    return [bool](Get-ChildItem "$env:LOCALAPPDATA\Discord\app-*\Discord.exe" -ErrorAction SilentlyContinue)
}
function Test-SteamInstalled {
    foreach ($f in "${env:ProgramFiles(x86)}\Steam\steam.exe", "$env:ProgramFiles\Steam\steam.exe") { if (Test-Path $f) { return $true } }
    return (Test-Path 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam')
}
function Test-EpicInstalled {
    foreach ($f in "${env:ProgramFiles(x86)}\Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe", "${env:ProgramFiles(x86)}\Epic Games\Launcher\Portal\Binaries\Win32\EpicGamesLauncher.exe") {
        if (Test-Path $f) { return $true }
    }
    return $false
}

# ---------- Catálogo: navegadores y programas opcionales (direcciones oficiales de cada fabricante) ----------
$script:AppCatalog = @(
    @{ Id = 'Chrome'; Name = 'Google Chrome'; Group = 'Navegadores'; Winget = 'Google.Chrome'; Detect = { Test-ChromeInstalled }
       Description = 'El navegador de Google. Se instala para todos los usuarios y se actualiza solo.'
       Installers = @(
           @{ Url = 'https://dl.google.com/tag/s/dl/chrome/install/googlechromestandaloneenterprise64.msi'; File = 'googlechromestandaloneenterprise64.msi'; Type = 'msi'; Args = @('ALLUSERS=1', 'NOGOOGLEUPDATEPING=1') },
           @{ Url = 'https://dl.google.com/chrome/direct/ChromeStandaloneSetup64.exe'; File = 'ChromeStandaloneSetup64.exe'; Type = 'exe'; Args = @('/silent', '/install') }
       ) },
    @{ Id = 'Brave'; Name = 'Brave'; Group = 'Navegadores'; Winget = 'Brave.Brave'; Detect = { Test-BraveInstalled }
       Description = 'Navegador basado en Chromium con bloqueo de anuncios y rastreadores incluido. Instalador completo de unos 160 MB.'
       Installers = @(
           @{ Url = 'https://github.com/brave/brave-browser/releases/latest/download/BraveBrowserStandaloneSetup.exe'; File = 'BraveBrowserStandaloneSetup.exe'; Type = 'exe'; Args = @('/silent', '/install') }
       ) },
    @{ Id = 'Discord'; Name = 'Discord'; Group = 'Programas opcionales'; Winget = 'Discord.Discord'; Detect = { Test-DiscordInstalled }
       Description = 'Chat de voz y texto. Se instala solo para tu usuario. Si el instalador no acepta el modo silencioso, se abre su ventana normal.'
       Installers = @(
           @{ Url = 'https://discord.com/api/downloads/distributions/app/installers/latest?channel=stable&platform=win&arch=x64'; File = 'DiscordSetup.exe'; Type = 'exe'; Args = @('-s') },
           @{ Url = 'https://discord.com/api/downloads/distributions/app/installers/latest?channel=stable&platform=win&arch=x64'; File = 'DiscordSetup.exe'; Type = 'exe'; Args = @() }
       ) },
    @{ Id = 'Steam'; Name = 'Steam'; Group = 'Programas opcionales'; Winget = 'Valve.Steam'; Detect = { Test-SteamInstalled }
       Description = 'La tienda y biblioteca de juegos de Valve.'
       Installers = @(
           @{ Url = 'https://cdn.cloudflare.steamstatic.com/client/installer/SteamSetup.exe'; File = 'SteamSetup.exe'; Type = 'exe'; Args = @('/S') }
       ) },
    @{ Id = 'Epic'; Name = 'Epic Games Launcher'; Group = 'Programas opcionales'; Winget = 'EpicGames.EpicGamesLauncher'; Detect = { Test-EpicInstalled }
       Description = 'La tienda y el lanzador de juegos de Epic (Fortnite, juegos gratis de cada semana).'
       Installers = @(
           @{ Url = 'https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncherInstaller.msi'; File = 'EpicGamesLauncherInstaller.msi'; Type = 'msi'; Args = @() }
       ) }
)

# Instala un programa del catálogo: winget (si funciona) y, si no, descarga directa del fabricante. Devuelve $true/$false
function Install-App($App) {
    Write-Log "Instalando $($App.Name)..."
    if ($App.Winget -and (Test-WingetWorks)) {
        try {
            Write-Log '  Probando con winget...'
            Invoke-Winget install -e --id $App.Winget --silent --accept-package-agreements --accept-source-agreements | Out-Null
            if (& $App.Detect) { Write-Log "  $($App.Name) instalado (winget)."; return $true }
            Write-Log "    winget no pudo instalarlo (código $LASTEXITCODE)."
        }
        catch { Write-Log "    winget falló: $($_.Exception.Message)" }
    }
    elseif ($App.Winget) { Write-Log '  winget no está disponible o no arranca en este equipo: se usa la descarga directa.' }

    $downloaded = @{}
    foreach ($inst in $App.Installers) {
        try {
            $file = Join-Path $env:TEMP $inst.File
            if (-not $downloaded.ContainsKey($inst.Url)) {
                Write-Log "  Descargando el instalador de $($App.Name)..."
                Save-WebFile $inst.Url $file
                $downloaded[$inst.Url] = $file
            }
            Write-Log '  Instalando...'
            if ($inst.Type -eq 'msi') {
                $argList = @('/i', ('"' + $file + '"')) + @($inst.Args) + @('/qn', '/norestart')
                $p = Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\msiexec.exe') -ArgumentList $argList -Wait -PassThru
            }
            elseif (@($inst.Args).Count -gt 0) { $p = Start-Process -FilePath $file -ArgumentList $inst.Args -Wait -PassThru }
            else { $p = Start-Process -FilePath $file -Wait -PassThru }
            Write-Log "    El instalador terminó con código $($p.ExitCode)."
            Start-Sleep -Seconds 2
            if (& $App.Detect) {
                foreach ($f in $downloaded.Values) { Remove-Item $f -Force -ErrorAction SilentlyContinue }
                Write-Log "  $($App.Name) instalado."
                return $true
            }
        }
        catch { Write-Log "    Falló: $($_.Exception.Message)" }
    }
    foreach ($f in $downloaded.Values) { Remove-Item $f -Force -ErrorAction SilentlyContinue }
    Write-Log "  ERROR: no se pudo instalar $($App.Name)."
    return $false
}

# ---------- Game Bar: integración ----------
# Al desinstalar Game Bar, juegos y mandos siguen intentando abrirlo y Windows muestra "necesitás una app nueva
# para abrir este enlace ms-gamebar / ms-gamingoverlay". Se apunta esos enlaces a un ejecutable inofensivo.
function Disable-GameBarIntegration {
    New-Item -Path 'HKCU:\SOFTWARE\Microsoft\GameBar' -Force | Out-Null
    Set-ItemProperty -Path 'HKCU:\SOFTWARE\Microsoft\GameBar' -Name UseNexusForGameBarEnabled -Type DWord -Value 0
    New-Item -Path 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR' -Force | Out-Null
    Set-ItemProperty -Path 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR' -Name AppCaptureEnabled -Type DWord -Value 0
    $cmd = '"' + (Join-Path $env:SystemRoot 'System32\systray.exe') + '"'
    foreach ($proto in 'ms-gamebar', 'ms-gamebarservices', 'ms-gamingoverlay') {
        $root = "Registry::HKEY_CLASSES_ROOT\$proto"
        New-Item -Path $root -Force | Out-Null
        Set-ItemProperty -Path $root -Name '(default)' -Value "URL:$proto"
        New-ItemProperty -Path $root -Name 'URL Protocol' -Value '' -PropertyType String -Force | Out-Null
        New-ItemProperty -Path $root -Name 'NoOpenWith' -Value '' -PropertyType String -Force | Out-Null
        New-Item -Path "$root\shell\open\command" -Force | Out-Null
        Set-ItemProperty -Path "$root\shell\open\command" -Name '(default)' -Value $cmd
    }
    Write-Log '  Integración de Game Bar desactivada (sin avisos de ms-gamebar).'
}
