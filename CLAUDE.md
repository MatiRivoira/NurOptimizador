# CLAUDE.md — NurOptimizador

Fuente de verdad técnica para asistentes de IA y mantenedores. Documentación de usuario final: `README.md` (no duplicar acá). Verificado contra el código de la **v2.5** (`$script:AppVersion` en `src/Core.ps1`). **Si algo de este archivo contradice al código, manda el código: corregí este archivo en el mismo cambio.**

Idioma del proyecto: textos de usuario, logs y comentarios en **español rioplatense (voseo)**; identificadores en inglés (salvo nombres propios del dominio).

---

## 1. Resumen técnico

**Propósito:** aplicar y revertir optimizaciones de Windows 10/11 (registro, servicios, tareas, apps Appx, políticas) desde una ventana WPF, con snapshot previo para deshacer.

**Stack:** Windows PowerShell **5.1** · WPF/XAML cargado en runtime con `XamlReader` · JSON (`ConvertFrom-Json`) · C# embebido vía `Add-Type` (`NurSpi`, `NurGlass`, `NurShell`) · P/Invoke a `dwmapi.dll`, `user32.dll`, `shell32.dll`. **Sin framework de build ni ejecutable**: `Build.ps1` concatena archivos de texto.

**Ejecución:** requiere administrador (la cabecera generada por el build se relanza con `-Verb RunAs`, `-NoProfile -ExecutionPolicy Bypass`; el execution policy se evita con ese flag, el código no lo toca). Objetivo Windows 11; Windows 10 funciona con degradación (sin acrílico: `Build < 22621` usa `Nur.Bg.Solid`). **No soporta PowerShell 7** (el relanzado usa `powershell`, y WPF necesita STA). Se distribuye con `irm <raw>/dist/optimizer.ps1 | iex` desde la rama `main`.

### Mapa de archivos

| Ruta | Responsabilidad exacta |
|---|---|
| `Build.ps1` | Ensamblador. Lee fuentes, valida, genera `dist/`. Contiene el `$ScriptUrl` hardcodeado y la cabecera de elevación. **Mantiene BOM** (se ejecuta directo en PS 5.1). |
| `config/tweaks.json` | Catálogo de ajustes/acciones. Fuente de verdad de qué existe, categoría, riesgo, Modo Rápido y opcionales. |
| `src/Core.ps1` | Lógica: rutas/versión, zona editable de Comandos, `Write-Log`, snapshot/undo, `Invoke-Tweak`, `Test-TweakApplied`, `Invoke-Action`, helpers de sistema (OneDrive, características heredadas, menú Inicio, flecha de accesos directos, efectos visuales, Explorador, Widgets, Edge, winget, Game Bar), catálogo de apps (`$script:AppCatalog`, `Install-App`). |
| `src/Theme.ps1` | Sistema de diseño: `Initialize-NurTheme`, `NurGlass` (DWM), `Set-NurStyle`, `Show-NurConfirm`, `Show-NurToast`, `New-NurRiskBadge`, `Start-NurAnim`, `Set-NurWindowIcon`. |
| `src/UI.ps1` | Ventana: carga `$script:Xaml`, `FindName` de controles, **construye páginas desde `$script:Tweaks`**, asistente `Wz*`, búsqueda, `Start-QuickMode`/`Start-Batch`, pestaña Comandos, `ShowDialog()`. |
| `xaml/MainWindow.xaml` | Estructura de la ventana: `Tint`, `Sidebar`, `ContentArea` (páginas), `Wizard` (`Wz*`), overlays `NurSheet*` y `NurToast*`. Solo `DynamicResource`. |
| `xaml/Controls.xaml` | Estilos/plantillas (`Switch`, `Nur.Button*`, `Nur.TweakCard`, `Nur.Badge.*`…), fuentes, radios, sombras, `Nur.AppIcon`. |
| `xaml/Theme.Dark.xaml` | Paleta: todos los pinceles `Nur.*`. |
| `dist/optimizer.ps1` | **Generado.** Sin BOM, para `irm \| iex`. No editar. |
| `dist/optimizer.local.ps1` | **Generado.** Idéntico + BOM, para correr en local. No editar. |
| `assets/icono.png` | Solo lo referencia el README. El ícono de la ventana se dibuja en código (`New-AppIcon`, UI) y con `Nur.AppIcon` (`Set-NurWindowIcon`, Theme). |
| `*.patch` | Diffs históricos (`Build_ps1.patch`, `UI_ps1.patch`); no participan del build ni se aplican. Mencionan `Theme.Light.xaml`, que ya no existe. |

Datos en runtime (no versionados): `%LOCALAPPDATA%\NurOptimizador\{backup.clixml, log.txt, start-backup\}`, `%ProgramData%\NurOptimizador\IntegratedServicesRegionPolicySet.json.bak` (flujo de Edge), `%SystemRoot%\blank.ico` (flecha de accesos directos), `%TEMP%\nur-cmd-*.out|err` y los instaladores descargados.

---

## 2. Arquitectura y flujo de ejecución

### 2.1 Build (`.\Build.ps1`, solo en Windows: usa rutas con `\`)

Con `$root = $PSScriptRoot` (funciona desde cualquier cwd):

1. Lee con `-Raw -Encoding UTF8`: `config\tweaks.json`, `xaml\MainWindow.xaml`, `xaml\Controls.xaml`, `xaml\Theme.Dark.xaml`, `src\Core.ps1`, `src\Theme.ps1`, `src\UI.ps1`.
2. **Valida solo:** el JSON (`ConvertFrom-Json`) y `Controls.xaml` + `Theme.Dark.xaml` como XML (`[xml]`). **NO valida** `MainWindow.xaml` ni el esquema del JSON (IDs duplicados, campos faltantes, valores inválidos).
3. Arma el contenido, unido con `` `n `` entre bloques, **en este orden**:
   1. Cabecera: `$ScriptUrl` + chequeo `$isAdmin` + relanzado elevado (si hay `$PSCommandPath` relanza el archivo; si no, `irm '$ScriptUrl' | iex`) + `return`.
   2. `$script:Tweaks = @'<json>'@ | ConvertFrom-Json`
   3. `$script:Xaml`, `$script:XamlControls`, `$script:XamlDark` (here-strings `@' … '@`).
   4. Texto de `Core.ps1` → `Theme.ps1` → `UI.ps1` (concatenado crudo, sin here-string).
4. Escribe `dist\optimizer.ps1` (UTF-8 **sin** BOM) y `dist\optimizer.local.ps1` (**con** BOM; PS 5.1 lee como ANSI un `.ps1` sin BOM y rompe tildes/ñ).

**Restricciones del build:**
- JSON y XAML viajan dentro de here-strings de comillas simples: **ninguna línea puede empezar con `'@`**.
- Un XAML nuevo exige tocar `Build.ps1` (lectura + validación + embebido) **y** `Theme.ps1`/`UI.ps1` (consumo).
- `$ScriptUrl` apunta a `MatiRivoira/NurOptimizador` rama `main`: actualizarlo si cambia repo o rama.
- Tras compilar hay que **commitear `dist/`**, porque es lo que descarga `irm`.

### 2.2 Arranque de la app (script ya ensamblado)

1. Elevación (cabecera).
2. **Core.ps1 (nivel superior):** `$script:AppDir`, `$script:BackupFile`, `$script:AppVersion`, zona editable (`$script:CommandsTab`, `$script:HardcodedCommands`), `New-Item $script:AppDir`, funciones, `Add-Type NurSpi`, flags del Explorador (`DeferExplorer`, `ExplorerPending`, `IconCachePending`), `$script:WingetUsed`, `$script:AppCatalog`.
3. **Theme.ps1:** variables `$script:Nur*`, tablas `$script:NurRisk` y `$script:NurToastKinds`, `Add-Type NurGlass`, funciones.
4. **UI.ps1:** `Add-Type` de WPF → (bloque `NurGlass` duplicado, **inerte** porque Theme ya definió el tipo) → `New-AppIcon`, `NurShell` + `SetCurrentProcessExplicitAppUserModelID('MatiRivoira.NurOptimizador')` → `XamlReader::Load($script:Xaml)` → `Initialize-NurTheme -Window` (fusiona `XamlControls` y `XamlDark` en `Window.Resources`) → `FindName` de controles → **construcción de páginas**: `foreach ($group in $script:Tweaks | Group-Object Category)` → `New-TweakRow` por entrada, insertada en `$script:Panels[<página>]` → eventos → asistente (`$script:WzPages`) → pestaña Comandos → `$script:UiReady = $true` → `Show-Page 'Optimizar'` → `ShowDialog()`.
5. Al cerrar: `$script:UiReady = $false`; `Remove-WingetSourcePackage`.
6. `SourceInitialized`: si `Build >= 22621` activa `NurGlass.Enable`; si no, `Tint` pasa a `Nur.Bg.Solid` y se loguea. `Theme.ps1` además re-aplica el ícono (`Set-NurWindowIcon`), pisando el de `New-AppIcon`.

### 2.3 UI ↔ lógica

- **Sin MVVM, bindings ni runspaces.** Todo corre en el hilo de la UI. Los handlers `Add_Click` de `UI.ps1` llaman directo a Core.
- Core → UI: `Write-Log` (escribe `log.txt`, `$script:LogBox` y, si `$script:UiReady`, llama `Update-UI` = `Dispatcher.Invoke` a prioridad `Render`). **`Update-UI` es lo único que mantiene viva la ventana en tareas largas.** Acoplamientos Core→UI existentes (no ampliar): `Write-Log`→`Update-UI`/`$script:LogBox`; `Invoke-EdgeRemovalWithRetry`→`$script:WzProgText`.
- Estado compartido: `$script:Tweaks`, `$script:TweakById` (Id→entrada), `$script:Controls` (Id→ToggleButton|Button), `$script:Sections`, `$script:CategoryPage`, `$script:ActionDone`, `$script:BatchOk`/`BatchFail`, `$script:Dirty`, `$script:SignOutNeeded`.
- Diálogos: `Show-NurConfirm` bloquea con `DispatcherFrame` y devuelve `$true/$false`; `Show-NurToast` es asíncrono (`DispatcherTimer`).
- Contrato de retorno: las funciones de lógica devuelven `$true/$false`; la UI hace `[bool]($res | Select-Object -Last 1)`. **Cualquier salida extra a la tubería rompe/confunde el resultado.**

### 2.4 Asistente y Modo Rápido

Páginas del asistente (`$script:WzPages`): `Restore, Mode, Progress, Optional, Edge, EdgeUpd, Apps, Activate, Done`.

```
Restore → Mode ─ Avanzado → Enter-Advanced (Sidebar + ContentArea)
               └ Rápido   → Start-QuickMode
                    Show-NurConfirm (un aviso para todo el lote; texto fijo con viñetas)
                    Start-Batch(ids con Quick, en orden del JSON)
                    Show-OptionalPage 'Optimizar' → 'Personalizar'   (Optional, sin marcar)
                    Show-EdgeQuestion (si Test-EdgeInstalled)
                       Sí: Start-Batch @('RemoveEdge')  /  No → EdgeUpd → Start-Batch @('DisableEdge')
                    Show-AppsPage (si se quitó Edge y no hay Chrome/Brave)
                    Show-Done → Activate → Show-DoneFinal → Done
```

- `Start-Batch` fija `$script:DeferExplorer = $true`; los ajustes que llaman `Restart-Explorer` lo difieren y `Invoke-ExplorerRestart` corre **una vez** al final.
- `Invoke-BatchCore` despacha: `Kind -eq 'action'` → `Invoke-Action`, si no → `Invoke-Tweak`. Un Id inexistente en `$script:TweakById` se **saltea en silencio**.
- Los contadores "N ajustes" (`WzQuickDesc`, `HeroQuick`) se calculan solos (`Where-Object { $_.Quick }`); el texto de las viñetas de `Start-QuickMode` es **estático**.
- `Sync-Controls` + `$script:Dirty` reconcilian los interruptores con el estado real al pasar a Modo avanzado.

### 2.5 Páginas del Modo avanzado

`$script:PageUI`, `$script:Nav`, `$script:Panels`, `$script:PageInfo` (claves `Optimizar, Personalizar, Mantenimiento, Comandos, Registro`). `Nav*` son controles `Checked` cuyo handler hace `Show-Page $sender.Name.Substring(3)` → el `x:Name` debe ser `Nav<Pagina>`. `Show-Page` oculta `PageHeader` en `Optimizar` y la búsqueda en `Registro`/`Comandos`. La búsqueda filtra por `"$Name $Description $Category"` en minúsculas y contabiliza solo `Optimizar/Personalizar/Mantenimiento`.

---

## 3. Esquema de `config/tweaks.json`

**Formato:** array raíz de objetos; UTF-8 sin BOM; CRLF e indentación de 2 espacios; JSON estricto (sin comentarios ni comas finales). Barras invertidas duplicadas, comillas escapadas. Claves desconocidas se ignoran sin error. Estado a la v2.3: 47 entradas (32 `Quick`) — recontar si cambia.

| Campo | Tipo | Oblig. | Notas |
|---|---|---|---|
| `Id` | string | Sí | Único, ASCII, PascalCase. Clave de `TweakById`, `Controls` y `backup.clixml`. |
| `Category` | string | Sí | Agrupa y decide la página (tabla abajo). |
| `Name` | string | Sí | Título de fila; entra en la búsqueda. |
| `Description` | string | Sí | Texto de fila (sin recortar); entra en la búsqueda. |
| `Risk` | `"Bajo"`\|`"Medio"`\|`"Alto"` | Sí* | Badge (`$script:NurRisk`). Otro valor = sin badge. En acciones, `"Alto"` fuerza confirmación destructiva. |
| `Kind` | `"action"` | No | Ausente = tweak reversible. |
| `Quick` | bool | No | `true` = **obligatorio del Modo Rápido** (se aplica solo). |
| `Optional` | bool | No | Opcional del asistente. Exige `OptionalPage` y `OptionalGroup`. |
| `OptionalPage` | `"Optimizar"`\|`"Personalizar"` | Con `Optional` | Cualquier otro valor ⇒ nunca se ofrece. |
| `OptionalGroup` | string | Con `Optional` | Título del grupo (hoy: `Servicios`, `Energía y arranque`, `Aplicaciones`, `Personalización`). |
| `Confirm` | string | No | **Solo lo respetan las acciones** (botón Ejecutar). Los interruptores no confirman. |
| `SignOutHint` | bool | No | Interruptor: ofrece cerrar sesión; Modo Rápido: activa `$script:SignOutNeeded` (el texto en `Show-DoneFinal` es específico de la flecha de accesos directos). Hoy solo `HideShortcutArrow`. |
| `registry` | array | No | Solo `Invoke-Tweak`. |
| `service` | array | No | Solo `Invoke-Tweak`. |
| `task` | array | No | Solo `Invoke-Tweak`. |
| `commands` | `{apply,undo,test}` | No | Una línea de PowerShell cada uno (`[scriptblock]::Create`). |
| `appx` | string[] | No | Solo `Invoke-Action`. Comodines `*`. |
| `capabilities` | string[] | No | Solo `Invoke-Action` (`Get-WindowsCapability -Name "<v>*"`). |
| `processes` | string[] | No | Solo `Invoke-Action`: se cierran antes de desinstalar. |

**Qué procesa cada motor:** `Invoke-Tweak` ignora `appx/capabilities/processes`; `Invoke-Action` ignora `registry/service/task` y `commands.undo/test`. Una acción que necesite registro/servicios lo hace dentro de `commands.apply` (ejemplo: `RemoveWindowsAI`).

**Subobjetos:**
```json
"registry": [{ "Path": "HKCU:\\...", "Name": "X", "Type": "DWord", "Value": "0", "OriginalValue": "<RemoveEntry>" }],
"service":  [{ "Name": "DiagTrack", "StartupType": "Disabled", "OriginalType": "Automatic" }],
"task":     [{ "Path": "\\Microsoft\\Windows\\Application Experience\\", "Name": "ProgramDataUpdater" }]
```
- `registry.Path`: unidad PS (`HKLM:`/`HKCU:`); para `HKCR` el código usa `Registry::HKEY_CLASSES_ROOT\...` (fuera del JSON). `Type`: `DWord|QWord|Binary|String` (otro ⇒ string). **`Value`/`OriginalValue` siempre string**; `Binary` = bytes hex separados por coma (`"9e,3e,07"`). `OriginalValue`: `"<RemoveEntry>"` ⇒ borrar al revertir (solo respaldo cuando no hay snapshot).
- `service.StartupType`: `Disabled|Manual|Automatic`.
- `task.Path` con barra final; la tarea se **desactiva**, no se borra.

**Categorías → página** (`$script:CategoryPage` en `UI.ps1`; lo no mapeado cae en `Optimizar`):

| Página | Categorías |
|---|---|
| Optimizar | `Privacidad`, `Rendimiento`, `Debloat` (mapeadas); `IA`, `Servicios` (**no mapeadas**, caen por defecto) |
| Personalizar | `Interfaz`, `Barra de tareas`, `Menú Inicio`, `Sonido` |
| Mantenimiento | `Limpieza`, `Reparación` |

**Obligatorio vs opcional:**

| Clase | Condición | Entradas actuales |
|---|---|---|
| Obligatorio Modo Rápido | `Quick: true` (sin `Optional`) | 27 tweaks + 5 acciones (`RemoveWindowsAI`, `UnpinTaskbarApps`, `RemoveBloatApps`, `RemoveOneDrive`, `RemoveLegacyFeatures`) |
| Opcional del asistente | `Optional: true` + `OptionalPage` + `OptionalGroup` | `DisableHibernation, DisableXboxServices, DisableSysMain, DisablePrintSpooler, ClassicContextMenu, DisableSnapBar, HideShortcutArrow, HideSleepOption, RemoveGameBar` |
| Solo avanzado | ninguno | `EnableLongPaths, CleanTempFiles, RepairSystem, ResetNetwork` |
| Flujo de Edge (Id hardcodeado en UI) | ninguno | `DisableEdge`, `RemoveEdge` |

`Quick` y `Optional` son **mutuamente excluyentes**. Todas las entradas aparecen además en el Modo avanzado. El Modo Rápido respeta el **orden del JSON**.

**Validación manual** (el build no la hace; las tres primeras no deben devolver nada):
```powershell
$t = Get-Content .\config\tweaks.json -Raw -Encoding UTF8 | ConvertFrom-Json
$t | Group-Object Id | Where-Object Count -gt 1
$t | Where-Object { -not ($_.Id -and $_.Category -and $_.Name -and $_.Description -and $_.Risk) }
$t | Where-Object { $_.Quick -and $_.Optional }
[xml](Get-Content .\xaml\MainWindow.xaml -Raw -Encoding UTF8) | Out-Null
```

---

## 4. Ciclo de vida de un tweak

### 4.1 Detección — `Test-TweakApplied($Tweak)` (estado inicial del interruptor)
Orden de decisión:
1. Si hay `commands.test`: se devuelve su resultado (excepción ⇒ `$false`).
2. `registry`: cada valor debe **existir** y coincidir con `Value` (string vs string; `Binary` en hex). Falta o difiere ⇒ `$false`.
3. `service`: `[string]StartType -eq StartupType` (servicio inexistente se ignora). `task`: `State -eq 'Disabled'` (inexistente se ignora).
4. Si se chequeó algo y todo coincide ⇒ `$true`.
5. Tweak solo de comandos: `$true` únicamente si su Id está en `backup.clixml` (no detecta cambios hechos por fuera ⇒ agregar `commands.test` si el estado es observable).

Se usa en `New-TweakRow` (antes de enganchar `Add_Click`, para que no dispare el evento) y en `Sync-Controls`. Las acciones no usan detección: botón Ejecutar → "Hecho"/"Reintentar".

### 4.2 Aplicación — `Invoke-Tweak -Tweak $t`
1. `Get-Backup`; **solo si el Id no está** guarda `Get-Snapshot` y `Save-Backup` (reaplicar no pisa el original).
2. `registry`: `Set-RegValue` (crea la clave con `New-Item -Force`, convierte tipo con `ConvertTo-RegValue`). Cada fallo incrementa `$regFail` y continúa.
3. `service`: `Set-Service` + `Stop-Service` si `Disabled`; si `StartType` no coincide, reintenta escribiendo `HKLM:\SYSTEM\CurrentControlSet\Services\<n>\Start` (2/3/4; efectivo al reiniciar). Servicio inexistente ⇒ log y se omite (no es error).
4. `task`: `Disable-ScheduledTask`; inexistente ⇒ log y se omite.
5. `commands.apply` (scriptblock, `| Out-Null`).
6. Retorna `$false` si `$regFail -gt 0` o hubo excepción (todo está en `try/catch`; log `  ERROR: …`). **Sin rollback automático**: el snapshot queda y el usuario puede revertir.

### 4.3 Acciones — `Invoke-Action -Tweak $t`
`processes` (se cierran) → `appx` (`Get-AppxPackage -AllUsers -Name` + `Remove-AppxPackage -AllUsers`, reintento solo usuario actual; `Remove-AppxProvisionedPackage -Online` por `DisplayName -like`; log de los que Windows protege) → `capabilities` → `commands.apply`. **Sin snapshot ni undo.**

### 4.4 Reversión — `Invoke-Tweak -Tweak $t -Undo`
- **Con snapshot** (`backup[$Id]` = `@{Registry; Services; Tasks}`): registro (`Existed` ⇒ reescribe `Value`; si no, `Remove-ItemProperty`), servicios (`StartType` original; `Start-Service` si era `Automatic`), tareas (reactiva salvo que ya estuvieran `Disabled`); luego **elimina el snapshot** del Id.
- **Sin snapshot:** `OriginalValue` (`<RemoveEntry>` ⇒ borrar), `OriginalType`, reactivar tareas.
- Siempre ejecuta `commands.undo` si existe. El snapshot **no cubre** efectos de `commands.apply` fuera de registro/servicios/tareas: esos necesitan `commands.undo` explícito.
- UI: interruptor OFF ⇒ `-Undo`; si falla, el interruptor vuelve a su estado previo y sale toast de error.

### 4.5 Errores, permisos y logs
- Admin garantizado por la cabecera; el código no lo re-verifica. **`HKCU:` es el del usuario que eleva** (si el UAC usa otra cuenta, los cambios van a esa cuenta).
- Formato de log: `Write-Log 'texto'` ⇒ `[HH:mm:ss] texto` en `log.txt` y `LogBox`. Cabecera `"Aplicando: <Name>"`/`"Revirtiendo: <Name>"`/`"Ejecutando: <Name>"`; detalles con **2 espacios** de sangría; cierre `  OK`.
- Lotes: fallos a `$script:BatchFail` (se listan en `Show-DoneFinal`); un `throw` en `commands.*` marca el ajuste como fallido.
- Restore point: `New-RestorePoint` (`Checkpoint-Computer`; Windows limita a 1 cada 24 h; el fallo solo se loguea).

---

## 5. Convenciones de código y diseño UI

### 5.1 PowerShell
- **PS 5.1 estricto:** nada de `??`, `?:`, `&&`, `||`, `ForEach-Object -Parallel`. Condicional como valor: `$x = if (...) {...} else {...}`. Se usa `[Tipo]::new()`.
- **Funciones:** `Verbo-Sustantivo` con verbos aprobados (`Invoke-, Test-, Get-, Set-, New-, Show-, Start-, Remove-, Restore-, Clear-, Enable-/Disable-, Sync-, Update-, Complete-, Enter-, Close-, Initialize-`). Prefijo **`Nur`** para lo propio de tema/UI (`Show-NurToast`, `Set-NurStyle`, `New-NurRiskBadge`).
- **Pares:** `Hide-X`/`Show-X`, `Remove-X`/`Restore-X`, `Disable-X`/`Enable-X` + `Test-X` de estado (modelo: `Hide-ShortcutArrow`, `Show-ShortcutArrow`, `Test-ShortcutArrowHidden`).
- **Variables:** estado global siempre `$script:PascalCase`; locales cortos (`$t`, `$res`, `$ok`). Controles guardados como `$script:Wz*`.
- **C# embebido:** `Add-Type -TypeDefinition @'…'@` siempre bajo `if (-not ('Tipo' -as [type])) {…}` (un tipo no se redefine en la sesión).
- **Explorador:** solo `Restart-Explorer [-ClearIconCache]` (respeta el modo lote). **winget:** solo `Invoke-Winget` + `Remove-WingetSourcePackage`.
- **Íconos UI:** glifos `[string][char]0xE73E` con fuente `Nur.Icons` (Segoe Fluent Icons/MDL2). Sin emojis ni caracteres fuera del BMP.
- **Encoding:** fuentes UTF-8 **sin BOM** (el build las lee con `-Encoding UTF8`); `Build.ps1` conserva BOM. Fines de línea mixtos hoy (XAML y JSON CRLF, `Theme.ps1` LF, `Core.ps1`/`UI.ps1` mayormente CRLF): **conservar el estilo de cada archivo, no convertir en bloque** (diffs gigantes). No ejecutar `src/*.ps1` sueltos: no son autónomos.
- **Textos:** voseo ("Marcá", "Mirá", "Probalo"). En `commands.*` del JSON: una línea, `;` como separador, comillas simples dentro, nada interactivo (`Read-Host`, `pause`).

### 5.2 Nombres de controles XAML (prefijos)
`Wz*` asistente (`WzQuick`, `WzProgBar`, `WzOptList`…) · `Nav*` pestañas del sidebar · `Page*` contenedores de página · `Panel*` StackPanel donde `UI.ps1` inserta secciones · `Hero*` tarjeta de perfil · `NurSheet*` hoja de confirmación · `NurToast*` aviso · `Tint`, `Body`, `Sidebar`, `ContentArea`, `TitleBar`, `BtnMin`, `BtnClose`, `BtnRestore`, `BtnLog`, `SearchBox/SearchHint/SearchBorder`, `LogBox`. Cada `FindName` que no exista devuelve `$null` **sin error**.

### 5.3 Diseño visual
- **Solo oscuro** (`Set-NurTheme` fuerza `$script:NurIsDark = $true`). Acento lima `Nur.Accent #84CC16`; `Nur.Success #A3E635`, `Nur.Info #38BDF8`, `Nur.Warning #FBBF24`, `Nur.Danger #EF4444`, `Nur.Text #FFFFFF`, `Nur.Text2 #8A8D93`, `Nur.Toggle.Off #3A3D44`. Fondos semitransparentes sobre acrílico (`Nur.Bg.Window #CC131416`); `Nur.Bg.Solid #131416` de respaldo.
- Tipografía `Nur.Font` (Segoe UI Variable Text/Segoe UI). Radios `Nur.Radius.Card` 16 / `Control` 8 / `Pill` 6. Brillos `Nur.Glow.*`.
- Ventana 1060×720, `WindowStyle=None`, `ResizeMode=CanMinimize`, barra de título propia. Sidebar 232 px, oculto hasta salir del asistente.
- **Estilos reutilizables:** filas avanzadas `Nur.TweakCard`; listas del asistente `Nur.Row` dentro de `GlassCard`; interruptor `Switch` (ToggleButton); botones `Nur.Button`, `Nur.Button.Primary`, `Nur.Button.Danger`, `Nur.CardButton`; texto `Nur.GroupTitle`, `Nur.Name`, `Nur.Desc`; badges `Nur.Badge.Low|Medium|High`.
- **Comportamiento:** fila de tweak clicable entera (alterna el interruptor salvo que el mouse esté sobre él); interruptor se deshabilita mientras aplica; acciones: botón "Ejecutar" → "Trabajando..." → "Hecho"/"Reintentar"; opcionales del asistente arrancan desmarcados; irreversible ⇒ `Show-NurConfirm -Destructive`; feedback ⇒ `Show-NurToast -Kind Success|Error|Info|Restart`. **Nunca `MessageBox`.**
- **Reglas para cualquier elemento nuevo:** (1) XAML: solo `{DynamicResource Nur.*}`, nunca hex ni fuentes literales; (2) PS: `Set-NurStyle $el 'Nur.X'` o `SetResourceReference`, nunca `Foreground = '#...'`; (3) todo color nuevo en `Theme.Dark.xaml`, todo estilo nuevo en `Controls.xaml`; (4) respetar prefijos de nombre; (5) un `Wz<Nombre>` nuevo arranca `Visibility="Collapsed"` y se agrega al `foreach` de `$script:WzPages`.

---

## 6. Guías paso a paso

Pasos comunes a **todo** cambio: subir `$script:AppVersion` (`src/Core.ps1`) → `.\Build.ps1` → probar en VM Windows 11 (aplicar, reabrir, confirmar interruptor, revertir, leer `%LOCALAPPDATA%\NurOptimizador\log.txt`) → commitear fuentes **y** `dist/`.

### 6.1 Nuevo tweak reversible
1. Agregar el objeto a `config/tweaks.json` en su categoría (y en el orden de ejecución que corresponda si es Quick).
2. `registry`/`service`/`task` con `OriginalValue`/`OriginalType` realistas; `commands.undo` si hay efectos fuera de esos tres; `commands.test` si el estado no es deducible.
3. Elegir **una** vía: `Quick`, **o** `Optional`+`OptionalPage`+`OptionalGroup`, **o** ninguna.
4. Si usa una función nueva, definirla en `Core.ps1` (ver 6.5).
5. Correr la validación de la sección 3.
6. Si cambia el catálogo visible al usuario, actualizar la tabla de ajustes del `README.md`.

### 6.2 Nuevo tweak obligatorio del Modo Rápido
Igual que 6.1 con `"Quick": true` y **sin** `Optional`. Además:
- No toques contadores: `WzQuickDesc`/`HeroQuick` se calculan solos.
- Si el ajuste es notable, sumar una viñeta en el `$msg` de `Start-QuickMode` (`UI.ps1`).
- Si necesita reiniciar el Explorador, usar `Restart-Explorer` en `commands`.
- Si puede tardar o es destructivo ⇒ `Kind: action` + `Confirm`; recordá que **no tiene undo**.
- Ejemplo real: `DisableCrossDeviceResume` (HKCU `...\CrossDeviceResume\Configuration\IsResumeAllowed=0`, HKLM `...\PolicyManager\default\Connectivity\DisableCrossDeviceResume\value=1`, `commands.apply` cierra el proceso; sin tocar `SystemApps`).

### 6.3 Nueva acción de un solo uso
`"Kind": "action"`, `Confirm` si es destructiva, `Risk` acorde; solo `appx/capabilities/processes/commands.apply`. Registro/servicios/tareas **dentro** de `commands.apply`. No ofrecer ni prometer undo.

### 6.4 Nueva categoría, sección, página o control de UI
- **Categoría nueva:** usarla en el JSON y agregarla a `$script:CategoryPage`.
- **Control/estilo nuevo:** estilo en `Controls.xaml`, colores en `Theme.Dark.xaml`; validar `MainWindow.xaml` como XML a mano; cada `FindName` nuevo debe tener su `x:Name`.
- **Página nueva del Modo avanzado:** `x:Name` `Nav<P>`, `Page<P>`, `Panel<P>` en XAML + entradas en `$script:PageUI`, `$script:Nav`, `$script:Panels`, `$script:PageInfo`, `$script:CategoryPage`, y en la tabla `$hits` del handler de búsqueda.
- **Página nueva del asistente:** `Wz<N>` en XAML (`Collapsed`), agregarla al `foreach` de `$script:WzPages`, y enlazar la navegación desde la función anterior del flujo.
- **App nueva en el catálogo:** bloque en `$script:AppCatalog` (`Id`, `Name`, `Group` = `'Navegadores'|'Programas opcionales'`, `Winget`, `Detect` scriptblock, `Description`, `Installers` con `Url/File/Type(msi|exe)/Args`) + `Test-<App>Installed`.
- Probar Modo avanzado (con búsqueda) **y** asistente completo.

### 6.5 Función nueva o modificada en `Core.ps1`
`try/catch`, `Write-Log` con sangría de 2 espacios, devolver `$true/$false` si la consume la UI, sin salida espuria a la tubería, par apply/undo + `Test-*` si es reversible, **nombre estable** si se referencia desde el JSON, sin dependencias nuevas hacia `$script:Wz*`.

### 6.6 Cambio en `Build.ps1`
Mantener BOM de `Build.ps1`, salida sin BOM + local con BOM, orden de ensamblado (Core → Theme → UI), `$ScriptUrl`. XAML nuevo: leer + validar + embebido + consumo. Compilar y diffear `dist/` para confirmar que solo cambió lo esperado; verificar que `optimizer.ps1` y `optimizer.local.ps1` difieran **solo** en el BOM.

---

## 7. Reglas críticas — qué NO romper

### 7.1 Acoplamientos
| Acoplamiento | Consecuencia si se rompe |
|---|---|
| `RemoveEdge` y `DisableEdge` hardcodeados en `UI.ps1` (`Start-Batch @('…')`) | `Invoke-BatchCore` los saltea **en silencio**; el flujo de Edge deja de funcionar. |
| `Id` ↔ `backup.clixml` de usuarios | Renombrar un Id huérfana el snapshot (no se restauran los originales). **No renombrar Ids publicados.** |
| Funciones invocadas desde `commands.*`: `Clear-StartMenuPins, Clear-TempFiles, Disable-EdgeUpdateTasks, Disable-GameBarIntegration, Disable-StoreSearch, Enable-StoreSearch, Test-StoreSearchDisabled, Enable-EdgeUpdateTasks, Hide-ShortcutArrow, Remove-Edge, Remove-LegacyFeatures, Remove-OneDrive, Remove-Widgets, Restart-Explorer, Restore-StartMenuPins, Restore-Widgets, Show-ShortcutArrow, Test-ShortcutArrowHidden, Test-VisualEffects, Update-VisualEffectsLive, Write-Log` | Renombrar/borrar ⇒ el ajuste falla con `ERROR` en el log. |
| `commands.test` ↔ `Test-TweakApplied` | Debe devolver booleano y no tener efectos secundarios; si no, el interruptor muestra estado falso. |
| `$script:CategoryPage` ↔ `Category` | No mapeada ⇒ cae en `Optimizar`. |
| `OptionalPage` ↔ etapas de `Show-OptionalPage`/`Complete-OptionalStage` (`'Optimizar'`→`'Personalizar'`) | Otro valor ⇒ el opcional nunca aparece. |
| `x:Name` de `MainWindow.xaml` ↔ `FindName` en `UI.ps1`/`Theme.ps1` (`Tint`, `NurSheet*`, `NurToast*`, `Wz*`, `Nav*`, `Page*`, `Panel*`) | `$null` silencioso ⇒ `NullReference` al usar el control. |
| `Nav<P>` (`Substring(3)`) ↔ clave de `$script:PageUI` | Nombre mal formado ⇒ `Show-Page` falla. |
| Claves `Nur.*` usadas como string en PS (`$script:NurRisk`, `$script:NurToastKinds`, `Set-NurStyle`) ↔ `Controls.xaml`/`Theme.Dark.xaml` | Control sin estilo o sin color. |
| `$script:XamlControls`/`$script:XamlDark` (definidos por `Build.ps1`) ↔ `Initialize-NurTheme` | Build desalineado ⇒ la ventana no arranca. |
| Orden Core → Theme → UI | El código de nivel superior (`Add-Type`, `$script:` iniciales) depende de él; `NurGlass` de Theme gana sobre el de UI. |
| `$script:DeferExplorer` ↔ `Restart-Explorer` | Reinicios directos del Explorador se repiten N veces en el Modo Rápido. |
| `$script:UiReady` ↔ `Write-Log`→`Update-UI` | `Write-Log` solo llama a `Update-UI` cuando `UiReady` es `$true` (se activa justo antes de `ShowDialog()`). |
| Texto fijo de `Start-QuickMode` | No se actualiza solo. |
| `Confirm` solo en acciones | Un interruptor reversible no confirma. |
| Contrato `$true/$false` + `Select-Object -Last 1` | Salida extra de una función corrompe el resultado que lee la UI. |

### 7.2 Prohibido
- **No tocar `C:\Windows\SystemApps`**: ni borrar, renombrar ni reemplazar binarios (p. ej. `CrossDeviceResume.exe`). Las **únicas excepciones existentes** están en el flujo de Edge y restauran siempre en `finally`: `Invoke-EdgeSetupWithLegacyStub` (stub temporal vacío en `SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe`) y `Enable-EdgeUninstallRegionPolicy`/`Restore-EdgeRegionPolicy` (`takeown`/`icacls` sobre `System32\IntegratedServicesRegionPolicySet.json` con respaldo en `%ProgramData%` y devolución del dueño a `NT SERVICE\TrustedInstaller`). Todo cambio nuevo sobre archivos protegidos debe copiar ese patrón o, mejor, resolverse con registro/política/tarea.
- **No neutralizar ejecutables del sistema** con IFEO (`Debugger`), tareas "kill" al iniciar sesión ni reemplazo de binarios (el código actual no los usa).
- No agregar a `appx` la **Microsoft Store, Fotos ni Calculadora** (promesa del README).
- No editar `dist/*` a mano ni commitear `dist/` sin recompilar.
- No `Read-Host`/`pause`/`MessageBox`; no hex de color ni fuentes literales en UI; no sintaxis de PS 7; no `Stop-Process -Name explorer` directo; no llamadas de red fuera del catálogo de apps/winget.
- No presentar como reversible lo que no tiene undo (`Kind: action`).
- No trabajo largo sin `Write-Log` (mantiene viva la ventana vía `Update-UI`).

### 7.3 Inconsistencias y puntos frágiles detectados (verificados; no corregidos)
1. **`WzEdgeYes` tiene dos `Add_Click`** en `UI.ps1` (flujo con `Invoke-EdgeRemovalWithRetry`/`Complete-EdgeRemovalFlow` y flujo con `Start-Batch @('RemoveEdge')`): ambos se ejecutan al hacer clic. Unificar al tocar el flujo de Edge.
2. **Comandos duplicados en la pestaña Activar/Comandos:** `$script:HardcodedCommands` (zona editable de `Core.ps1`) **no** es lo que se ejecuta; `Invoke-SelectedCommands` (`UI.ps1`) trae su propia lista fija de comandos `slmgr`. Editar la zona editable no cambia lo que corre.
3. **Código inerte:** `Invoke-AllCommands`, el bloque `BtnActivar`/`CmdList` (no existen en XAML), `Show-Commands` (usa `New-CommandRow`, inexistente), panel `WzCustom` (XAML sin registrar en `$script:WzPages`; comentarios mencionan un `Show-CustomStep` que no existe), bloque `NurGlass` de `UI.ps1` (pisado por el de `Theme.ps1`), `New-AppIcon` (pisada por `Set-NurWindowIcon`).
4. **`Build.ps1` no valida `MainWindow.xaml` ni el esquema del JSON**; el README histórico afirmaba que valida "los XAML". Un error ahí aparece recién en runtime.
5. **`Confirm` ignorado en interruptores** (solo aplica a `Kind: action`).
6. **Categorías `IA` y `Servicios` no están en `$script:CategoryPage`**: funcionan por el fallback implícito.
7. **Comentario obsoleto** en `Theme.ps1` (dice que `Theme.Light.xaml` sigue embebido; el build actual no lo embebe) y `*.patch` que lo mencionan.
8. **Fines de línea mixtos** entre archivos (ver 5.1).
9. **`Test-TweakApplied` da `$false` si falta algún valor de registro**: un ajuste cuya clave no existe en esa compilación de Windows se ve apagado hasta aplicarlo.
10. **Sin tests automáticos** en los archivos revisados: la verificación es manual en VM.
11. **Ejecución síncrona en el hilo de UI:** un paso largo sin `Write-Log`/`Update-UI` congela la ventana.
