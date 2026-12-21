import Foundation

/// Снимок списка функций Lara для экрана «Lara · бета». Не меняет настройки;
/// выполняет только операции, доступные в соответствующем слое.
struct LaraFunction: Identifiable {
    let id: String
    let title: String
    let detail: String
    let requiresKernel: Bool
}

enum LaraFunctionCatalog {
    static let library = "Lara v0.2 · rooootdev"
    static let all: [LaraFunction] = [
        .init(id: "top-section", title: "Top Section: индикатор времени и SpringBoard", detail: "Порт RemoteCall-индикаторов. Требует ядро.", requiresKernel: true),
        .init(id: "customizer", title: "SpringBoard Customizer: Dock, Home Bar, Folder Background, Folder Blur, App Switcher Blur, CC Module Background, Library Pod Background, Notification Banner Background, Notification Banner Shadow", detail: "Таблица из Lara (SpringBoardView). Требует ядро.", requiresKernel: true),
        .init(id: "passcode", title: "Lock Screen: Passcode Theme: Gallery, Explore, Repo, редактор, применение темы на системный экран", detail: "Требует Silhouette-доступ (ядро).", requiresKernel: true),
        .init(id: "card", title: "Apps: Card Overwrite: список лиц карт, выбор изображения, номер карты, восстановление, respring; Apps: overwriting пути приложений", detail: "Требует VFS.", requiresKernel: true),
        .init(id: "apps", title: "Three App Bypass: сканирование .app, снятие com.apple.installd.validatedByFreeProfile через apfsown", detail: "Требует VFS и Sandbox.", requiresKernel: true),
        .init(id: "jit", title: "JIT Enabler: разрешение get-task-allow для выбранных приложений", detail: "Требует RemoteCall и sandbox.", requiresKernel: true),
        .init(id: "ota", title: "OTA Updates: отключение и включение обновлений", detail: "Требует RemoteCall к launchd.", requiresKernel: true),
        .init(id: "screentime", title: "Screen Time: Disable/Enable: четыре демона, бэкап предпочтений, отметка в launchd", detail: "Требует RemoteCall к launchd.", requiresKernel: true),
        .init(id: "decrypt", title: "App Decrypt: расшифровка IPA/бинарников с выбором приложений", detail: "Требует ядро и sandbox.", requiresKernel: true),
        .init(id: "gestalt", title: "MobileGestalt: редактор, спуф модели/региона, предупреждения, бэкап, restore; уже есть в Tweaks", detail: "Для iOS 18 работает через hotd0g в Tweaks.", requiresKernel: false),
        .init(id: "font", title: "Font Overwrite: выбор шрифтов SF UI / SF Mono, swap основных шрифтов, восстановление", detail: "Требует VFS и Sandbox.", requiresKernel: true),
        .init(id: "colors", title: "SystemColor Patcher: изменение цветов системного интерфейса", detail: "Требует VFS и Sandbox.", requiresKernel: true),
        .init(id: "varclean", title: "VarClean: очистка файлов по правилам; правила и VarCleanBridge включены", detail: "Требует Sandbox.", requiresKernel: true),
        .init(id: "overwrite", title: "Custom Overwrite: замена данных по произвольному системному пути", detail: "Требует VFS.", requiresKernel: true),
        .init(id: "dock", title: "Dock: 5 иконок в доке, ориентация вверх ногами, плавающий док, грид-свитчер, отладка UIKit, HUD производительности", detail: "Требует RemoteCall к SpringBoard.", requiresKernel: true),
        .init(id: "file", title: "File Manager: просмотр, чтение, запись, удаление, переименование, свойства файлов", detail: "Требует VFS.", requiresKernel: true),
        .init(id: "hidden", title: "Show Hidden Icons: SBIconVisibility в GlobalPreferences и сброс", detail: "Требует Sandbox и пересборку кэша SpringBoard.", requiresKernel: true),
        .init(id: "unblacklist", title: "Unblacklist: разблокировка запрещённых приложений", detail: "Требует Sandbox.", requiresKernel: true),
        .init(id: "inspect", title: "JIT и Inspect: проверка энтайтлментов, get-task-allow, JIT и системных путей", detail: "Требует Sandbox.", requiresKernel: true),
        .init(id: "debug", title: "Отладочная консоль: тумблеры RemoteCall, выполнение функции процесса с аргументами", detail: "Требует RemoteCall.", requiresKernel: true),
        .init(id: "remote", title: "RemoteCall Customizer: произвольные вызовы функций в SpringBoard", detail: "Требует RemoteCall.", requiresKernel: true),
        .init(id: "theme", title: "Icon Themes: применение пользовательских иконок в SpringBoard", detail: "Требует RemoteCall.", requiresKernel: true),
        .init(id: "dirtyzero", title: "dirtyZero: переопределение системных UI-параметров", detail: "Требует VFS.", requiresKernel: true),
        .init(id: "glass", title: "Liquid Glass: предпросмотр и применение на iOS 26", detail: "Требует VFS; на iOS 18 не применимо.", requiresKernel: true),
        .init(id: "log", title: "Logs: захват журнала работы эксплоита и встроенных функций", detail: "Работает локально.", requiresKernel: false),
        .init(id: "offset", title: "Offset Management: загрузка готовых kernelcache-оффсетов под текущую сборку", detail: "Требует файл kernelcache и распарсенный набор оффсетов.", requiresKernel: true),
        .init(id: "root", title: "kexploit: DarkSword — чтение/запись ядра, RemoteCall, respring, ASLR, kernproc, процесс-лист", detail: "Требует совместимую сборку; иначе не запускать.", requiresKernel: true),
    ]

    static var availableForiOS18: [LaraFunction] { all }
}
