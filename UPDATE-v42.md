# PocketForge v42 — исправление escaping callback Status Bar

В присланном логе два сообщения passing non-escaping parameter log to function expecting an @escaping closure: DraftToolsView.swift:28 и :40.

Причина — тип аргумента work у runBackground. Внешний work был escaping, но принимаемый им обработчик log оставался non-escaping. Теперь его тип явно указан как @escaping (String) -> Void. Это соответствует API StatusBarManager.apply и restore. Вызовы, фоновые очереди, weak-захваты, обработка ошибок и логика применения/отката не изменены.

Основа v41: новые Настройки, Инструменты, питомцы, исправление фото код-пароля и окно успешного применения сохранены. Версия 2.9.4, сборка 42.

Это полный проект, файлы лежат в корне ZIP. Замените соответствующие файлы репозитория и запустите Codemagic. При обновлении с v36 и старее учитывайте REMOVED-v37.json.

Локальные проверки синтаксиса Swift, ресурсов, схемы Codemagic и исходные проверки проекта не заменяют Xcode-сборку и XCTest. Apple SDK в этой среде Windows отсутствует; результат нативной сборки нужно проверить в Codemagic.
