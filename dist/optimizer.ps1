# Mi Optimizador - generado por Build.ps1, no editar a mano
$ScriptUrl = 'https://raw.githubusercontent.com/MatiRivoira/NurOptimizador/main/dist/optimizer.ps1'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    if ($PSCommandPath) { $cmd = "& '$PSCommandPath'" } else { $cmd = "irm '$ScriptUrl' | iex" }
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"$cmd`""
    return
}

$script:Tweaks = @'
[
  {
    "Id": "DisableTelemetry",
    "Category": "Privacidad",
    "Name": "Desactivar telemetría",
    "Description": "Reduce el envío de datos de diagnóstico a Microsoft: política AllowTelemetry, servicio DiagTrack y las tareas programadas que recolectan y envían datos (Compatibility Appraiser, programa de experiencia del cliente, informe de errores, diagnóstico de disco y comentarios). Puede demorar que Windows Update te ofrezca actualizaciones de versión.",
    "Risk": "Bajo",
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
      {
        "Name": "DiagTrack",
        "StartupType": "Disabled",
        "OriginalType": "Automatic"
      }
    ],
    "task": [
      {
        "Path": "\\Microsoft\\Windows\\Application Experience\\",
        "Name": "Microsoft Compatibility Appraiser"
      },
      {
        "Path": "\\Microsoft\\Windows\\Application Experience\\",
        "Name": "ProgramDataUpdater"
      },
      {
        "Path": "\\Microsoft\\Windows\\Application Experience\\",
        "Name": "MareBackup"
      },
      {
        "Path": "\\Microsoft\\Windows\\Customer Experience Improvement Program\\",
        "Name": "Consolidator"
      },
      {
        "Path": "\\Microsoft\\Windows\\Customer Experience Improvement Program\\",
        "Name": "UsbCeip"
      },
      {
        "Path": "\\Microsoft\\Windows\\Customer Experience Improvement Program\\",
        "Name": "KernelCeipTask"
      },
      {
        "Path": "\\Microsoft\\Windows\\DiskDiagnostic\\",
        "Name": "Microsoft-Windows-DiskDiagnosticDataCollector"
      },
      {
        "Path": "\\Microsoft\\Windows\\Feedback\\Siuf\\",
        "Name": "DmClient"
      },
      {
        "Path": "\\Microsoft\\Windows\\Feedback\\Siuf\\",
        "Name": "DmClientOnScenarioDownload"
      },
      {
        "Path": "\\Microsoft\\Windows\\Windows Error Reporting\\",
        "Name": "QueueReporting"
      },
      {
        "Path": "\\Microsoft\\Windows\\Autochk\\",
        "Name": "Proxy"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableActivityHistory",
    "Category": "Privacidad",
    "Name": "Desactivar historial de actividad",
    "Description": "Evita que Windows registre y suba tu historial de actividad (Timeline).",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\System",
        "Name": "EnableActivityFeed",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\System",
        "Name": "PublishUserActivities",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\System",
        "Name": "UploadUserActivities",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableCrossDeviceResume",
    "Category": "Privacidad",
    "Name": "Desactivar \"Reanudar\" entre dispositivos",
    "Description": "Apaga la función Reanudar de Windows 11 (CrossDeviceResume), que te ofrece continuar en la PC lo que estabas haciendo en el celular o en otro equipo. Escribe la clave por usuario IsResumeAllowed y la política DisableCrossDeviceResume para todos los usuarios, y cierra el proceso si está abierto. No borra ni toca ningún archivo de SystemApps; se revierte desde acá o en Configuración > Aplicaciones > Reanudar.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\CrossDeviceResume\\Configuration",
        "Name": "IsResumeAllowed",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\PolicyManager\\default\\Connectivity\\DisableCrossDeviceResume",
        "Name": "value",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "commands": {
      "apply": "Stop-Process -Name CrossDeviceResume -Force -ErrorAction SilentlyContinue"
    },
    "Quick": true
  },
  {
    "Id": "DisableAdvertisingId",
    "Category": "Privacidad",
    "Name": "Desactivar ID de publicidad",
    "Description": "Impide que las apps usen tu ID de publicidad para anuncios personalizados.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\AdvertisingInfo",
        "Name": "Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableLocation",
    "Category": "Privacidad",
    "Name": "Desactivar rastreo de ubicación",
    "Description": "Bloquea el acceso de Windows y las apps a tu ubicación. Apps como Mapas o Clima dejan de ubicarte solas.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\CapabilityAccessManager\\ConsentStore\\location",
        "Name": "Value",
        "Type": "String",
        "Value": "Deny",
        "OriginalValue": "Allow"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableCopilotRecall",
    "Category": "Privacidad",
    "Name": "Desactivar Copilot y Recall",
    "Description": "Aplica las políticas de Windows que apagan Copilot y el análisis de datos con IA (Recall), y oculta el botón de la barra. Según la compilación, Copilot como app aparte puede seguir instalado.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Policies\\Microsoft\\Windows\\WindowsCopilot",
        "Name": "TurnOffWindowsCopilotFeature",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsCopilot",
        "Name": "TurnOffWindowsCopilotFeature",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsAI",
        "Name": "DisableAIDataAnalysis",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "ShowCopilotButton",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableTipsAndAds",
    "Category": "Privacidad",
    "Name": "Quitar consejos, sugerencias y publicidad",
    "Description": "Apaga las sugerencias de Configuración, los consejos y trucos de la pantalla de bloqueo, las apps sugeridas que se instalan solas, los avisos de \"terminá de configurar tu dispositivo\" y las promociones de OneDrive en el Explorador.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-338387Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-338388Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-338389Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-338393Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-353694Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-353696Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-353698Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SubscribedContent-310093Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SystemPaneSuggestionsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SoftLandingEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "RotatingLockScreenOverlayEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "ContentDeliveryAllowed",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "FeatureManagementEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "OemPreInstalledAppsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "PreInstalledAppsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "PreInstalledAppsEverEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\ContentDeliveryManager",
        "Name": "SilentInstalledAppsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\UserProfileEngagement",
        "Name": "ScoobeSystemSettingEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "ShowSyncProviderNotifications",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\CloudContent",
        "Name": "DisableSoftLanding",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableDeliveryOptimization",
    "Category": "Privacidad",
    "Name": "Desactivar Delivery Optimization",
    "Description": "Windows deja de compartir las actualizaciones descargadas con otras PCs (en tu red o en Internet). Descarga solo desde Microsoft y ahorra ancho de banda de subida.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\DeliveryOptimization",
        "Name": "DODownloadMode",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableStoreSearch",
    "Category": "Privacidad",
    "Name": "Quitar sugerencias de la Store en la búsqueda",
    "Description": "Saca la sección Tienda y las apps sugeridas de la Microsoft Store de la búsqueda de Windows, y apaga la búsqueda web y en la nube (Bing). Además de las claves de registro bloquea el acceso a store.db, el archivo del que sale esa sección, porque en muchas compilaciones de Windows 11 la clave sola no alcanza. Reinicia el buscador y el Explorador para que se note enseguida (la barra parpadea un instante).",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\SearchSettings",
        "Name": "IsStoreSuggestionsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\SearchSettings",
        "Name": "IsAADCloudSearchEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\SearchSettings",
        "Name": "IsMSACloudSearchEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\SearchSettings",
        "Name": "IsDynamicSearchBoxEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Search",
        "Name": "BingSearchEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\Windows Search",
        "Name": "ConnectedSearchUseWeb",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\Windows Search",
        "Name": "DisableWebSearch",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\Windows Search",
        "Name": "AllowCloudSearch",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKCU:\\Software\\Policies\\Microsoft\\Windows\\Explorer",
        "Name": "DisableSearchBoxSuggestions",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "commands": {
      "apply": "Block-StoreSearchDb; Write-Log '  Reiniciando el buscador...'; Stop-Process -Name SearchHost,SearchApp,StartMenuExperienceHost -Force -ErrorAction SilentlyContinue; Restart-Explorer",
      "undo": "Unblock-StoreSearchDb; Write-Log '  Reiniciando el buscador...'; Stop-Process -Name SearchHost,SearchApp,StartMenuExperienceHost -Force -ErrorAction SilentlyContinue; Restart-Explorer"
    },
    "Quick": true
  },
  {
    "Id": "DisableOfficeAI",
    "Category": "IA",
    "Name": "Desactivar IA en Microsoft Office",
    "Description": "Desactiva las \"experiencias conectadas que analizan tu contenido\" de Office, que es lo que habilita Copilot en Word, Excel, PowerPoint y OneNote. Ojo: también apaga otras funciones en la nube que leen tu documento, como Diseñador o sugerencias de Editor.",
    "Risk": "Medio",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Policies\\Microsoft\\office\\16.0\\common\\privacy",
        "Name": "usercontentdisabled",
        "Type": "DWord",
        "Value": "2",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "RemoveWindowsAI",
    "Kind": "action",
    "Category": "IA",
    "Name": "Quitar IA de Windows (apps, servicio y Recall)",
    "Description": "Desinstala Copilot (app de la Store y versión de escritorio) y los componentes de IA (CoreAI, AI Fabric, AugLoop), apaga el servicio WSAIFabricSvc (AI Fabric), quita la característica Recall (solo existe en PCs Copilot+), desactiva las tareas programadas de IA y activa la política Remove Microsoft Copilot app. Puede requerir reiniciar.",
    "Risk": "Medio",
    "Confirm": "Se van a desinstalar Copilot y los componentes de IA, apagar el servicio de IA de Windows y quitar Recall.\n\nLas apps se pueden reinstalar desde la Microsoft Store, pero este botón no las restaura.\n\n¿Continuar?",
    "appx": [
      "Microsoft.Copilot*",
      "MicrosoftWindows.Client.CoPilot*",
      "Microsoft.Windows.Ai.Copilot.Provider*",
      "MicrosoftWindows.Client.CoreAI*",
      "Microsoft.AIFabric.CBS*",
      "Microsoft.Windows.AugLoop.CBS*"
    ],
    "processes": [
      "Copilot"
    ],
    "commands": {
      "apply": "Set-Service -Name WSAIFabricSvc -StartupType Disabled -ErrorAction SilentlyContinue; Stop-Service -Name WSAIFabricSvc -Force -ErrorAction SilentlyContinue; Disable-WindowsOptionalFeature -FeatureName Recall -Online -NoRestart -ErrorAction SilentlyContinue | Out-Null; Get-ScheduledTask -TaskPath '\\Microsoft\\Windows\\WindowsAI\\*' -ErrorAction SilentlyContinue | Disable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null; New-Item -Path 'HKCU:\\Software\\Policies\\Microsoft\\Windows\\WindowsAI' -Force | Out-Null; New-ItemProperty -Path 'HKCU:\\Software\\Policies\\Microsoft\\Windows\\WindowsAI' -Name RemoveMicrosoftCopilotApp -PropertyType DWord -Value 1 -Force | Out-Null; $p1 = Join-Path ${env:ProgramFiles(x86)} 'Microsoft\\Copilot\\Application\\*\\Installer\\copilot_setup.exe'; $p2 = Join-Path $env:ProgramFiles 'Microsoft\\Copilot\\Application\\*\\Installer\\copilot_setup.exe'; $cp = Get-ChildItem -Path $p1,$p2 -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; if ($cp) { Write-Log '  Desinstalando Copilot (versión de escritorio)...'; $r = Start-Process -FilePath $cp.FullName -ArgumentList '--uninstall','--mscopilot','--channel=stable','--system-level','--verbose-logging' -Wait -PassThru -WindowStyle Hidden; Write-Log \"  Instalador de Copilot terminó (código $($r.ExitCode)).\" } else { Write-Log '  Copilot de escritorio: no se encontró el instalador.' }"
    },
    "Quick": true
  },
  {
    "Id": "DisableConsumerFeatures",
    "Category": "Debloat",
    "Name": "Desactivar apps sugeridas / consumer features",
    "Description": "Evita que Windows instale automáticamente apps promocionales (Candy Crush, etc.).",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\CloudContent",
        "Name": "DisableWindowsConsumerFeatures",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableBingSearch",
    "Category": "Debloat",
    "Name": "Desactivar Bing en el menú Inicio",
    "Description": "La búsqueda del menú Inicio deja de mandar consultas a Bing y mostrar sugerencias web.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Policies\\Microsoft\\Windows\\Explorer",
        "Name": "DisableSearchBoxSuggestions",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableEdge",
    "Category": "Debloat",
    "Name": "Desactivar Microsoft Edge (sin desinstalarlo)",
    "Description": "Deja Edge instalado pero apagado en todo lo molesto: sin IA (Copilot, Rewrite, temas generados, modelo local), sin pantalla de bienvenida, arranque anticipado, segundo plano, asistente de compras, widget web, recomendaciones, promos Insider, comentarios ni personalización, y sin actualizaciones (servicios y tareas de Edge Update). Edge dejará de actualizarse solo y puede quedar con fallas de seguridad sin corregir: solo conviene si no lo usás. Si querés sacarlo del todo, usá \"Quitar Microsoft Edge\".",
    "Risk": "Medio",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "HubsSidebarEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "CopilotPageContext",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "CopilotNewTabPageEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "Microsoft365CopilotChatIconEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "ComposeInlineEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "AIGenThemesEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "GenAILocalFoundationalModelSettings",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "NewTabPageBingChatEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "HideFirstRunExperience",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "StartupBoostEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "BackgroundModeEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "EdgeShoppingAssistantEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "WebWidgetAllowed",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "ShowRecommendationsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "SpotlightExperiencesAndRecommendationsEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "MicrosoftEdgeInsiderPromotionEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "DefaultBrowserSettingsCampaignEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "UserFeedbackAllowed",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "PersonalizationReportingEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Edge",
        "Name": "InAppSupportEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\EdgeUpdate",
        "Name": "CreateDesktopShortcutDefault",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\EdgeUpdate",
        "Name": "Update{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "service": [
      {
        "Name": "edgeupdate",
        "StartupType": "Disabled",
        "OriginalType": "Automatic"
      },
      {
        "Name": "edgeupdatem",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "MicrosoftEdgeElevationService",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      }
    ],
    "commands": {
      "apply": "Disable-EdgeUpdateTasks",
      "undo": "Enable-EdgeUpdateTasks"
    }
  },
  {
    "Id": "DisableGameDVR",
    "Category": "Rendimiento",
    "Name": "Desactivar Game DVR / Game Bar capture",
    "Description": "Apaga la grabación en segundo plano de Xbox Game Bar. Menos overhead en juegos.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\System\\GameConfigStore",
        "Name": "GameDVR_Enabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\GameDVR",
        "Name": "AllowGameDVR",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "UltimatePerformance",
    "Category": "Rendimiento",
    "Name": "Plan de energía: Ultimate Performance",
    "Description": "Activa el plan de máximo rendimiento de Windows (menos latencia). En notebooks consume más batería. Al apagarlo vuelve a Equilibrado.",
    "Risk": "Bajo",
    "commands": {
      "apply": "powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 99999999-9999-9999-9999-999999999999 | Out-Null; powercfg /setactive 99999999-9999-9999-9999-999999999999; if ($LASTEXITCODE -ne 0) { throw 'No se pudo activar Ultimate Performance en este equipo.' }",
      "undo": "powercfg /setactive SCHEME_BALANCED",
      "test": "[bool]((powercfg /getactivescheme) -match '99999999-9999-9999-9999-999999999999')"
    },
    "Quick": true
  },
  {
    "Id": "VisualEffectsPerformance",
    "Category": "Rendimiento",
    "Name": "Efectos visuales: solo lo esencial",
    "Description": "Deja la ventana de Opciones de rendimiento exactamente así: solo activados \"Mostrar el contenido de la ventana mientras se arrastra\", \"Mostrar el rectángulo de selección translúcido\", \"Mostrar vistas en miniatura en lugar de iconos\" y \"Suavizar bordes para las fuentes de pantalla\". Todo lo demás (animaciones, sombras, Peek, vistas previas de la barra) queda apagado y las transparencias también. Se aplica al instante y reinicia el Explorador (la barra parpadea).",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\VisualEffects",
        "Name": "VisualFXSetting",
        "Type": "DWord",
        "Value": "3",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Control Panel\\Desktop",
        "Name": "UserPreferencesMask",
        "Type": "Binary",
        "Value": "90,12,03,80,10,00,00,00",
        "OriginalValue": "9e,3e,07,80,12,00,00,00"
      },
      {
        "Path": "HKCU:\\Control Panel\\Desktop",
        "Name": "DragFullWindows",
        "Type": "String",
        "Value": "1",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "ListviewAlphaSelect",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "IconsOnly",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "0"
      },
      {
        "Path": "HKCU:\\Control Panel\\Desktop",
        "Name": "FontSmoothing",
        "Type": "String",
        "Value": "2",
        "OriginalValue": "2"
      },
      {
        "Path": "HKCU:\\Control Panel\\Desktop\\WindowMetrics",
        "Name": "MinAnimate",
        "Type": "String",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "TaskbarAnimations",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "ListviewShadow",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\DWM",
        "Name": "EnableAeroPeek",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\DWM",
        "Name": "AlwaysHibernateThumbnails",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
        "Name": "EnableTransparency",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "commands": {
      "apply": "Update-VisualEffectsLive",
      "undo": "Update-VisualEffectsLive",
      "test": "Test-VisualEffects"
    },
    "Quick": true
  },
  {
    "Id": "EnableHAGS",
    "Category": "Rendimiento",
    "Name": "Programación de GPU acelerada por hardware (HAGS)",
    "Description": "Deja que la placa de video administre su propia memoria y cola de trabajo. Puede mejorar la fluidez en placas modernas y empeorarla en viejas. Requiere driver compatible y reiniciar.",
    "Risk": "Medio",
    "registry": [
      {
        "Path": "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\GraphicsDrivers",
        "Name": "HwSchMode",
        "Type": "DWord",
        "Value": "2",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "EnableLongPaths",
    "Category": "Rendimiento",
    "Name": "Habilitar rutas largas",
    "Description": "Permite rutas de más de 260 caracteres. Evita errores en herramientas de desarrollo, node_modules y copias de carpetas muy anidadas.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\FileSystem",
        "Name": "LongPathsEnabled",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "0"
      }
    ]
  },
  {
    "Id": "DisableHibernation",
    "Category": "Rendimiento",
    "Name": "Desactivar hibernación e Inicio rápido",
    "Description": "Hibernar guarda tu sesión en el disco (el archivo hiberfil.sys, varios GB) y apaga la PC. Inicio rápido usa ese mismo archivo para arrancar un poco más rápido, pero el apagado no queda limpio. Este ajuste apaga las dos cosas y libera ese espacio. Suspender y Reiniciar no cambian. No lo uses en una notebook que dependa de hibernar.",
    "Risk": "Medio",
    "registry": [
      {
        "Path": "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Power",
        "Name": "HiberbootEnabled",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "commands": {
      "apply": "& powercfg.exe /h off; if ($LASTEXITCODE -ne 0) { throw 'powercfg no pudo desactivar la hibernación.' }",
      "undo": "& powercfg.exe /h on; if ($LASTEXITCODE -ne 0) { throw 'powercfg no pudo reactivar la hibernación.' }",
      "test": "$p = Get-ItemProperty 'HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Power' -ErrorAction SilentlyContinue; $f = Get-ItemProperty 'HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Power' -ErrorAction SilentlyContinue; ($p.HibernateEnabled -eq 0) -and ($f.HiberbootEnabled -eq 0)"
    },
    "Optional": true,
    "OptionalGroup": "Energía y arranque",
    "OptionalPage": "Optimizar"
  },
  {
    "Id": "DisableSecurityHealthTray",
    "Category": "Rendimiento",
    "Quick": true,
    "Risk": "Bajo",
    "Name": "Quitar SecurityHealthSystray.exe del arranque",
    "Description": "Evita que el ícono de Seguridad de Windows (SecurityHealthSystray.exe) se cargue al iniciar sesión. Un proceso menos al arrancar. La protección de Windows sigue activa; lo que perdés es el ícono de la bandeja y sus avisos.",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Explorer\\StartupApproved\\Run",
        "Name": "SecurityHealth",
        "Type": "Binary",
        "Value": "03,00,00,00,00,00,00,00,00,00,00,00",
        "OriginalValue": "02,00,00,00,00,00,00,00,00,00,00,00"
      }
    ]
  },
  {
    "Id": "DisableServices",
    "Category": "Servicios",
    "Name": "Desactivar servicios innecesarios",
    "Description": "Desactiva servicios que casi nadie usa: archivos sin conexión (CscService), mapas descargados (MapsBroker), modo demo de tienda (RetailDemo), informe de errores (WerSvc), WAP Push (dmwappushservice), modo quiosco (AssignedAccessManagerSvc), bloqueo de diálogos (DialogBlockingService), control parental (WpcMonSvc), Insider (wisvc), uso compartido de Media Player (WMPNetworkSvc), Geolocalización, Tarjeta inteligente y su directiva, servicios de integración de Hyper-V para invitados, Escritorio remoto, zona móvil y administración de radio. Pone StorSvc en Manual. Ojo: sin la administración de radio se pierde el modo avión y el interruptor de Bluetooth; sin la zona móvil no podés compartir tu conexión. No lo uses en PCs de empresa, si estás en Insider, si te conectás a esta PC por Escritorio remoto, si usás tarjeta inteligente (token USB, DNI electrónico) ni si corrés Windows dentro de una máquina virtual de Hyper-V.",
    "Risk": "Medio",
    "service": [
      {
        "Name": "CscService",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "MapsBroker",
        "StartupType": "Disabled",
        "OriginalType": "Automatic"
      },
      {
        "Name": "RetailDemo",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "WerSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "dmwappushservice",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "AssignedAccessManagerSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "DialogBlockingService",
        "StartupType": "Disabled",
        "OriginalType": "Disabled"
      },
      {
        "Name": "WpcMonSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "wisvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "WMPNetworkSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "StorSvc",
        "StartupType": "Manual",
        "OriginalType": "Automatic"
      },
      {
        "Name": "lfsvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "SCardSvr",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "SCPolicySvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmicvss",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmicvmsession",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmicrdv",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmictimesync",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmicheartbeat",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmickvpexchange",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "vmicshutdown",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "HvHost",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "TermService",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "SessionEnv",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "icssvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "RmSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableXboxServices",
    "Category": "Servicios",
    "Name": "Desactivar servicios de Xbox",
    "Description": "Apaga los servicios de Xbox Live (XblAuthManager, XblGameSave, XboxNetApiSvc, XboxGipSvc). No lo actives si usás Game Pass, la app de Xbox o juegos que piden iniciar sesión con Xbox.",
    "Risk": "Medio",
    "service": [
      {
        "Name": "XblAuthManager",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "XblGameSave",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "XboxNetApiSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "XboxGipSvc",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      }
    ],
    "Optional": true,
    "OptionalGroup": "Servicios",
    "OptionalPage": "Optimizar"
  },
  {
    "Id": "DisableSysMain",
    "Category": "Servicios",
    "Name": "Desactivar SysMain (Superfetch)",
    "Description": "Deja de precargar apps en memoria. Tiene sentido si tu Windows está en un SSD. En un disco mecánico (HDD) puede empeorar la velocidad, así que no lo actives.",
    "Risk": "Medio",
    "service": [
      {
        "Name": "SysMain",
        "StartupType": "Disabled",
        "OriginalType": "Automatic"
      }
    ],
    "Optional": true,
    "OptionalGroup": "Servicios",
    "OptionalPage": "Optimizar"
  },
  {
    "Id": "DisablePrintSpooler",
    "Category": "Servicios",
    "Name": "Desactivar servicios de impresión",
    "Description": "Apaga la cola de impresión, las extensiones y notificaciones de impresora, la configuración de dispositivos de impresión y el intermediario de impresión y escaneo. Solo si no imprimís nunca: sin esto tampoco funciona \"Microsoft Print to PDF\".",
    "Risk": "Medio",
    "service": [
      {
        "Name": "Spooler",
        "StartupType": "Disabled",
        "OriginalType": "Automatic"
      },
      {
        "Name": "PrintNotify",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "PrintDeviceConfigurationService",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      },
      {
        "Name": "PrintScanBrokerService",
        "StartupType": "Disabled",
        "OriginalType": "Manual"
      }
    ],
    "Optional": true,
    "OptionalGroup": "Servicios",
    "OptionalPage": "Optimizar"
  },
  {
    "Id": "ClassicContextMenu",
    "Category": "Interfaz",
    "Name": "Menú contextual clásico",
    "Description": "Vuelve el clic derecho completo de Windows 10, sin tener que tocar \"Mostrar más opciones\". Reinicia el Explorador (la barra parpadea un instante).",
    "Risk": "Bajo",
    "commands": {
      "apply": "New-Item -Path 'HKCU:\\Software\\Classes\\CLSID\\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\\InprocServer32' -Value '' -Force | Out-Null; Restart-Explorer",
      "undo": "Remove-Item -Path 'HKCU:\\Software\\Classes\\CLSID\\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}' -Recurse -Force -ErrorAction SilentlyContinue; Restart-Explorer",
      "test": "Test-Path 'HKCU:\\Software\\Classes\\CLSID\\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\\InprocServer32'"
    },
    "Optional": true,
    "OptionalGroup": "Personalización",
    "OptionalPage": "Personalizar"
  },
  {
    "Id": "EndTaskRightClick",
    "Category": "Interfaz",
    "Name": "Finalizar tarea con clic derecho",
    "Description": "Agrega \"Finalizar tarea\" al clic derecho de los íconos de la barra de tareas. Sirve para cerrar apps trabadas sin abrir el Administrador de tareas.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced\\TaskbarDeveloperSettings",
        "Name": "TaskbarEndTask",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "DisableSnapBar",
    "Category": "Interfaz",
    "Name": "Quitar la barra de Snap Layouts al arrastrar",
    "Description": "Desactiva la barra de diseños que aparece arriba de la pantalla cuando arrastrás una ventana hacia el borde superior. El ajuste de ventanas con Win+flechas y al arrastrar a los costados sigue funcionando igual. Reinicia el Explorador (la barra parpadea un instante). Si no se nota el cambio enseguida, cerrá sesión.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "EnableSnapBar",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "commands": {
      "apply": "Restart-Explorer",
      "undo": "Restart-Explorer"
    },
    "Optional": true,
    "OptionalGroup": "Personalización",
    "OptionalPage": "Personalizar"
  },
  {
    "Id": "DisableMouseAcceleration",
    "Category": "Interfaz",
    "Name": "Desactivar aceleración del mouse",
    "Description": "El puntero responde siempre igual a tu movimiento (ideal para juegos y diseño). Se aplica al volver a iniciar sesión.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Control Panel\\Mouse",
        "Name": "MouseSpeed",
        "Type": "String",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKCU:\\Control Panel\\Mouse",
        "Name": "MouseThreshold1",
        "Type": "String",
        "Value": "0",
        "OriginalValue": "6"
      },
      {
        "Path": "HKCU:\\Control Panel\\Mouse",
        "Name": "MouseThreshold2",
        "Type": "String",
        "Value": "0",
        "OriginalValue": "10"
      }
    ],
    "Quick": true
  },
  {
    "Id": "ShowFileExtensions",
    "Category": "Interfaz",
    "Name": "Mostrar extensiones de archivo",
    "Description": "Muestra .exe, .pdf, etc. en el Explorador. Mejora la seguridad.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "HideFileExt",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "Quick": true
  },
  {
    "Id": "ShowHiddenFiles",
    "Category": "Interfaz",
    "Name": "Mostrar archivos ocultos",
    "Description": "Muestra archivos y carpetas ocultos en el Explorador.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "Hidden",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "2"
      }
    ],
    "Quick": true
  },
  {
    "Id": "HideGallery",
    "Category": "Interfaz",
    "Name": "Quitar Galería del Explorador",
    "Description": "Oculta Galería del panel de navegación del Explorador de archivos. No toca Inicio. Reinicia el Explorador (parpadea un instante).",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Classes\\CLSID\\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}",
        "Name": "System.IsPinnedToNameSpaceTree",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "commands": {
      "apply": "Restart-Explorer",
      "undo": "Restart-Explorer"
    },
    "Quick": true
  },
  {
    "Id": "DisableStickyKeys",
    "Category": "Interfaz",
    "Name": "Desactivar atajos de Sticky Keys y Filter Keys",
    "Description": "Se terminan los popups al apretar Shift 5 veces (Sticky Keys), mantener Shift 8 segundos (Filter Keys) o Num Lock 5 segundos (Toggle Keys). Muy útil si jugás.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Control Panel\\Accessibility\\StickyKeys",
        "Name": "Flags",
        "Type": "String",
        "Value": "506",
        "OriginalValue": "510"
      },
      {
        "Path": "HKCU:\\Control Panel\\Accessibility\\Keyboard Response",
        "Name": "Flags",
        "Type": "String",
        "Value": "122",
        "OriginalValue": "126"
      },
      {
        "Path": "HKCU:\\Control Panel\\Accessibility\\ToggleKeys",
        "Name": "Flags",
        "Type": "String",
        "Value": "58",
        "OriginalValue": "62"
      }
    ],
    "Quick": true
  },
  {
    "Id": "HideShortcutArrow",
    "Category": "Interfaz",
    "Name": "Quitar flecha de los accesos directos",
    "Description": "Saca la flechita que aparece sobre los íconos de accesos directos, con un ícono transparente propio guardado en C:\\Windows\\blank.ico. Limpia la caché de íconos y reinicia el Explorador. A veces hace falta cerrar sesión para que se vea bien.",
    "Risk": "Bajo",
    "commands": {
      "apply": "Hide-ShortcutArrow",
      "undo": "Show-ShortcutArrow",
      "test": "Test-ShortcutArrowHidden"
    },
    "Optional": true,
    "OptionalGroup": "Personalización",
    "SignOutHint": true,
    "OptionalPage": "Personalizar"
  },
  {
    "Id": "HideSleepOption",
    "Category": "Interfaz",
    "Name": "Quitar \"Suspender\" del menú de apagado",
    "Description": "Saca la opción Suspender del menú de energía del Inicio, de Win+X, de Alt+F4 y de Ctrl+Alt+Supr. No desactiva la suspensión de la PC: solo la oculta de esos menús. Si no se ve el cambio enseguida, cerrá sesión.",
    "Risk": "Bajo",
    "Optional": true,
    "OptionalGroup": "Personalización",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Explorer\\FlyoutMenuSettings",
        "Name": "ShowSleepOption",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\PolicyManager\\default\\Start\\HideSleep",
        "Name": "value",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "0"
      }
    ],
    "commands": {
      "apply": "Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue",
      "undo": "Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue"
    },
    "OptionalPage": "Personalizar"
  },
  {
    "Id": "CleanTaskbar",
    "Category": "Barra de tareas",
    "Name": "Barra de tareas limpia",
    "Description": "Oculta la búsqueda y la vista de tareas, y quita Widgets (desinstala su paquete). Deja la barra solo con tus apps. Reinicia el Explorador (la barra parpadea un instante).",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Search",
        "Name": "SearchboxTaskbarMode",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "3"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "ShowTaskViewButton",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "commands": {
      "apply": "Remove-Widgets; Restart-Explorer",
      "undo": "Restore-Widgets; Restart-Explorer"
    },
    "Quick": true
  },
  {
    "Id": "UnpinTaskbarApps",
    "Kind": "action",
    "Category": "Barra de tareas",
    "Name": "Desanclar todas las apps de la barra",
    "Description": "Saca de la barra de tareas todo lo que viene anclado (Edge, Store, Correo, etc.) para que la armes a tu gusto. Después podés volver a anclar lo que quieras.",
    "Risk": "Bajo",
    "Confirm": "Se van a desanclar TODAS las apps de la barra de tareas de este usuario.\n\nEl Explorador se reinicia y la barra parpadea un instante. Podés volver a anclar apps cuando quieras.\n\n¿Continuar?",
    "commands": {
      "apply": "Remove-Item -Path 'HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Taskband' -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item -Path (Join-Path $env:APPDATA 'Microsoft\\Internet Explorer\\Quick Launch\\User Pinned\\TaskBar\\*') -Force -ErrorAction SilentlyContinue; Restart-Explorer"
    },
    "Quick": true
  },
  {
    "Id": "CleanStartMenu",
    "Category": "Menú Inicio",
    "Name": "Menú Inicio limpio",
    "Description": "Quita todo lo anclado de tu menú Inicio y aplica una lista de anclados vacía para usuarios nuevos. Guarda una copia de tus anclados para poder revertir. En Windows Home la política puede ser ignorada.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\Explorer",
        "Name": "ConfigureStartPins",
        "Type": "String",
        "Value": "{\"pinnedList\":[]}",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "commands": {
      "apply": "Clear-StartMenuPins",
      "undo": "Restore-StartMenuPins"
    },
    "Quick": true
  },
  {
    "Id": "HideStartRecommendations",
    "Category": "Menú Inicio",
    "Name": "Ocultar recomendaciones del menú Inicio",
    "Description": "Esconde la sección Recomendados y las sugerencias de apps y sitios. En Windows Home la sección queda visible pero vacía. 26H2 también deja ocultar secciones desde Configuración.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Policies\\Microsoft\\Windows\\Explorer",
        "Name": "HideRecommendedSection",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced",
        "Name": "Start_IrisRecommendations",
        "Type": "DWord",
        "Value": "0",
        "OriginalValue": "1"
      }
    ],
    "Quick": true
  },
  {
    "Id": "SoundTweaks",
    "Category": "Sonido",
    "Name": "Sonido: sin ducking en llamadas y sin sonido de inicio",
    "Description": "Windows deja de bajar el volumen de lo que escuchás cuando detecta una llamada (Discord, Teams, etc.) y se silencia el sonido de arranque.",
    "Risk": "Bajo",
    "registry": [
      {
        "Path": "HKCU:\\Software\\Microsoft\\Multimedia\\Audio",
        "Name": "UserDuckingPreference",
        "Type": "DWord",
        "Value": "3",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Authentication\\LogonUI\\BootAnimation",
        "Name": "DisableStartupSound",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      },
      {
        "Path": "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System",
        "Name": "DisableStartupSound",
        "Type": "DWord",
        "Value": "1",
        "OriginalValue": "<RemoveEntry>"
      }
    ],
    "Quick": true
  },
  {
    "Id": "CleanTempFiles",
    "Kind": "action",
    "Category": "Limpieza",
    "Name": "Limpiar archivos temporales",
    "Description": "Borra los temporales del usuario y de Windows y te dice cuánto espacio liberó. Los archivos en uso se saltean.",
    "Risk": "Bajo",
    "commands": {
      "apply": "Clear-TempFiles"
    }
  },
  {
    "Id": "RemoveBloatApps",
    "Kind": "action",
    "Category": "Limpieza",
    "Name": "Quitar apps preinstaladas innecesarias",
    "Description": "Desinstala Noticias, Clima y el resto de apps de Bing (Búsqueda, Finanzas, Deportes), Obtener ayuda, Consejos, Solitario, Feedback Hub, Clipchamp, Office Hub, Contactos, Power Automate, To Do, Cortana, Cámara, Reloj, Family Safety, Teams, Outlook nuevo, Phone Link y Dispositivos móviles (Enlace móvil), Quick Assist, Grabadora de sonido, Notas rápidas, Dev Home, Start Experiences App, Escritorio remoto (app de la Store y Conexión a Escritorio remoto clásica, en Windows 11 23H2 o superior) y las apps de Xbox (Xbox, Xbox Live, Game Bar, Game Assist de Edge). No toca la Store, Fotos ni la Calculadora. Windows puede pedir reiniciar al terminar.",
    "Risk": "Medio",
    "Confirm": "Se van a desinstalar las apps preinstaladas de la lista (incluidas Cámara, Reloj, Teams, Outlook nuevo, Phone Link y Dispositivos móviles, Quick Assist, Grabadora, Notas rápidas, Dev Home, Start Experiences App, Escritorio remoto (Store y Conexión a Escritorio remoto clásica), las apps de Bing y las de Xbox) para todos los usuarios.\n\nOjo con Xbox: al quitar Xbox Identity Provider algunos juegos de la Store o Game Pass pueden dejar de iniciar sesión, y con un procesador AMD Ryzen X3D o si usás Win+Alt+B (HDR) conviene dejar Game Bar.\n\nAl quitar Conexión a Escritorio remoto, Windows puede pedir reiniciar la PC: guardá tu trabajo antes.\n\nSe pueden volver a instalar desde la Microsoft Store, pero este botón no las restaura.\n\n¿Continuar?",
    "appx": [
      "Microsoft.BingSearch*",
      "Microsoft.BingNews*",
      "Microsoft.BingWeather*",
      "Microsoft.BingFinance*",
      "Microsoft.BingSports*",
      "Microsoft.GetHelp",
      "Microsoft.Getstarted",
      "Microsoft.MicrosoftSolitaireCollection",
      "Microsoft.WindowsFeedbackHub",
      "Clipchamp.Clipchamp",
      "Microsoft.MicrosoftOfficeHub",
      "Microsoft.People",
      "Microsoft.PowerAutomateDesktop",
      "Microsoft.Todos",
      "Microsoft.549981C3F5F10",
      "Microsoft.WindowsCamera",
      "Microsoft.WindowsAlarms",
      "MicrosoftCorporationII.MicrosoftFamily",
      "MSTeams",
      "MicrosoftTeams",
      "Microsoft.OutlookForWindows",
      "Microsoft.YourPhone*",
      "MicrosoftWindows.CrossDevice*",
      "MicrosoftCorporationII.QuickAssist",
      "Microsoft.WindowsSoundRecorder",
      "Microsoft.MicrosoftStickyNotes",
      "Microsoft.Windows.DevHome*",
      "Microsoft.StartExperiencesApp*",
      "Microsoft.RemoteDesktop*",
      "Microsoft.Xbox.TCUI*",
      "Microsoft.XboxApp*",
      "Microsoft.GamingApp*",
      "Microsoft.XboxGameOverlay*",
      "Microsoft.XboxGamingOverlay*",
      "Microsoft.XboxIdentityProvider*",
      "Microsoft.XboxSpeechToTextOverlay*",
      "Microsoft.XboxGameCallableUI*",
      "Microsoft.Edge.GameAssist*"
    ],
    "Quick": true,
    "capabilities": [
      "App.Support.QuickAssist"
    ],
    "processes": [
      "DevHome",
      "CrossDeviceResume",
      "PhoneExperienceHost",
      "YourPhone",
      "GameBar",
      "GameBarFTServer",
      "GameBarPresenceWriter"
    ],
    "commands": {
      "apply": "Disable-GameBarIntegration; $b = [Environment]::OSVersion.Version.Build; $m = Join-Path $env:SystemRoot 'System32\\mstsc.exe'; if ($b -lt 22631) { Write-Log '  Conexión a Escritorio remoto: requiere Windows 11 23H2 o superior, se omite.' } elseif (-not (Test-Path $m)) { Write-Log '  Conexión a Escritorio remoto: ya no está instalada.' } else { Write-Log '  Desinstalando Conexión a Escritorio remoto (Windows puede pedir reiniciar)...'; Start-Process -FilePath $m -ArgumentList '/uninstall' -Wait }"
    }
  },
  {
    "Id": "RemoveOneDrive",
    "Kind": "action",
    "Category": "Limpieza",
    "Name": "Quitar Microsoft OneDrive",
    "Description": "Cierra y desinstala OneDrive. Revisá antes que no tengas archivos sin sincronizar. Se puede volver a instalar desde la web de Microsoft o con winget.",
    "Risk": "Medio",
    "Confirm": "Se va a desinstalar OneDrive.\n\nSi tenés archivos sin terminar de sincronizar, revisalos antes. Los archivos ya descargados en tu PC no se borran.\n\n¿Continuar?",
    "commands": {
      "apply": "Remove-OneDrive"
    },
    "Quick": true
  },
  {
    "Id": "RemoveLegacyFeatures",
    "Kind": "action",
    "Category": "Limpieza",
    "Name": "Quitar características heredadas (lista segura)",
    "Description": "Quita componentes viejos que casi nadie usa: Grabador de pasos, Panel de entrada matemática, Fax y Escáner, Windows Media Player clásico, PowerShell 2.0, SMB1, Work Folders y XPS Services. Solo toca lo que esté instalado. Puede tardar un par de minutos.",
    "Risk": "Medio",
    "Confirm": "Se van a quitar componentes heredados de Windows (Grabador de pasos, Fax y Escáner, Media Player clásico, PowerShell 2.0, SMB1, Work Folders, XPS Services).\n\nPuede tardar un par de minutos y no se revierte con este botón.\n\n¿Continuar?",
    "commands": {
      "apply": "Remove-LegacyFeatures"
    },
    "Quick": true
  },
  {
    "Id": "RemoveGameBar",
    "Kind": "action",
    "Category": "Limpieza",
    "Risk": "Medio",
    "Optional": true,
    "OptionalPage": "Optimizar",
    "OptionalGroup": "Aplicaciones",
    "Name": "Desinstalar Xbox Game Bar",
    "Description": "Desinstala Game Bar (Win+G) y desactiva su integración con juegos y mandos, para que Windows no muestre los avisos de \"ms-gamebar\" y \"ms-gamingoverlay\". Ojo: con procesadores AMD Ryzen X3D, Windows usa Game Bar para decidir qué núcleos usar en juegos, y el atajo Win+Alt+B (HDR) también depende de él.",
    "Confirm": "Se va a desinstalar Xbox Game Bar y desactivar su integración.\n\nSi tenés un procesador AMD Ryzen X3D o usás Win+Alt+B para el HDR, conviene dejarlo.\n\n¿Continuar?",
    "appx": [
      "Microsoft.XboxGamingOverlay",
      "Microsoft.XboxGameOverlay"
    ],
    "commands": {
      "apply": "Disable-GameBarIntegration"
    }
  },
  {
    "Id": "RemoveEdge",
    "Kind": "action",
    "Category": "Limpieza",
    "Risk": "Alto",
    "Name": "Quitar Microsoft Edge (desinstalar por completo)",
    "Description": "Desinstala Edge por completo con 4 métodos, del más suave al más fuerte: el desinstalador propio, el truco del Edge heredado, la política de Edge Update y la política regional de Windows (la que habilita la desinstalación en la Unión Europea; toca temporalmente un archivo protegido del sistema, con copia de seguridad, y lo restaura). Al terminar bloquea su reinstalación automática. Si ninguno funciona, no cambia nada. No hace falta aplicar antes \"Desactivar Microsoft Edge\": son opciones alternativas.",
    "Confirm": "Se va a intentar desinstalar Microsoft Edge con varios métodos.\n\nEl último modifica temporalmente un archivo protegido de Windows (con copia de seguridad) y lo restaura al terminar. Algunas funciones de Windows (enlaces de ayuda, resultados web) abren Edge, así que asegurate de tener otro navegador.\n\n¿Continuar?",
    "commands": {
      "apply": "Remove-Edge"
    }
  },
  {
    "Id": "RepairSystem",
    "Kind": "action",
    "Category": "Reparación",
    "Name": "Reparar archivos del sistema (DISM + SFC)",
    "Description": "Repara la imagen de Windows y verifica los archivos del sistema. Abre una ventana aparte y puede tardar 10 a 20 minutos.",
    "Risk": "Bajo",
    "commands": {
      "apply": "Start-Process powershell -ArgumentList '-NoExit','-Command','DISM /Online /Cleanup-Image /RestoreHealth; sfc /scannow'"
    }
  },
  {
    "Id": "ResetNetwork",
    "Kind": "action",
    "Category": "Reparación",
    "Name": "Reiniciar la red",
    "Description": "Limpia la caché DNS y restablece Winsock y la pila TCP/IP. Soluciona problemas de conexión. Requiere reiniciar la PC y puede borrar una IP fija configurada.",
    "Risk": "Medio",
    "Confirm": "Se va a restablecer la pila de red (DNS, Winsock y TCP/IP).\n\nSi usás IP fija, tendrás que configurarla de nuevo. Después hay que reiniciar la PC.\n\n¿Continuar?",
    "commands": {
      "apply": "ipconfig /flushdns | Out-Null; netsh winsock reset | Out-Null; netsh int ip reset | Out-Null; Write-Log '  Reiniciá la PC para completar el reseteo de red.'"
    }
  }
]
'@ | ConvertFrom-Json

$script:Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="NurOptimizador" Width="1060" Height="720"
        WindowStyle="None" ResizeMode="CanMinimize" AllowsTransparency="False"
        Background="Transparent" WindowStartupLocation="CenterScreen"
        FontFamily="{DynamicResource Nur.Font}" UseLayoutRounding="True" SnapsToDevicePixels="True">
  <!-- Todos los estilos y colores vienen de Controls.xaml + Theme.*.xaml (se fusionan en Initialize-NurTheme).
       Por eso aquí solo se usa DynamicResource. -->
  <Grid>
    <!-- Capa de color sobre el acrílico. Si no hay acrílico, UI.ps1 la cambia por Nur.Bg.Solid -->
    <Border x:Name="Tint" Background="{DynamicResource Nur.Bg.Window}"/>

    <Grid x:Name="Body">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="Auto"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>

      <!-- ============ SIDEBAR (mismo fondo que el resto, sin divisores) ============ -->
      <Border x:Name="Sidebar" Width="232" Visibility="Collapsed" Background="Transparent">
        <Grid Margin="18,26,18,22">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>
          <StackPanel Orientation="Horizontal" Margin="6,0,0,34">
            <Image x:Name="SideLogo" Source="{DynamicResource Nur.AppIcon}" Width="34" Height="34"
                   VerticalAlignment="Center" RenderOptions.BitmapScalingMode="HighQuality"
                   Effect="{DynamicResource Nur.Glow.Soft}"/>
            <StackPanel Margin="12,0,0,0" VerticalAlignment="Center">
              <TextBlock Text="NurOptimizador" FontSize="16" FontWeight="Bold" Foreground="{DynamicResource Nur.Text}"/>
              <TextBlock x:Name="SideVersion" FontSize="11" Foreground="{DynamicResource Nur.Text2}"/>
            </StackPanel>
          </StackPanel>

          <StackPanel Grid.Row="1">
            <RadioButton x:Name="NavOptimizar"     GroupName="nav" Style="{DynamicResource Nur.SidebarItem}" Tag="&#xE945;" Content="Optimizar" IsChecked="True"/>
            <RadioButton x:Name="NavPersonalizar"  GroupName="nav" Style="{DynamicResource Nur.SidebarItem}" Tag="&#xE771;" Content="Personalizar"/>
            <RadioButton x:Name="NavMantenimiento" GroupName="nav" Style="{DynamicResource Nur.SidebarItem}" Tag="&#xE713;" Content="Mantenimiento"/>
            <RadioButton x:Name="NavComandos"      GroupName="nav" Style="{DynamicResource Nur.SidebarItem}" Tag="&#xE756;" Content="Activar Windows"/>
            <RadioButton x:Name="NavRegistro"      GroupName="nav" Style="{DynamicResource Nur.SidebarItem}" Tag="&#xE8A5;" Content="Registro"/>
          </StackPanel>

          <Button x:Name="BtnRestore" Grid.Row="2" Style="{DynamicResource Nur.RestoreCard}" Content="Crear punto de restauración"/>
        </Grid>
      </Border>

      <!-- ============ CONTENIDO ============ -->

      <Grid x:Name="ContentArea" Grid.Column="1" Margin="32,76,32,20" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/><RowDefinition Height="*"/>
        </Grid.RowDefinitions>

        <StackPanel x:Name="PageHeader" Margin="0,0,0,16">
          <TextBlock x:Name="PageTitle" Style="{DynamicResource Nur.PageTitle}"/>
          <TextBlock x:Name="PageSub" Style="{DynamicResource Nur.Subtitle}" Margin="0,2,0,0" TextWrapping="Wrap"/>
        </StackPanel>

        <Grid Grid.Row="1">
          <ScrollViewer x:Name="PageOptimizar" VerticalScrollBarVisibility="Auto">
            <StackPanel Margin="0,0,10,24">
              <!-- Hero: tarjeta ancha (70%) + tarjeta destacada (30%) -->
              <Grid x:Name="HeroCard" Height="236" Margin="0,0,0,30">
                <Grid.ColumnDefinitions><ColumnDefinition Width="7*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="3*"/></Grid.ColumnDefinitions>

                <Border CornerRadius="16" ClipToBounds="True" Background="{DynamicResource Nur.Hero.Left}"
                        BorderBrush="{DynamicResource Nur.Hero.Border}" BorderThickness="1">
                  <Grid Margin="28,22,28,24">
                    <TextBlock Text="&#xE945;" FontFamily="{DynamicResource Nur.Icons}" FontSize="200" Opacity="0.07" IsHitTestVisible="False"
                               Foreground="{DynamicResource Nur.Accent}" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,-10,0"/>
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Top" HorizontalAlignment="Left">
                      <Border CornerRadius="8" Padding="11,4" Margin="0,0,8,0" Background="{DynamicResource Nur.Hero.Chip}">
                        <TextBlock Text="Rendimiento" FontSize="11.5" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Text}"/></Border>
                      <Border CornerRadius="8" Padding="11,4" Margin="0,0,8,0" Background="{DynamicResource Nur.Hero.Chip}">
                        <TextBlock Text="Privacidad" FontSize="11.5" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Text}"/></Border>
                      <Border CornerRadius="8" Padding="11,4" Background="{DynamicResource Nur.Hero.Chip}">
                        <TextBlock Text="Baja Latencia" FontSize="11.5" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Text}"/></Border>
                    </StackPanel>
                    <StackPanel VerticalAlignment="Bottom" HorizontalAlignment="Left" MaxWidth="470">
                      <TextBlock Text="Optimización Windows 11" FontSize="34" FontWeight="Bold" Foreground="{DynamicResource Nur.Text}" TextWrapping="Wrap"/>
                      <TextBlock Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,8,0,0"
                                 Text="Menos telemetría, menos procesos en segundo plano y un sistema más ágil. Cada ajuste se puede revertir."/>
                      <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
                        <TextBlock x:Name="HeroSystem" FontSize="12" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Accent.Fg}" Text="-"/>
                        <TextBlock Text="  ·  " FontSize="12" Foreground="{DynamicResource Nur.Text2}"/>
                        <TextBlock x:Name="HeroQuick" FontSize="12" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Accent.Fg}" Text="-"/>
                        <TextBlock Text=" recomendados" FontSize="12" Foreground="{DynamicResource Nur.Text2}"/>
                      </StackPanel>
                    </StackPanel>
                  </Grid>
                </Border>

                <Border Grid.Column="2" CornerRadius="16" Background="{DynamicResource Nur.Hero.Right}">
                  <Grid Margin="22,20,22,20">
                    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                    <TextBlock Text="Perfil Recomendado" FontSize="21" FontWeight="Bold" Foreground="#FFFFFF" TextWrapping="Wrap"/>
                    <TextBlock Grid.Row="1" Margin="0,6,0,0" FontSize="12.5" Foreground="#CCFFFFFF" TextWrapping="Wrap" TextTrimming="CharacterEllipsis" MaxHeight="52"
                               Text="Aplica de una vez los ajustes recomendados de rendimiento y privacidad."/>
                    <StackPanel Grid.Row="2" VerticalAlignment="Bottom" Orientation="Horizontal" Margin="0,0,0,12">
                      <TextBlock x:Name="HeroActive" FontSize="22" FontWeight="Bold" Foreground="#FFFFFF" Text="-" VerticalAlignment="Bottom"/>
                      <TextBlock Text="  ajustes activos" FontSize="11.5" Foreground="#B3FFFFFF" VerticalAlignment="Bottom" Margin="0,0,0,3"/>
                    </StackPanel>
                    <Button x:Name="HeroApply" Grid.Row="3" Style="{DynamicResource Nur.Button.Glass}">
                      <Grid>
                        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                        <TextBlock Text="Aplicar todo" VerticalAlignment="Center"/>
                        <TextBlock Grid.Column="1" Text="&#xE945;" FontFamily="{DynamicResource Nur.Icons}" FontSize="15" VerticalAlignment="Center"/>
                      </Grid>
                    </Button>
                  </Grid>
                </Border>
              </Grid>

              <Grid Margin="2,0,0,14">
                <TextBlock Text="Ajustes disponibles" FontSize="18" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Text}"/>
                <TextBlock x:Name="AvailCount" HorizontalAlignment="Right" VerticalAlignment="Center" FontSize="12" Foreground="{DynamicResource Nur.Accent.Fg}"/>
              </Grid>
              <StackPanel x:Name="PanelOptimizar"/>
            </StackPanel>
          </ScrollViewer>
          <ScrollViewer x:Name="PagePersonalizar" VerticalScrollBarVisibility="Auto" Visibility="Collapsed"><StackPanel x:Name="PanelPersonalizar" Margin="0,0,10,24"/></ScrollViewer>
          <ScrollViewer x:Name="PageMantenimiento" VerticalScrollBarVisibility="Auto" Visibility="Collapsed"><StackPanel x:Name="PanelMantenimiento" Margin="0,0,10,24"/></ScrollViewer>

          <ScrollViewer x:Name="PageComandos" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
            <StackPanel Margin="0,0,10,24">
              <Border Style="{DynamicResource Nur.Card}" Padding="24">
                <StackPanel>
                  <TextBlock x:Name="CmdHeading" FontSize="18" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Text}" TextWrapping="Wrap"/>
                  <TextBlock x:Name="CmdIntro" Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,6,0,18"/>
                  <Button x:Name="CmdRun" Style="{DynamicResource Nur.Button.Primary}" HorizontalAlignment="Left" MinWidth="160"/>
                </StackPanel>
              </Border>
              <StackPanel x:Name="PanelComandos" Visibility="Collapsed"/>
            </StackPanel>
          </ScrollViewer>

          <Border x:Name="PageRegistro" Style="{DynamicResource Nur.Card}" Margin="0,0,10,24" Visibility="Collapsed">
            <TextBox x:Name="LogBox" Style="{DynamicResource Nur.PlainTextBox}" IsReadOnly="True" Padding="16"
                     FontFamily="Cascadia Mono, Consolas" FontSize="12" TextWrapping="Wrap"
                     VerticalScrollBarVisibility="Auto" Foreground="{DynamicResource Nur.Text2}"/>
          </Border>
        </Grid>
      </Grid>

      <!-- ============ ASISTENTE ============ -->
      <Grid x:Name="Wizard" Grid.ColumnSpan="2" Margin="0,56,0,0">
        <Grid MaxWidth="560" Margin="32,0">

          <StackPanel x:Name="WzRestore" VerticalAlignment="Center" Margin="0,0,0,56">
            <Border Width="56" Height="56" CornerRadius="16" HorizontalAlignment="Left" Margin="0,0,0,18"
                    Background="{DynamicResource Nur.Accent.Grad}" Effect="{DynamicResource Nur.Glow.Soft}">
              <TextBlock Text="&#xE777;" FontFamily="{DynamicResource Nur.Icons}" FontSize="26"
                         Foreground="{DynamicResource Nur.Accent.Text}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <TextBlock Text="Punto de restauración" Style="{DynamicResource Nur.PageTitle}"/>
            <TextBlock Style="{DynamicResource Nur.Desc}" FontSize="14" Margin="0,8,0,24"
                       Text="Antes de tocar nada, conviene crear un punto de restauración de Windows. Si algo sale mal, podés volver atrás."/>
            <StackPanel x:Name="WzRestoreButtons">
              <Button x:Name="WzRestoreYes" Style="{DynamicResource Nur.Button.Primary}" Content="Crear punto de restauración" Padding="16,10"/>
              <Button x:Name="WzRestoreNo" Style="{DynamicResource Nur.Button}" Content="Omitir" Margin="0,10,0,0" Padding="16,10"/>
            </StackPanel>
            <StackPanel x:Name="WzRestoreBusy" Visibility="Collapsed">
              <TextBlock Text="Creando punto de restauración..." Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,0,0,10"/>
              <ProgressBar IsIndeterminate="True" Height="4" BorderThickness="0"
                           Foreground="{DynamicResource Nur.Accent}" Background="{DynamicResource Nur.Bg.Input}"/>
            </StackPanel>
          </StackPanel>

              <StackPanel x:Name="WzMode" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">
            <TextBlock Text="¿Cómo querés optimizar?" Style="{DynamicResource Nur.PageTitle}"/>
            <TextBlock x:Name="WzVersion" Style="{DynamicResource Nur.Subtitle}" Margin="0,2,0,24"/>

            <!-- Modo rápido -->
            <Button x:Name="WzQuick" Style="{DynamicResource Nur.CardButton}">
              <Grid>
                <Grid.ColumnDefinitions>
                  <ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <Border Width="56" Height="56" CornerRadius="16" VerticalAlignment="Top" Background="{DynamicResource Nur.Accent.Grad}"
                        Effect="{DynamicResource Nur.Glow.Soft}">
                  <TextBlock Text="&#xE945;" FontFamily="{DynamicResource Nur.Icons}" FontSize="26"
                             Foreground="{DynamicResource Nur.Accent.Text}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Border>
                <StackPanel Grid.Column="1" Margin="18,0,12,0" VerticalAlignment="Center">
                  <StackPanel Orientation="Horizontal">
                    <TextBlock Text="Modo rápido" Style="{DynamicResource Nur.Name}" FontSize="17" VerticalAlignment="Center"/>
                    <Border CornerRadius="6" Padding="8,2" Margin="10,0,0,0" Background="{DynamicResource Nur.Accent.Soft}" VerticalAlignment="Center">
                      <TextBlock Text="Recomendado" FontSize="10.5" FontWeight="SemiBold" Foreground="{DynamicResource Nur.Accent.Fg}"/>
                    </Border>
                  </StackPanel>
                  <TextBlock x:Name="WzQuickDesc" Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,6,0,0"/>
                </StackPanel>
                <TextBlock Grid.Column="2" Text="&#xE76C;" FontFamily="{DynamicResource Nur.Icons}" FontSize="14"
                           Foreground="{DynamicResource Nur.Text2}" VerticalAlignment="Center"/>
              </Grid>
            </Button>

            <!-- Modo avanzado -->
            <Button x:Name="WzAdvanced" Style="{DynamicResource Nur.CardButton}" Margin="0,14,0,0">
              <Grid>
                <Grid.ColumnDefinitions>
                  <ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <Border Width="56" Height="56" CornerRadius="16" VerticalAlignment="Top"
                        Background="{DynamicResource Nur.Bg.Input}" BorderBrush="{DynamicResource Nur.Border.Spec}" BorderThickness="1">
                  <TextBlock Text="&#xE713;" FontFamily="{DynamicResource Nur.Icons}" FontSize="24"
                             Foreground="{DynamicResource Nur.Accent.Fg}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Border>
                <StackPanel Grid.Column="1" Margin="18,0,12,0" VerticalAlignment="Center">
                  <TextBlock Text="Modo avanzado" Style="{DynamicResource Nur.Name}" FontSize="17"/>
                  <TextBlock x:Name="WzAdvDesc" Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,6,0,0"/>
                </StackPanel>
                <TextBlock Grid.Column="2" Text="&#xE76C;" FontFamily="{DynamicResource Nur.Icons}" FontSize="14"
                           Foreground="{DynamicResource Nur.Text2}" VerticalAlignment="Center"/>
              </Grid>
            </Button>
          </StackPanel>

          <StackPanel x:Name="WzProgress" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">
            <TextBlock x:Name="WzProgTitle" Style="{DynamicResource Nur.PageTitle}" TextWrapping="Wrap"/>
            <ProgressBar x:Name="WzProgBar" Style="{DynamicResource Nur.Progress}" Margin="0,24,0,12"/>
            <Grid>
              <TextBlock x:Name="WzProgText" Style="{DynamicResource Nur.Desc}" FontSize="13" TextTrimming="CharacterEllipsis" Margin="0,0,80,0"/>
              <TextBlock x:Name="WzProgCount" Style="{DynamicResource Nur.Desc}" FontSize="13" HorizontalAlignment="Right"/>
            </Grid>
          </StackPanel>

          <Grid x:Name="WzOptional" Visibility="Collapsed" Margin="0,16,0,24">
            <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
            <StackPanel Margin="0,0,0,14">
              <TextBlock x:Name="WzOptTitle" Style="{DynamicResource Nur.PageTitle}"/>
              <TextBlock x:Name="WzOptSub" Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,6,0,0"/>
            </StackPanel>
            <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="WzOptList" Margin="0,0,8,0"/></ScrollViewer>
            <StackPanel Grid.Row="2" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,14,0,0">
              <Button x:Name="WzOptSkip" Style="{DynamicResource Nur.Button}" Content="Omitir"/>
              <Button x:Name="WzOptApply" Style="{DynamicResource Nur.Button.Primary}" Content="Aplicar seleccionados" Margin="10,0,0,0"/>
            </StackPanel>
          </Grid>

          <StackPanel x:Name="WzEdge" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">
            <TextBlock Text="¿Querés quitar Microsoft Edge?" Style="{DynamicResource Nur.PageTitle}" TextWrapping="Wrap"/>
            <TextBlock Style="{DynamicResource Nur.Desc}" FontSize="14" Margin="0,8,0,24"
                       Text="Algunas funciones de Windows abren Edge: asegurate de tener otro navegador. Es el único ajuste de riesgo alto."/>
            <Button x:Name="WzEdgeYes" Style="{DynamicResource Nur.Button.Danger}" Content="Quitar Edge" Padding="16,10"/>
            <Button x:Name="WzEdgeNo" Style="{DynamicResource Nur.Button}" Content="No quitarlo" Margin="0,10,0,0" Padding="16,10"/>
          </StackPanel>

          <StackPanel x:Name="WzEdgeUpd" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">
            <TextBlock x:Name="WzEdgeUpdNote" Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,0,0,12" Visibility="Collapsed"
                      Foreground="{DynamicResource Nur.Warning.Text}"/>
            <TextBlock Text="¿Desactivar Edge sin desinstalarlo?" Style="{DynamicResource Nur.PageTitle}" TextWrapping="Wrap"/>
            <TextBlock Style="{DynamicResource Nur.Desc}" FontSize="14" Margin="0,8,0,24"
                      Text="Deja Edge instalado pero apagado: sin IA, sin segundo plano, sin promociones y sin actualizaciones."/>
            <Button x:Name="WzEdgeUpdYes" Style="{DynamicResource Nur.Button.Primary}" Content="Desactivar Edge" Padding="16,10"/>
            <Button x:Name="WzEdgeRetry" Style="{DynamicResource Nur.Button}" Content="Volver a intentarlo" Margin="0,10,0,0" Padding="16,10" Visibility="Collapsed"/>
            <Button x:Name="WzEdgeUpdNo" Style="{DynamicResource Nur.Button}" Content="Dejarlo como está" Margin="0,10,0,0" Padding="16,10"/>
          </StackPanel>

          <Grid x:Name="WzApps" Visibility="Collapsed" Margin="0,16,0,24">
            <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
            <StackPanel Margin="0,0,0,14">
              <TextBlock Text="Navegadores y programas" Style="{DynamicResource Nur.PageTitle}"/>
              <TextBlock Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,6,0,0"
                         Text="Marcá lo que quieras instalar. Solo se muestra lo que todavía no tenés."/>
            </StackPanel>
            <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="WzAppsList" Margin="0,0,8,0"/></ScrollViewer>
            <StackPanel Grid.Row="2" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,14,0,0">
              <Button x:Name="WzAppsSkip" Style="{DynamicResource Nur.Button}" Content="Omitir"/>
              <Button x:Name="WzAppsInstall" Style="{DynamicResource Nur.Button.Primary}" Content="Instalar seleccionados" Margin="10,0,0,0"/>
            </StackPanel>
          </Grid>

          <StackPanel x:Name="WzActivate" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">
            <Border Width="56" Height="56" CornerRadius="16" HorizontalAlignment="Left" Margin="0,0,0,18"
                    Background="{DynamicResource Nur.Accent.Grad}" Effect="{DynamicResource Nur.Glow.Soft}">
              <TextBlock Text="&#xE73E;" FontFamily="{DynamicResource Nur.Icons}" FontSize="26"
                        Foreground="{DynamicResource Nur.Accent.Text}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <TextBlock Text="Activar Windows" Style="{DynamicResource Nur.PageTitle}"/>
            <TextBlock x:Name="WzActStatus" Style="{DynamicResource Nur.Desc}" FontSize="14" Margin="0,8,0,0" FontWeight="SemiBold"/>
            <TextBlock Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,6,0,24"
                      Text="Este proceso configura la licencia correspondiente y verifica la activación del sistema de forma automática."/>
            <Button x:Name="WzActApply" Style="{DynamicResource Nur.Button.Primary}" Content="Activar Windows" Padding="16,10"/>
            <Button x:Name="WzActNext" Style="{DynamicResource Nur.Button}" Content="Continuar" Margin="0,10,0,0" Padding="16,10"/>
          </StackPanel>

          <!-- ==========================================================================================
               PESTAÑA PERSONALIZADA DEL ASISTENTE (plantilla para editar)
               - x:Name="WzCustom": el prefijo "Wz" + el nombre que se registra en UI.ps1 ('Custom').
               - Visibility="Collapsed": arranca oculta; UI.ps1 la muestra con Show-WizardPage 'Custom'.
               - VerticalAlignment="Center" + Margin inferior 56: la deja centrada en la ventana.
               - Todo elemento que UI.ps1 necesite leer o cambiar tiene x:Name.
               - Los estilos (Nur.PageTitle, Nur.Desc, Nur.Button...) vienen de Controls.xaml: no pongas colores a mano.
               ========================================================================================== -->
          <StackPanel x:Name="WzCustom" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">

            <!-- Ícono en cuadrado lima con glow. Cambiá el código del glifo (E945 = rayo) por otro de Segoe Fluent Icons. -->
            <Border Width="56" Height="56" CornerRadius="16" HorizontalAlignment="Left" Margin="0,0,0,18"
                    Background="{DynamicResource Nur.Accent.Grad}" Effect="{DynamicResource Nur.Glow.Soft}">
              <TextBlock Text="&#xE945;" FontFamily="{DynamicResource Nur.Icons}" FontSize="26"
                         Foreground="{DynamicResource Nur.Accent.Text}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>

            <!-- Título fijo de la pestaña: editalo a gusto. -->
            <TextBlock Text="Mi pestaña" Style="{DynamicResource Nur.PageTitle}"/>

            <!-- Nombre y descripción del ajuste: los completa UI.ps1 (Show-CustomStep) leyendo tweaks.json. -->
            <TextBlock x:Name="WzCustomName" Style="{DynamicResource Nur.Name}" FontSize="15" Margin="0,10,0,0" TextWrapping="Wrap"/>
            <TextBlock x:Name="WzCustomDesc" Style="{DynamicResource Nur.Desc}" FontSize="13" Margin="0,4,0,0"/>

            <!-- Estado actual (Aplicado / No aplicado / mensajes). Lo escribe UI.ps1. -->
            <TextBlock x:Name="WzCustomStatus" Style="{DynamicResource Nur.Desc}" FontSize="13" FontWeight="SemiBold" Margin="0,12,0,20"/>

            <!-- Botón principal: ejecuta el ajuste. Para un botón secundario usá Style="Nur.Button". -->
            <Button x:Name="WzCustomApply" Style="{DynamicResource Nur.Button.Primary}" Content="Aplicar" Padding="16,10"/>

            <!-- Botón para seguir al paso siguiente. -->
            <Button x:Name="WzCustomNext" Style="{DynamicResource Nur.Button}" Content="Continuar" Margin="0,10,0,0" Padding="16,10"/>
          </StackPanel>

          <StackPanel x:Name="WzDone" VerticalAlignment="Center" Margin="0,0,0,56" Visibility="Collapsed">
            <TextBlock Text="Listo" Style="{DynamicResource Nur.PageTitle}"/>
            <ScrollViewer MaxHeight="320" VerticalScrollBarVisibility="Auto" Margin="0,10,0,24">
              <TextBlock x:Name="WzDoneText" Style="{DynamicResource Nur.Desc}" FontSize="14"/>
            </ScrollViewer>
            <Button x:Name="WzDoneAdvanced" Style="{DynamicResource Nur.Button.Primary}" Content="Ir al modo avanzado" Padding="16,10"/>
            <Button x:Name="WzDoneClose" Style="{DynamicResource Nur.Button}" Content="Cerrar" Margin="0,10,0,0" Padding="16,10"/>
          </StackPanel>

        </Grid>
      </Grid>
    </Grid>

    <!-- Header: buscador a la izquierda; a la derecha 2 botones circulares + minimizar/cerrar -->
    <!-- Header: buscador ocupando todo el espacio libre; a la derecha minimizar/cerrar -->
    <Grid x:Name="TitleBar" VerticalAlignment="Top" Height="68" Background="Transparent" Panel.ZIndex="50">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="232"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/>
      </Grid.ColumnDefinitions>

      <Grid x:Name="SearchHost" Grid.Column="1" Margin="32,16,20,0" HorizontalAlignment="Stretch" VerticalAlignment="Top"
            Visibility="{Binding Visibility, ElementName=ContentArea}">
        <Border x:Name="SearchBorder" Height="38" CornerRadius="10" Padding="14,0" HorizontalAlignment="Stretch"
                Background="{DynamicResource Nur.Bg.Input}">
          <Border.Style>
            <Style TargetType="Border">
              <Style.Triggers>
                <Trigger Property="IsKeyboardFocusWithin" Value="True">
                  <Setter Property="Effect" Value="{DynamicResource Nur.Glow.Focus}"/>
                </Trigger>
              </Style.Triggers>
            </Style>
          </Border.Style>
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock Text="&#xE721;" FontFamily="{DynamicResource Nur.Icons}" FontSize="13"
                       Foreground="{DynamicResource Nur.Text2}" VerticalAlignment="Center" Margin="0,0,10,0"/>
            <Grid Grid.Column="1">
              <TextBlock x:Name="SearchHint" Text="Buscar ajustes..." FontSize="13" Foreground="{DynamicResource Nur.Text2}"
                         VerticalAlignment="Center" IsHitTestVisible="False"/>
              <TextBox x:Name="SearchBox" Style="{DynamicResource Nur.PlainTextBox}"/>
            </Grid>
          </Grid>
        </Border>
      </Grid>

      <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Top" Margin="0,15,12,0">
        <!-- BtnLog queda oculto (no se ve ni ocupa lugar) porque UI.ps1 le engancha un evento; así no hay que tocar UI.ps1 -->
        <Button x:Name="BtnLog" Style="{DynamicResource Nur.CircleButton}" Content="&#xE8FD;" Visibility="Collapsed"/>
        <Button x:Name="BtnMin" Style="{DynamicResource Nur.Caption}" Height="34" Content="&#xE921;"/>
        <Button x:Name="BtnClose" Style="{DynamicResource Nur.Caption.Close}" Height="34" Content="&#xE8BB;" Margin="2,0,0,0"/>
      </StackPanel>
    </Grid>

    <!-- Sheet de confirmación -->
    <Grid x:Name="NurSheetHost" Panel.ZIndex="100" Visibility="Collapsed" Focusable="True">
      <Border Background="{DynamicResource Nur.Scrim}"/>
      <Border x:Name="NurSheetCard" Style="{DynamicResource Nur.Card}" Background="{DynamicResource Nur.Bg.Elevated}"
              Width="400" Padding="26,24,26,22" HorizontalAlignment="Center" VerticalAlignment="Center"
              RenderTransformOrigin="0.5,0.5">
        <Border.RenderTransform><ScaleTransform ScaleX="1" ScaleY="1"/></Border.RenderTransform>
        <Border.Effect><DropShadowEffect BlurRadius="30" ShadowDepth="8" Opacity="0.25"/></Border.Effect>
        <StackPanel>
          <TextBlock x:Name="NurSheetIcon" Text="&#xE7BA;" FontFamily="{DynamicResource Nur.Icons}" FontSize="30"
                     Foreground="{DynamicResource Nur.Warning}" HorizontalAlignment="Center"/>
          <TextBlock x:Name="NurSheetTitle" FontSize="15" FontWeight="SemiBold" TextAlignment="Center" TextWrapping="Wrap"
                     Foreground="{DynamicResource Nur.Text}" Margin="0,10,0,0"/>
          <ScrollViewer MaxHeight="260" VerticalScrollBarVisibility="Auto" Margin="0,8,0,18">
            <TextBlock x:Name="NurSheetMessage" FontSize="12.5" TextAlignment="Center" TextWrapping="Wrap"
                       Foreground="{DynamicResource Nur.Text2}"/>
          </ScrollViewer>
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="10"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Button x:Name="NurSheetCancel" Style="{DynamicResource Nur.Button}"/>
            <Button x:Name="NurSheetConfirm" Grid.Column="2" Style="{DynamicResource Nur.Button.Primary}"/>
          </Grid>
        </StackPanel>
      </Border>
    </Grid>

    <!-- Toast -->
    <Border x:Name="NurToastHost" Panel.ZIndex="90" Style="{DynamicResource Nur.Card}" Background="{DynamicResource Nur.Bg.Elevated}"
            Padding="14,10" Margin="0,0,0,24" Opacity="0" HorizontalAlignment="Center" VerticalAlignment="Bottom" IsHitTestVisible="False">
      <Border.RenderTransform><TranslateTransform Y="12"/></Border.RenderTransform>
      <StackPanel Orientation="Horizontal">
        <TextBlock x:Name="NurToastIcon" FontFamily="{DynamicResource Nur.Icons}" FontSize="16" VerticalAlignment="Center" Margin="0,0,10,0"/>
        <TextBlock x:Name="NurToastText" FontSize="13" Foreground="{DynamicResource Nur.Text}" VerticalAlignment="Center"/>
      </StackPanel>
    </Border>
  </Grid>
</Window>
'@

$script:XamlControls = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">

  <!-- ================= TOKENS ================= -->
  <FontFamily x:Key="Nur.Font">Segoe UI Variable Text, Segoe UI</FontFamily>
  <FontFamily x:Key="Nur.Icons">Segoe Fluent Icons, Segoe MDL2 Assets</FontFamily>
  <CornerRadius x:Key="Nur.Radius.Card">16</CornerRadius>
  <CornerRadius x:Key="Nur.Radius.Control">8</CornerRadius>
  <CornerRadius x:Key="Nur.Radius.Pill">6</CornerRadius>

  <!-- ================= GLOW (resplandor lima, inspirado en el rayo del ícono) =================
       Efectos compartidos y congelados. Usan los mismos tonos del acento (#84CC16 / #A3E635).
       Todos con ShadowDepth=0: la luz sale del elemento, no es una sombra desplazada. -->
  <DropShadowEffect x:Key="Nur.Glow.Soft"  Color="#84CC16" BlurRadius="16" ShadowDepth="0" Opacity="0.35"/>
  <DropShadowEffect x:Key="Nur.Glow.Icon"  Color="#A3E635" BlurRadius="12" ShadowDepth="0" Opacity="0.40"/>
  <DropShadowEffect x:Key="Nur.Glow.Card"  Color="#84CC16" BlurRadius="22" ShadowDepth="0" Opacity="0.16"/>
  <DropShadowEffect x:Key="Nur.Glow.Focus" Color="#84CC16" BlurRadius="14" ShadowDepth="0" Opacity="0.22"/>

  <!-- ================= ÍCONO DE LA APP (vectorial, sin archivos externos) =================
       Réplica vectorial del ícono nuevo: cuadrado redondeado oscuro con borde lima neón, rayo en contorno
       y "NO" en cursiva plateada con contorno negro. El resplandor se simula con trazos anchos y translúcidos.
       Se usa en el Sidebar (Image) y se rasteriza para Window.Icon en Theme.ps1. -->
  <DrawingImage x:Key="Nur.AppIcon">
    <DrawingImage.Drawing>
      <DrawingGroup ClipGeometry="M0,0 L256,0 L256,256 L0,256 Z">
        <!-- Fondo -->
        <GeometryDrawing>
          <GeometryDrawing.Brush>
            <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
              <GradientStop Color="#1A1E1A" Offset="0"/>
              <GradientStop Color="#0A0C0A" Offset="1"/>
            </LinearGradientBrush>
          </GeometryDrawing.Brush>
          <GeometryDrawing.Geometry>
            <RectangleGeometry Rect="10,10,236,236" RadiusX="40" RadiusY="40"/>
          </GeometryDrawing.Geometry>
        </GeometryDrawing>
        <!-- Reflejos diagonales de cristal (recortados al cuadrado) -->
        <DrawingGroup ClipGeometry="M50,10 L206,10 A40,40 0 0 1 246,50 L246,206 A40,40 0 0 1 206,246 L50,246 A40,40 0 0 1 10,206 L10,50 A40,40 0 0 1 50,10 Z">
          <GeometryDrawing Geometry="M10,10 L104,10 L10,128 Z">
            <GeometryDrawing.Brush>
              <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                <GradientStop Color="#2EFFFFFF" Offset="0"/>
                <GradientStop Color="#00FFFFFF" Offset="1"/>
              </LinearGradientBrush>
            </GeometryDrawing.Brush>
          </GeometryDrawing>
          <GeometryDrawing Geometry="M246,246 L246,160 L150,246 Z">
            <GeometryDrawing.Brush>
              <LinearGradientBrush StartPoint="1,1" EndPoint="0,0">
                <GradientStop Color="#1EFFFFFF" Offset="0"/>
                <GradientStop Color="#00FFFFFF" Offset="1"/>
              </LinearGradientBrush>
            </GeometryDrawing.Brush>
          </GeometryDrawing>
        </DrawingGroup>
        <!-- Borde lima: dos halos translúcidos + trazo nítido -->
        <GeometryDrawing>
          <GeometryDrawing.Pen><Pen Brush="#1E8BEF1C" Thickness="18"/></GeometryDrawing.Pen>
          <GeometryDrawing.Geometry><RectangleGeometry Rect="10,10,236,236" RadiusX="40" RadiusY="40"/></GeometryDrawing.Geometry>
        </GeometryDrawing>
        <GeometryDrawing>
          <GeometryDrawing.Pen><Pen Brush="#338BEF1C" Thickness="10"/></GeometryDrawing.Pen>
          <GeometryDrawing.Geometry><RectangleGeometry Rect="10,10,236,236" RadiusX="40" RadiusY="40"/></GeometryDrawing.Geometry>
        </GeometryDrawing>
        <GeometryDrawing>
          <GeometryDrawing.Pen>
            <Pen Thickness="4">
              <Pen.Brush>
                <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                  <GradientStop Color="#B6F53B" Offset="0"/>
                  <GradientStop Color="#7DE018" Offset="1"/>
                </LinearGradientBrush>
              </Pen.Brush>
            </Pen>
          </GeometryDrawing.Pen>
          <GeometryDrawing.Geometry><RectangleGeometry Rect="10,10,236,236" RadiusX="40" RadiusY="40"/></GeometryDrawing.Geometry>
        </GeometryDrawing>
        <!-- Rayo: halos + contorno nítido -->
        <GeometryDrawing Geometry="M127.4,43.6 L196.1,36.2 L160.6,82.3 L172.4,82.3 L162.9,167.1 L83.3,231.1 L105.8,171.6 L69.7,170.1 L87,98.7 Z">
          <GeometryDrawing.Brush>
            <SolidColorBrush Color="#1A8BEF1C"/>
          </GeometryDrawing.Brush>
          <GeometryDrawing.Pen><Pen Brush="#228BEF1C" Thickness="14" LineJoin="Miter"/></GeometryDrawing.Pen>
        </GeometryDrawing>
        <GeometryDrawing Geometry="M127.4,43.6 L196.1,36.2 L160.6,82.3 L172.4,82.3 L162.9,167.1 L83.3,231.1 L105.8,171.6 L69.7,170.1 L87,98.7 Z">
          <GeometryDrawing.Pen><Pen Brush="#448BEF1C" Thickness="8" LineJoin="Miter"/></GeometryDrawing.Pen>
        </GeometryDrawing>
        <GeometryDrawing Geometry="M127.4,43.6 L196.1,36.2 L160.6,82.3 L172.4,82.3 L162.9,167.1 L83.3,231.1 L105.8,171.6 L69.7,170.1 L87,98.7 Z">
          <GeometryDrawing.Pen><Pen Brush="#9BF22A" Thickness="3.5" LineJoin="Miter"/></GeometryDrawing.Pen>
        </GeometryDrawing>
        <!-- "NO": contorno negro grueso -->
        <GeometryDrawing Brush="#050605">
          <GeometryDrawing.Pen><Pen Brush="#050605" Thickness="13" LineJoin="Round"/></GeometryDrawing.Pen>
          <GeometryDrawing.Geometry>
            <GeometryGroup FillRule="Nonzero">
              <PathGeometry Figures="M31,159 L50,91 L72,91 L53,159 Z M96,159 L115,91 L137,91 L118,159 Z M50,91 L72,91 L118,159 L96,159 Z"/>
              <PathGeometry Figures="M129,159 L148,91 L226,91 L207,159 Z"/>
            </GeometryGroup>
          </GeometryDrawing.Geometry>
        </GeometryDrawing>
        <!-- "NO": relleno plateado -->
        <GeometryDrawing>
          <GeometryDrawing.Brush>
            <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
              <GradientStop Color="#FAFAFA" Offset="0"/>
              <GradientStop Color="#B9BCBE" Offset="1"/>
            </LinearGradientBrush>
          </GeometryDrawing.Brush>
          <GeometryDrawing.Pen><Pen Brush="#E6E8E9" Thickness="2" LineJoin="Round"/></GeometryDrawing.Pen>
          <GeometryDrawing.Geometry>
            <GeometryGroup FillRule="Nonzero">
              <PathGeometry Figures="M31,159 L50,91 L72,91 L53,159 Z M96,159 L115,91 L137,91 L118,159 Z M50,91 L72,91 L118,159 L96,159 Z"/>
            </GeometryGroup>
          </GeometryDrawing.Geometry>
        </GeometryDrawing>
        <GeometryDrawing>
          <GeometryDrawing.Brush>
            <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
              <GradientStop Color="#FAFAFA" Offset="0"/>
              <GradientStop Color="#B9BCBE" Offset="1"/>
            </LinearGradientBrush>
          </GeometryDrawing.Brush>
          <GeometryDrawing.Pen><Pen Brush="#E6E8E9" Thickness="2" LineJoin="Round"/></GeometryDrawing.Pen>
          <GeometryDrawing.Geometry>
            <PathGeometry FillRule="EvenOdd" Figures="M129,159 L148,91 L226,91 L207,159 Z M156,139 L162,111 L198,111 L190,139 Z"/>
          </GeometryDrawing.Geometry>
        </GeometryDrawing>
        <!-- "O": brillo lima en el borde interior -->
        <GeometryDrawing Geometry="M156,139 L162,111 L198,111 L190,139 Z">
          <GeometryDrawing.Brush><SolidColorBrush Color="#0A0C0A"/></GeometryDrawing.Brush>
          <GeometryDrawing.Pen><Pen Brush="#B6F53B" Thickness="2.5" LineJoin="Round"/></GeometryDrawing.Pen>
        </GeometryDrawing>
      </DrawingGroup>
    </DrawingImage.Drawing>
  </DrawingImage>

  <!-- ================= TARJETA / FILA (alias GlassCard para UI.ps1) ================= -->
  <Style x:Key="Nur.Card" TargetType="Border">
    <Setter Property="Background" Value="{DynamicResource Nur.Bg.Card}"/>
    <Setter Property="BorderBrush" Value="{DynamicResource Nur.Border.Ambient}"/>
    <Setter Property="BorderThickness" Value="1"/>
    <Setter Property="CornerRadius" Value="{StaticResource Nur.Radius.Card}"/>
    <Style.Triggers>
      <Trigger Property="IsMouseOver" Value="True">
        <Setter Property="BorderBrush" Value="{DynamicResource Nur.Border.Spec.Hover}"/>
      </Trigger>
    </Style.Triggers>
  </Style>
  <Style x:Key="GlassCard" TargetType="Border" BasedOn="{StaticResource Nur.Card}"/>

  <Style x:Key="Nur.Row" TargetType="Border">
    <Setter Property="Padding" Value="16,12"/>
    <Setter Property="Background" Value="Transparent"/>
    <Setter Property="BorderBrush" Value="{DynamicResource Nur.Border}"/>
    <Style.Triggers>
      <Trigger Property="IsMouseOver" Value="True">
        <Setter Property="Background" Value="{DynamicResource Nur.Bg.Hover}"/>
      </Trigger>
    </Style.Triggers>
  </Style>

  <!-- Fila horizontal de tweak (ancho completo, alto adaptable) -->
  <Style x:Key="Nur.TweakCard" TargetType="Border">
    <Setter Property="Background" Value="{DynamicResource Nur.Bg.Card}"/>
    <Setter Property="BorderBrush" Value="{DynamicResource Nur.Border}"/>
    <Setter Property="BorderThickness" Value="1"/>
    <Setter Property="CornerRadius" Value="12"/>
    <Setter Property="Padding" Value="18,14"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Style.Triggers>
      <Trigger Property="IsMouseOver" Value="True">
        <Setter Property="BorderBrush" Value="{DynamicResource Nur.Border.Glow}"/>
        <Setter Property="Background" Value="{DynamicResource Nur.Bg.Card.Hover}"/>
        <Setter Property="Effect" Value="{StaticResource Nur.Glow.Card}"/>
      </Trigger>
    </Style.Triggers>
  </Style>

  <Style x:Key="Nur.PageTitle" TargetType="TextBlock">
    <Setter Property="FontSize" Value="26"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text}"/>
  </Style>
  <Style x:Key="Nur.Subtitle" TargetType="TextBlock">
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text2}"/>
  </Style>
  <Style x:Key="Nur.GroupTitle" TargetType="TextBlock">
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text2}"/>
  </Style>
  <Style x:Key="Nur.Name" TargetType="TextBlock">
    <Setter Property="FontSize" Value="14"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text}"/>
  </Style>
  <Style x:Key="Nur.Desc" TargetType="TextBlock">
    <Setter Property="FontSize" Value="12"/>
    <Setter Property="TextWrapping" Value="Wrap"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text2}"/>
  </Style>

  <!-- ================= TOGGLE (alias Switch, sobre ToggleButton: conserva Click/IsChecked) ================= -->
  <Style x:Key="Switch" TargetType="ToggleButton">
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="VerticalAlignment" Value="Center"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ToggleButton">
          <Grid Width="42" Height="26" Background="Transparent">
            <Border CornerRadius="13" Background="{DynamicResource Nur.Toggle.Off}"/>
            <Border x:Name="TrackOn" CornerRadius="13" Background="{DynamicResource Nur.Accent}" Opacity="0">
              <Border.Effect><DropShadowEffect Color="#A3E635" BlurRadius="12" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
            </Border>
            <Ellipse x:Name="Thumb" Width="22" Height="22" Margin="2,0,0,0" HorizontalAlignment="Left" Fill="#FFFFFF">
              <Ellipse.RenderTransform><TranslateTransform X="0"/></Ellipse.RenderTransform>
              <Ellipse.Effect><DropShadowEffect BlurRadius="3" ShadowDepth="1" Opacity="0.3"/></Ellipse.Effect>
            </Ellipse>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsChecked" Value="True">
              <Trigger.EnterActions>
                <BeginStoryboard>
                  <Storyboard>
                    <DoubleAnimation Storyboard.TargetName="Thumb"
                        Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.X)" To="16" Duration="0:0:0.18">
                      <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                    </DoubleAnimation>
                    <DoubleAnimation Storyboard.TargetName="TrackOn" Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.18"/>
                  </Storyboard>
                </BeginStoryboard>
              </Trigger.EnterActions>
              <Trigger.ExitActions>
                <BeginStoryboard>
                  <Storyboard>
                    <DoubleAnimation Storyboard.TargetName="Thumb"
                        Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.X)" To="0" Duration="0:0:0.18">
                      <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                    </DoubleAnimation>
                    <DoubleAnimation Storyboard.TargetName="TrackOn" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.18"/>
                  </Storyboard>
                </BeginStoryboard>
              </Trigger.ExitActions>
            </Trigger>
            <Trigger Property="IsEnabled" Value="False">
              <Setter Property="Opacity" Value="0.4"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- ================= BADGES DE RIESGO (bajo = cian, para no confundirse con el acento verde) ================= -->
  <Style x:Key="Nur.Badge" TargetType="Border">
    <Setter Property="Padding" Value="8,3"/>
    <Setter Property="CornerRadius" Value="{StaticResource Nur.Radius.Pill}"/>
    <Setter Property="TextElement.FontSize" Value="11"/>
    <Setter Property="TextElement.FontWeight" Value="SemiBold"/>
  </Style>
  <Style x:Key="Nur.Badge.Low" TargetType="Border" BasedOn="{StaticResource Nur.Badge}">
    <Setter Property="Background" Value="{DynamicResource Nur.Info.Soft}"/>
    <Setter Property="TextElement.Foreground" Value="{DynamicResource Nur.Info.Text}"/>
  </Style>
  <Style x:Key="Nur.Badge.Medium" TargetType="Border" BasedOn="{StaticResource Nur.Badge}">
    <Setter Property="Background" Value="{DynamicResource Nur.Warning.Soft}"/>
    <Setter Property="TextElement.Foreground" Value="{DynamicResource Nur.Warning.Text}"/>
  </Style>
  <Style x:Key="Nur.Badge.High" TargetType="Border" BasedOn="{StaticResource Nur.Badge}">
    <Setter Property="Background" Value="{DynamicResource Nur.Danger.Soft}"/>
    <Setter Property="TextElement.Foreground" Value="{DynamicResource Nur.Danger.Text}"/>
  </Style>

  <!-- ================= SIDEBAR (sin relleno: texto/icono verde + barra de 3px a la izquierda) ================= -->
  <Style x:Key="Nur.SidebarItem" TargetType="RadioButton">
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text2}"/>
    <Setter Property="FontSize" Value="14"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="RadioButton">
          <Grid Margin="0,2" Background="Transparent">
            <Border x:Name="Bar" Width="3" Height="20" CornerRadius="2" HorizontalAlignment="Left" VerticalAlignment="Center"
                    Background="{DynamicResource Nur.Accent}" Opacity="0">
              <Border.Effect><DropShadowEffect Color="#A3E635" BlurRadius="14" ShadowDepth="0" Opacity="0.85"/></Border.Effect>
            </Border>
            <StackPanel Orientation="Horizontal" Margin="16,10,10,10">
              <TextBlock x:Name="Ico" Text="{TemplateBinding Tag}" FontFamily="{StaticResource Nur.Icons}" FontSize="16" Width="30" VerticalAlignment="Center"/>
              <ContentPresenter VerticalAlignment="Center"/>
            </StackPanel>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter Property="Foreground" Value="{DynamicResource Nur.Text}"/>
            </Trigger>
            <Trigger Property="IsChecked" Value="True">
              <Setter Property="Foreground" Value="{DynamicResource Nur.Accent.Fg}"/>
              <Setter TargetName="Ico" Property="Effect" Value="{StaticResource Nur.Glow.Icon}"/>
              <Trigger.EnterActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Bar" Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.18">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></Trigger.EnterActions>
              <Trigger.ExitActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Bar" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.18">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></Trigger.ExitActions>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- ================= BOTONES (alias GlassButton) ================= -->
  <Style x:Key="Nur.Button" TargetType="Button">
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text}"/>
    <Setter Property="Background" Value="{DynamicResource Nur.Bg.Input}"/>
    <Setter Property="BorderBrush" Value="{DynamicResource Nur.Border}"/>
    <Setter Property="BorderThickness" Value="1"/>
    <Setter Property="Padding" Value="16,7"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.85"/></Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.7"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="GlassButton" TargetType="Button" BasedOn="{StaticResource Nur.Button}"/>

  <!-- Primario: degradado esmeralda; en hover pasa al verde brillante #34D399 -->
  <Style x:Key="Nur.Button.Primary" TargetType="Button" BasedOn="{StaticResource Nur.Button}">
    <Setter Property="Background" Value="{DynamicResource Nur.Accent.Grad}"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Accent.Text}"/>
    <Setter Property="BorderBrush" Value="Transparent"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Grid>
            <Border x:Name="Glow" Margin="1" CornerRadius="10" Background="{DynamicResource Nur.Accent}" Opacity="0" IsHitTestVisible="False">
              <Border.Effect><DropShadowEffect Color="#A3E635" BlurRadius="18" ShadowDepth="0" Opacity="1"/></Border.Effect>
            </Border>
            <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Nur.Accent.Grad.Hover}"/></Trigger>
            <MultiTrigger>
              <MultiTrigger.Conditions>
                <Condition Property="IsMouseOver" Value="True"/>
                <Condition Property="IsEnabled" Value="True"/>
              </MultiTrigger.Conditions>
              <MultiTrigger.EnterActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Glow" Storyboard.TargetProperty="Opacity" To="0.38" Duration="0:0:0.18">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></MultiTrigger.EnterActions>
              <MultiTrigger.ExitActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Glow" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.22">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></MultiTrigger.ExitActions>
            </MultiTrigger>

            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.8"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <!-- Botón píldora (hero) -->
  <Style x:Key="Nur.Button.Pill" TargetType="Button" BasedOn="{StaticResource Nur.Button.Primary}">
    <Setter Property="Padding" Value="24,10"/>
    <Setter Property="FontSize" Value="13.5"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Grid>
            <Border x:Name="Glow" Margin="1" CornerRadius="20" Background="{DynamicResource Nur.Accent}" Opacity="0" IsHitTestVisible="False">
              <Border.Effect><DropShadowEffect Color="#A3E635" BlurRadius="18" ShadowDepth="0" Opacity="1"/></Border.Effect>
            </Border>
            <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="20" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Nur.Accent.Grad.Hover}"/></Trigger>
            <MultiTrigger>
              <MultiTrigger.Conditions>
                <Condition Property="IsMouseOver" Value="True"/>
                <Condition Property="IsEnabled" Value="True"/>
              </MultiTrigger.Conditions>
              <MultiTrigger.EnterActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Glow" Storyboard.TargetProperty="Opacity" To="0.38" Duration="0:0:0.18">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></MultiTrigger.EnterActions>
              <MultiTrigger.ExitActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Glow" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.22">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></MultiTrigger.ExitActions>
            </MultiTrigger>

            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.75"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="Nur.Button.Danger" TargetType="Button" BasedOn="{StaticResource Nur.Button}">
    <Setter Property="Background" Value="{DynamicResource Nur.Danger}"/>
    <Setter Property="Foreground" Value="#FFFFFF"/>
    <Setter Property="BorderBrush" Value="Transparent"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
  </Style>


  <!-- Botón con forma de tarjeta (opciones grandes del asistente) -->
  <!-- <Style x:Key="Nur.CardButton" TargetType="Button">
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="{DynamicResource Nur.Bg.Card}" BorderBrush="{DynamicResource Nur.Border.Spec}"
                  BorderThickness="1" CornerRadius="16" Padding="20,16">
            <ContentPresenter HorizontalAlignment="Stretch"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="BorderBrush" Value="{DynamicResource Nur.Accent}"/></Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.8"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style> -->

    <!-- Botón con forma de tarjeta (opciones grandes del asistente) -->
  <Style x:Key="Nur.CardButton" TargetType="Button">
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="{DynamicResource Nur.Bg.Card}" BorderBrush="{DynamicResource Nur.Border.Spec}"
                  BorderThickness="1" CornerRadius="18" Padding="20,18">
            <ContentPresenter HorizontalAlignment="Stretch"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="Bd" Property="BorderBrush" Value="{DynamicResource Nur.Accent}"/>
              <Setter TargetName="Bd" Property="Background" Value="{DynamicResource Nur.Bg.Card.Hover}"/>
              <Setter TargetName="Bd" Property="Effect">
                <Setter.Value>
                  <DropShadowEffect Color="#84CC16" BlurRadius="24" ShadowDepth="0" Opacity="0.28"/>
                </Setter.Value>
              </Setter>
            </Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.85"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Botón translúcido sobre tarjetas con degradado (hero derecho) -->
  <Style x:Key="Nur.Button.Glass" TargetType="Button">
    <Setter Property="Foreground" Value="#FFFFFF"/>
    <Setter Property="FontSize" Value="13.5"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Padding" Value="16,11"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="{DynamicResource Nur.Hero.Btn}" CornerRadius="10" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="Stretch" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Nur.Hero.Btn.Hover}"/></Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.8"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Caja inferior del sidebar (punto de restauración): texto a la izquierda, "+" a la derecha -->
  <Style x:Key="Nur.RestoreCard" TargetType="Button">
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Grid>
          <Border x:Name="Glow" Margin="1" CornerRadius="14" Background="{DynamicResource Nur.Accent}" Opacity="0" IsHitTestVisible="False">
            <Border.Effect><DropShadowEffect Color="#A3E635" BlurRadius="18" ShadowDepth="0" Opacity="1"/></Border.Effect>
          </Border>
          <Border x:Name="Bd" Background="{DynamicResource Nur.Bg.Card}" BorderBrush="{DynamicResource Nur.Border}"
                  BorderThickness="1" CornerRadius="14" Padding="14,12">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <TextBlock Text="{TemplateBinding Content}" TextWrapping="Wrap" FontSize="12.5" FontWeight="SemiBold" LineHeight="17"
                         Foreground="{DynamicResource Nur.Text}" VerticalAlignment="Center"/>
              <Border Grid.Column="1" Width="30" Height="30" CornerRadius="9" Margin="10,0,0,0" Background="{DynamicResource Nur.Bg.Input}" VerticalAlignment="Center">
                <TextBlock Text="&#xE710;" FontFamily="{StaticResource Nur.Icons}" FontSize="13" Foreground="{DynamicResource Nur.Accent.Fg}"
                           HorizontalAlignment="Center" VerticalAlignment="Center" Effect="{StaticResource Nur.Glow.Icon}"/>
              </Border>
            </Grid>
          </Border>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="BorderBrush" Value="{DynamicResource Nur.Border.Glow}"/></Trigger>
            <MultiTrigger>
              <MultiTrigger.Conditions>
                <Condition Property="IsMouseOver" Value="True"/>
                <Condition Property="IsEnabled" Value="True"/>
              </MultiTrigger.Conditions>
              <MultiTrigger.EnterActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Glow" Storyboard.TargetProperty="Opacity" To="0.22" Duration="0:0:0.18">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></MultiTrigger.EnterActions>
              <MultiTrigger.ExitActions><BeginStoryboard><Storyboard>
                <DoubleAnimation Storyboard.TargetName="Glow" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.22">
                  <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction>
                </DoubleAnimation>
              </Storyboard></BeginStoryboard></MultiTrigger.ExitActions>
            </MultiTrigger>

            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.8"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Botón circular de acción rápida (header) -->
  <Style x:Key="Nur.CircleButton" TargetType="Button">
    <Setter Property="Width" Value="36"/>
    <Setter Property="Height" Value="36"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text2}"/>
    <Setter Property="FontFamily" Value="{StaticResource Nur.Icons}"/>
    <Setter Property="FontSize" Value="14"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" CornerRadius="18" Background="{DynamicResource Nur.Bg.Input}" BorderBrush="{DynamicResource Nur.Border.Spec}" BorderThickness="1">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="Bd" Property="Background" Value="{DynamicResource Nur.Bg.Card.Hover}"/>
              <Setter TargetName="Bd" Property="BorderBrush" Value="{DynamicResource Nur.Border.Spec.Hover}"/>
              <Setter Property="Foreground" Value="{DynamicResource Nur.Accent.Fg}"/>
            </Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.75"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Botones de ventana (minimizar / maximizar / cerrar) -->
  <Style x:Key="Nur.Caption" TargetType="Button">
    <Setter Property="Width" Value="40"/>
    <Setter Property="Height" Value="28"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text2}"/>
    <Setter Property="FontFamily" Value="{StaticResource Nur.Icons}"/>
    <Setter Property="FontSize" Value="10"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="Transparent" CornerRadius="6">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Nur.Bg.Hover}"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="Nur.Caption.Close" TargetType="Button" BasedOn="{StaticResource Nur.Caption}">
    <Style.Triggers>
      <Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#FF3B30"/></Trigger>
    </Style.Triggers>
  </Style>


  <!-- ================= SCROLLBAR estilo macOS (implícito: afecta a todos los ScrollViewer/TextBox) ================= -->
  <Style x:Key="Nur.ScrollThumb" TargetType="Thumb">
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Thumb"><Border Background="Transparent"/></ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="Nur.RepeatNone" TargetType="RepeatButton">
    <Setter Property="Focusable" Value="False"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="RepeatButton"><Border Background="Transparent"/></ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="ScrollBar">
    <Setter Property="Background" Value="Transparent"/>
    <Setter Property="Width" Value="12"/>
    <Setter Property="MinWidth" Value="12"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ScrollBar">
          <Grid x:Name="Root" Background="Transparent" SnapsToDevicePixels="True">
            <Track x:Name="PART_Track" IsDirectionReversed="True">
              <Track.DecreaseRepeatButton>
                <RepeatButton Command="ScrollBar.PageUpCommand" Style="{StaticResource Nur.RepeatNone}"/>
              </Track.DecreaseRepeatButton>
              <Track.IncreaseRepeatButton>
                <RepeatButton Command="ScrollBar.PageDownCommand" Style="{StaticResource Nur.RepeatNone}"/>
              </Track.IncreaseRepeatButton>
              <Track.Thumb>
                <Thumb Style="{StaticResource Nur.ScrollThumb}">
                  <Thumb.Template>
                    <ControlTemplate TargetType="Thumb">
                      <Grid Background="Transparent">
                        <Border x:Name="Pill" Width="6" CornerRadius="3" HorizontalAlignment="Center"
                                Background="{DynamicResource Nur.Scroll.Thumb}" Opacity="0.55">
                          <Border.RenderTransformOrigin>0.5,0.5</Border.RenderTransformOrigin>
                          <Border.RenderTransform><ScaleTransform x:Name="Sc" ScaleX="1" ScaleY="1"/></Border.RenderTransform>
                        </Border>
                      </Grid>
                      <ControlTemplate.Triggers>
                        <Trigger Property="IsMouseOver" Value="True">
                          <Trigger.EnterActions><BeginStoryboard><Storyboard>
                            <DoubleAnimation Storyboard.TargetName="Sc" Storyboard.TargetProperty="ScaleX" To="1.5" Duration="0:0:0.15"/>
                            <DoubleAnimation Storyboard.TargetName="Pill" Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.15"/>
                          </Storyboard></BeginStoryboard></Trigger.EnterActions>
                          <Trigger.ExitActions><BeginStoryboard><Storyboard>
                            <DoubleAnimation Storyboard.TargetName="Sc" Storyboard.TargetProperty="ScaleX" To="1" Duration="0:0:0.2"/>
                            <DoubleAnimation Storyboard.TargetName="Pill" Storyboard.TargetProperty="Opacity" To="0.55" Duration="0:0:0.2"/>
                          </Storyboard></BeginStoryboard></Trigger.ExitActions>
                        </Trigger>
                        <Trigger Property="IsDragging" Value="True">
                          <Setter TargetName="Pill" Property="Background" Value="{DynamicResource Nur.Scroll.Thumb.Hover}"/>
                          <Setter TargetName="Pill" Property="Opacity" Value="1"/>
                        </Trigger>
                      </ControlTemplate.Triggers>
                    </ControlTemplate>
                  </Thumb.Template>
                </Thumb>
              </Track.Thumb>
            </Track>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="Orientation" Value="Horizontal">
              <Setter TargetName="PART_Track" Property="IsDirectionReversed" Value="False"/>
              <Setter Property="Width" Value="Auto"/>
              <Setter Property="MinWidth" Value="0"/>
              <Setter Property="Height" Value="12"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="ScrollViewer">
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ScrollViewer">
          <Grid Background="Transparent">
            <ScrollContentPresenter x:Name="PART_ScrollContentPresenter" CanContentScroll="{TemplateBinding CanContentScroll}"
                                    Margin="{TemplateBinding Padding}"/>
            <ScrollBar x:Name="PART_VerticalScrollBar" HorizontalAlignment="Right" Orientation="Vertical"
                       Value="{TemplateBinding VerticalOffset}" Maximum="{TemplateBinding ScrollableHeight}"
                       ViewportSize="{TemplateBinding ViewportHeight}" Visibility="{TemplateBinding ComputedVerticalScrollBarVisibility}"/>
            <ScrollBar x:Name="PART_HorizontalScrollBar" VerticalAlignment="Bottom" Orientation="Horizontal"
                       Value="{TemplateBinding HorizontalOffset}" Maximum="{TemplateBinding ScrollableWidth}"
                       ViewportSize="{TemplateBinding ViewportWidth}" Visibility="{TemplateBinding ComputedHorizontalScrollBarVisibility}"/>
          </Grid>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- ================= INPUTS ================= -->
  <Style x:Key="Nur.PlainTextBox" TargetType="TextBox">
    <Setter Property="Background" Value="Transparent"/>
    <Setter Property="BorderThickness" Value="0"/>
    <Setter Property="Foreground" Value="{DynamicResource Nur.Text}"/>
    <Setter Property="CaretBrush" Value="{DynamicResource Nur.Text}"/>
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="VerticalContentAlignment" Value="Center"/>
  </Style>

  <Style x:Key="Nur.Progress" TargetType="ProgressBar">
    <Setter Property="Height" Value="6"/>
    <Setter Property="Minimum" Value="0"/>
    <Setter Property="Maximum" Value="100"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ProgressBar">
          <Grid>
            <Border x:Name="PART_Track" CornerRadius="3" Background="{DynamicResource Nur.Bg.Input}"/>
            <Border x:Name="PART_Indicator" CornerRadius="3" Background="{DynamicResource Nur.Accent}" HorizontalAlignment="Left">
              <Border.Effect><DropShadowEffect Color="#A3E635" BlurRadius="10" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
            </Border>
          </Grid>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
</ResourceDictionary>
'@

$script:XamlDark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Nur.Bg.Window" Color="#CC131416"/>
  <SolidColorBrush x:Key="Nur.Bg.Solid" Color="#131416"/>
  <SolidColorBrush x:Key="Nur.Bg.Sidebar" Color="#131416"/>
  <SolidColorBrush x:Key="Nur.Bg.Card" Color="#B31C1E22"/>
  <SolidColorBrush x:Key="Nur.Bg.Card.Hover" Color="#CC22252A"/>
  <SolidColorBrush x:Key="Nur.Bg.Elevated" Color="#F2202328"/>
  <SolidColorBrush x:Key="Nur.Bg.Hover" Color="#0FFFFFFF"/>
  <SolidColorBrush x:Key="Nur.Bg.Input" Color="#8C25272C"/>
  <SolidColorBrush x:Key="Nur.Border" Color="#14FFFFFF"/>
  <SolidColorBrush x:Key="Nur.Border.Spec" Color="#14FFFFFF"/>
  <SolidColorBrush x:Key="Nur.Border.Spec.Hover" Color="#26FFFFFF"/>
  <SolidColorBrush x:Key="Nur.Border.Glow" Color="#5584CC16"/>
  <!-- Luz ambiental en el borde de las tarjetas: lima muy tenue en las esquinas sup-izq e inf-der; el resto queda igual que Nur.Border.Spec -->
  <LinearGradientBrush x:Key="Nur.Border.Ambient" StartPoint="0,0" EndPoint="1,1">
    <GradientStop Color="#3884CC16" Offset="0"/>
    <GradientStop Color="#14FFFFFF" Offset="0.32"/>
    <GradientStop Color="#14FFFFFF" Offset="0.68"/>
    <GradientStop Color="#2284CC16" Offset="1"/>
  </LinearGradientBrush>
  <SolidColorBrush x:Key="Nur.Text" Color="#FFFFFF"/>
  <SolidColorBrush x:Key="Nur.Text2" Color="#8A8D93"/>

  <!-- Acento: verde lima -->
  <SolidColorBrush x:Key="Nur.Accent" Color="#84CC16"/>
  <SolidColorBrush x:Key="Nur.Accent.Fg" Color="#84CC16"/>
  <SolidColorBrush x:Key="Nur.Accent.Bright" Color="#A3E635"/>
  <SolidColorBrush x:Key="Nur.Accent.Text" Color="#0F1A03"/>
  <SolidColorBrush x:Key="Nur.Accent.Soft" Color="#2684CC16"/>

  <SolidColorBrush x:Key="Nur.Toggle.Off" Color="#3A3D44"/>
  <SolidColorBrush x:Key="Nur.Success" Color="#A3E635"/>
  <SolidColorBrush x:Key="Nur.Success.Text" Color="#A3E635"/>
  <SolidColorBrush x:Key="Nur.Success.Soft" Color="#22A3E635"/>

  <!-- Info (cian): badge de "Riesgo bajo", distinto del acento -->
  <SolidColorBrush x:Key="Nur.Info" Color="#38BDF8"/>
  <SolidColorBrush x:Key="Nur.Info.Text" Color="#38BDF8"/>
  <SolidColorBrush x:Key="Nur.Info.Soft" Color="#2238BDF8"/>

  <SolidColorBrush x:Key="Nur.Warning" Color="#FBBF24"/>
  <SolidColorBrush x:Key="Nur.Warning.Text" Color="#FBBF24"/>
  <SolidColorBrush x:Key="Nur.Warning.Soft" Color="#22FBBF24"/>
  <SolidColorBrush x:Key="Nur.Danger" Color="#EF4444"/>
  <SolidColorBrush x:Key="Nur.Danger.Text" Color="#F87171"/>
  <SolidColorBrush x:Key="Nur.Danger.Soft" Color="#26EF4444"/>
  <SolidColorBrush x:Key="Nur.Scrim" Color="#99000000"/>
  <SolidColorBrush x:Key="Nur.Scroll.Thumb" Color="#2EFFFFFF"/>
  <SolidColorBrush x:Key="Nur.Scroll.Thumb.Hover" Color="#5CFFFFFF"/>
  <LinearGradientBrush x:Key="Nur.Hero.Border" StartPoint="0,0" EndPoint="1,1">
    <GradientStop Color="#44A3E635" Offset="0"/>
    <GradientStop Color="#14FFFFFF" Offset="0.4"/>
    <GradientStop Color="#14FFFFFF" Offset="0.7"/>
    <GradientStop Color="#2284CC16" Offset="1"/>
  </LinearGradientBrush>
  <SolidColorBrush x:Key="Nur.Hero.Chip" Color="#26FFFFFF"/>
  <SolidColorBrush x:Key="Nur.Hero.Btn" Color="#33FFFFFF"/>
  <SolidColorBrush x:Key="Nur.Hero.Btn.Hover" Color="#4DFFFFFF"/>

  <LinearGradientBrush x:Key="Nur.Accent.Grad" StartPoint="0,0" EndPoint="1,0">
    <GradientStop Color="#84CC16" Offset="0"/>
    <GradientStop Color="#65A30D" Offset="1"/>
  </LinearGradientBrush>
  <LinearGradientBrush x:Key="Nur.Accent.Grad.Hover" StartPoint="0,0" EndPoint="1,0">
    <GradientStop Color="#A3E635" Offset="0"/>
    <GradientStop Color="#84CC16" Offset="1"/>
  </LinearGradientBrush>

  <RadialGradientBrush x:Key="Nur.Hero.Left" Center="0.15,0.1" GradientOrigin="0.15,0.1" RadiusX="1.15" RadiusY="1.4">
    <GradientStop Color="#365314" Offset="0"/>
    <GradientStop Color="#131416" Offset="1"/>
  </RadialGradientBrush>
  <LinearGradientBrush x:Key="Nur.Hero.Right" StartPoint="0,0" EndPoint="1,1">
    <GradientStop Color="#4D7C0F" Offset="0"/>
    <GradientStop Color="#3F6212" Offset="0.55"/>
    <GradientStop Color="#141A0B" Offset="1"/>
  </LinearGradientBrush>
</ResourceDictionary>
'@

# ---------- Core: lógica de tweaks con snapshot + undo ----------
$script:AppDir     = Join-Path $env:LOCALAPPDATA 'NurOptimizador'
$script:BackupFile = Join-Path $script:AppDir 'backup.clixml'
$script:LogBox     = $null
$script:UiReady    = $false
$script:AppVersion = '2.4'   # se sube con cada cambio, así se ve si la app se actualizó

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

# Flecha de accesos directos: se reemplaza por un ícono transparente propio, en C:\Windows\blank.ico (como Winhance).
# Detalle importante: si TODOS los píxeles tienen alfa 0, Windows puede entender que el ícono "no tiene canal alfa"
# y dibujarlo como un cuadrado negro. Por eso hay un único píxel con alfa 1 (invisible) en cada imagen.
# Además las imágenes chicas (16 a 48) van como bitmaps de 32 bits con la máscara AND en "transparente",
# y las grandes (64 a 256) como PNG, que es la combinación que usan los .ico modernos.
function New-BlankIcon([string]$Path) {
    Add-Type -AssemblyName System.Drawing
    $sizes  = 16, 24, 32, 48, 64, 128, 256
    $images = @()
    foreach ($sz in $sizes) {
        if ($sz -le 48) {
            $pix  = [byte[]]::new($sz * $sz * 4)
            $pix[$pix.Length - 1] = 1                                   # un píxel con alfa 1 (casi invisible)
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
        else {
            $bmp = New-Object System.Drawing.Bitmap($sz, $sz, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            $g.Clear([System.Drawing.Color]::Transparent)
            $g.Dispose()
            $bmp.SetPixel($sz - 1, 0, [System.Drawing.Color]::FromArgb(1, 0, 0, 0))   # un píxel con alfa 1
            $ms = New-Object System.IO.MemoryStream
            $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
            $images += ,($ms.ToArray())
            $ms.Dispose(); $bmp.Dispose()
        }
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

# Verifica el .ico sin usar System.Drawing.Icon (esa clase no sabe leer íconos con PNG adentro)
function Test-BlankIcon([string]$Path) {
    Add-Type -AssemblyName System.Drawing
    $b = [System.IO.File]::ReadAllBytes($Path)
    if ($b.Length -lt 22) { return $false }
    if ([BitConverter]::ToUInt16($b, 0) -ne 0 -or [BitConverter]::ToUInt16($b, 2) -ne 1) { return $false }   # cabecera ICO
    $count = [int][BitConverter]::ToUInt16($b, 4)
    if ($count -lt 1) { return $false }
    for ($i = 0; $i -lt $count; $i++) {
        $e   = 6 + 16 * $i
        $len = [int][BitConverter]::ToUInt32($b, $e + 8)
        $off = [int][BitConverter]::ToUInt32($b, $e + 12)
        if ($len -le 8 -or ($off + $len) -gt $b.Length) { return $false }                                     # entrada dentro del archivo
        if ($b[$off] -eq 0x89 -and $b[$off + 1] -eq 0x50 -and $b[$off + 2] -eq 0x4E -and $b[$off + 3] -eq 0x47) {
            # imagen PNG: se decodifica y el píxel central tiene que ser transparente
            $ms  = [System.IO.MemoryStream]::new($b, $off, $len)
            $img = [System.Drawing.Image]::FromStream($ms)
            $bmp = New-Object System.Drawing.Bitmap($img)
            $a   = $bmp.GetPixel([int]($bmp.Width / 2), [int]($bmp.Height / 2)).A
            $bmp.Dispose(); $img.Dispose(); $ms.Dispose()
            if ($a -ne 0) { return $false }
        }
        else {
            # imagen bitmap de 32 bits: cabecera de 40 bytes y píxel central con alfa 0
            if ([BitConverter]::ToUInt32($b, $off) -ne 40 -or [BitConverter]::ToUInt16($b, $off + 14) -ne 32) { return $false }
            $w = [BitConverter]::ToInt32($b, $off + 4)
            $h = [int]([BitConverter]::ToInt32($b, $off + 8) / 2)
            $idx = $off + 40 + ((([int]($h / 2)) * $w + [int]($w / 2)) * 4) + 3
            if ($idx -ge $b.Length -or $b[$idx] -ne 0) { return $false }
        }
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

# ---------- Sección "Tienda" de la búsqueda ----------
# En Windows 11 la sección "Tienda" de la búsqueda sale de store.db (base de la app Microsoft Store). La clave
# IsStoreSuggestionsEnabled solo se respeta en las compilaciones que ya recibieron el ajuste nuevo de Configuración
# (24H2/25H2 desde la 9278); en el resto no hace nada. Negar el acceso a ese archivo funciona en cualquier compilación.
function Get-StoreSearchDbPath {
    return (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsStore_8wekyb3d8bbwe\LocalState\store.db')
}

function Test-StoreSearchDbBlocked {
    $f = Get-StoreSearchDbPath
    if (-not (Test-Path -LiteralPath $f)) { return $false }
    try {
        foreach ($ace in (Get-Acl -LiteralPath $f).Access) {
            if ($ace.AccessControlType -ne 'Deny') { continue }
            $sid = $ace.IdentityReference.Translate([System.Security.Principal.SecurityIdentifier])
            if ($sid.Value -eq 'S-1-1-0' -and (([int]$ace.FileSystemRights) -band 1)) { return $true }
        }
    } catch { }
    return $false
}

function Block-StoreSearchDb {
    $f = Get-StoreSearchDbPath
    if (-not (Test-Path -LiteralPath $f)) {
        Write-Log '  store.db no existe en este equipo (no hay sección Tienda), se omite'
        return $true
    }
    if (Test-StoreSearchDbBlocked) { Write-Log '  store.db ya estaba bloqueado'; return $true }
    try {
        & icacls.exe $f /deny '*S-1-1-0:F' 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "icacls devolvió $LASTEXITCODE" }
        Write-Log '  Acceso a store.db bloqueado (sección Tienda de la búsqueda)'
        return $true
    } catch {
        Write-Log "  No se pudo bloquear store.db: $($_.Exception.Message)"
        return $false
    }
}

function Unblock-StoreSearchDb {
    $f = Get-StoreSearchDbPath
    if (-not (Test-Path -LiteralPath $f)) { return $true }
    try {
        & icacls.exe $f /remove:d '*S-1-1-0' 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "icacls devolvió $LASTEXITCODE" }
        Write-Log '  Acceso a store.db restaurado'
        return $true
    } catch {
        Write-Log "  No se pudo restaurar store.db: $($_.Exception.Message)"
        return $false
    }
}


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
