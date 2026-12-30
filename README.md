<div align="center">

<img src="assets/icono.png" width="128" alt="NurOptimizador">

# NurOptimizador

**Optimizador de Windows 10/11 hecho en PowerShell + WPF.**
Menos telemetría, menos procesos en segundo plano y un sistema más ágil, con una interfaz moderna y ajustes que se pueden revertir.

![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?logo=powershell&logoColor=white)
![UI](https://img.shields.io/badge/UI-WPF-512BD4)
![Idioma](https://img.shields.io/badge/idioma-espa%C3%B1ol-success)

</div>

---

## Uso rápido

Abrí **PowerShell** y pegá:

```powershell
irm https://raw.githubusercontent.com/MatiRivoira/NurOptimizador/main/dist/optimizer.ps1 | iex
```

El script se relanza solo como **administrador** (te va a aparecer el aviso de UAC). No instala nada: es un único `.ps1`.

> Si preferís revisarlo antes de ejecutarlo, descargá `dist/optimizer.local.ps1` y leelo. Es el mismo script, con BOM para que Windows PowerShell 5.1 lea bien las tildes y las ñ.

## Qué hace

### Dos formas de usarlo

- **Modo rápido**: un asistente con barra de progreso que aplica de una vez los ajustes recomendados de rendimiento y privacidad. Al final te pregunta por los opcionales y por Microsoft Edge.
- **Modo avanzado**: todos los ajustes por separado, con buscador, descripción y nivel de riesgo (bajo, medio o alto). Está dividido en tres secciones: **Optimizar**, **Personalizar** y **Mantenimiento**.

### Pensado para no romper nada

- **Punto de restauración** que podés crear desde la app antes de aplicar cambios.
- **Snapshot + deshacer**: antes de tocar el registro, un servicio o una tarea programada, guarda el valor original y lo restaura cuando revertís el ajuste.
- **Registro** de todo lo que hace (`log.txt`) y avisos al terminar, con indicación de si hace falta reiniciar.

> **Ojo:** las acciones de limpieza y mantenimiento (quitar apps, OneDrive, Edge, reparar el sistema) **no tienen deshacer**. Los ajustes de registro, servicios y tareas sí.

### Ajustes incluidos

| Categoría | Ejemplos |
|---|---|
| **Privacidad** | Telemetría, historial de actividad, Reanudar entre dispositivos, ID de publicidad, ubicación, Copilot y Recall, sugerencias y publicidad, Delivery Optimization |
| **IA** | Quitar la IA de Windows (apps, servicio y Recall) y desactivarla en Office |
| **Rendimiento** | Game DVR, plan de energía Ultimate Performance, efectos visuales mínimos, HAGS, rutas largas |
| **Servicios** | Servicios innecesarios, Xbox, SysMain (Superfetch), impresión |
| **Interfaz** | Menú contextual clásico, finalizar tarea con clic derecho, extensiones de archivo, sin aceleración del mouse, sin flecha en accesos directos |
| **Barra de tareas y Menú Inicio** | Barra y menú limpios, sin recomendaciones, desanclar apps |
| **Sonido** | Sin *ducking* en llamadas y sin sonido de inicio |
| **Debloat** | Apps sugeridas, Bing en el menú Inicio, desactivar o quitar Microsoft Edge, recomendaciones de la Store en la búsqueda |
| **Limpieza** | Archivos temporales, apps preinstaladas, OneDrive, características heredadas, Xbox Game Bar |
| **Reparación** | DISM + SFC y reinicio de red |

### Apps preinstaladas que quita

Noticias, Clima y el resto de las apps de Bing, Obtener ayuda, Consejos, Solitario, Feedback Hub, Clipchamp, Office Hub, Contactos, Power Automate, To Do, Cortana, Cámara, Reloj, Family Safety, Teams, Outlook nuevo, Phone Link y Dispositivos móviles, Quick Assist, Grabadora de sonido, Notas rápidas, Dev Home, Start Experiences App, las apps de Xbox, Escritorio remoto (Store y la Conexión a Escritorio remoto clásica en Windows 11 23H2 o superior) y Copilot.

No toca la Microsoft Store, Fotos ni la Calculadora.

## Requisitos

- Windows 10 o 11 (pensado para Windows 11)
- Windows PowerShell 5.1
- Permisos de administrador

## Dónde guarda sus datos

Todo queda en `%LOCALAPPDATA%\NurOptimizador`:

| Archivo | Para qué |
|---|---|
| `backup.clixml` | Valores originales para poder deshacer cada ajuste |
| `log.txt` | Registro de lo que hizo la app |
| `start-backup\` | Copia de los anclados del menú Inicio |

## Estructura del proyecto

```
NurOptimizador/
├── Build.ps1              # junta todo en un único script
├── config/
│   └── tweaks.json        # catálogo de ajustes (se edita acá)
├── src/
│   ├── Core.ps1           # lógica: snapshot, deshacer, acciones, catálogo
│   ├── Theme.ps1          # sistema de diseño, tema claro/oscuro, avisos
│   └── UI.ps1             # ventana, asistente y eventos
├── xaml/
│   ├── MainWindow.xaml
│   ├── Controls.xaml
│   └── Theme.Dark.xaml
└── dist/
    ├── optimizer.ps1        # el que se usa con irm | iex
    └── optimizer.local.ps1  # copia con BOM para correr en local
```

## Compilar

`dist/optimizer.ps1` **no se edita a mano**: lo genera `Build.ps1`.

```powershell
.\Build.ps1
```

El build valida que `tweaks.json` sea un JSON correcto y que los XAML estén bien formados. Si algo está roto, falla antes de generar nada. Después del cambio, subilo con `git push`.

## Agregar un ajuste

Los ajustes viven en `config/tweaks.json`. Uno que toca registro, servicios y tareas:

```json
{
  "Id": "DisableTelemetry",
  "Category": "Privacidad",
  "Name": "Desactivar telemetría",
  "Description": "Reduce el envío de datos de diagnóstico a Microsoft.",
  "Risk": "Bajo",
  "Quick": true,
  "registry": [
    {
      "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\DataCollection",
      "Name": "AllowTelemetry",
      "Type": "DWord",
      "Value": "0",
      "OriginalValue": "<RemoveEntry>"
    }
  ],
  "service": [
    { "Name": "DiagTrack", "StartupType": "Disabled", "OriginalType": "Automatic" }
  ]
}
```

- `Quick: true` lo suma a los ajustes recomendados del modo rápido.
- `Optional: true` (con `OptionalPage` y `OptionalGroup`) lo muestra como opción del asistente.
- `Confirm` pide confirmación antes de aplicarlo.

Para acciones de un solo uso (limpieza, reparación) se usa `"Kind": "action"`, sin deshacer:

```json
{
  "Id": "RemoveBloatApps",
  "Kind": "action",
  "Category": "Limpieza",
  "Name": "Quitar apps preinstaladas innecesarias",
  "Risk": "Medio",
  "appx": ["Microsoft.BingNews*", "Microsoft.Windows.DevHome*"],
  "processes": ["DevHome"],
  "commands": { "apply": "Write-Log '  Hecho'" }
}
```

| Clave | Qué hace |
|---|---|
| `appx` | Paquetes a desinstalar para todos los usuarios y de la imagen (acepta `*`) |
| `capabilities` | Capacidades de Windows a quitar |
| `processes` | Procesos que se cierran antes de desinstalar |
| `commands.apply` | Comandos de PowerShell extra, al final |

Dentro de `commands.apply` podés usar `Write-Log` para dejar mensajes en el Registro de la app.

## Aviso

NurOptimizador modifica el registro, servicios, tareas programadas y apps del sistema. Probalo primero en una máquina virtual o creá un punto de restauración. Usalo bajo tu propia responsabilidad.

---

<div align="center">

Hecho por [@MatiRivoira](https://github.com/MatiRivoira)

</div>
