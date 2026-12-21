# PocketForge / TendiesMaker v38 — исправление сборки iOS Simulator (escaping onLog)

Исправлена ошибка компиляции Swift на стадии **Build for iOS Simulator**, полученная из реального лога Codemagic:

```
TendiesMaker/Views/DraftToolsView.swift:28: error: passing non-escaping parameter 'log'
to function expecting an '@escaping' closure
TendiesMaker/Views/DraftToolsView.swift:40: error: passing non-escaping parameter 'log'
to function expecting an '@escaping' closure
```

Причина: `StatusBarToolModel.runBackground(reconnect:work:)` принимал замыкание `work` с параметром `log` типа `(String) -> Void` (по умолчанию non-escaping). Внутри `work` этот `log` передавался в `StatusBarManager.apply(_:onLog:)` и `restore(onLog:)`, где `onLog` объявлен как `@escaping (String) -> Void`. Компилятор Swift 6 (Xcode 27.2, режим Swift 5) справедливо запрещает передавать non-escaping параметр в `@escaping`-позицию.

Исправление: тип параметра `work` изменён на

```swift
work: @escaping (@escaping (String) -> Void) throws -> StatusBarApplyResult
```

Теперь `log` внутри `work` явно escaping, и обе передачи в `StatusBarManager` компилируются. Логика, потоки, UI и поведение Status Bar не менялись.

Версия **2.8.2**, сборка **38**. Остальные исправления v37 сохранены: корректный `project.yml` для XcodeGen 2.49.1, device-only линковка/встраивание `libxpf.dylib`/`libgrabkernel2.dylib`, simulator-safe заглушки `LaraBridge.m`, исключения kexploit для симулятора, восстановленные заголовки, исправления `LaraBetaView`/`LaraVarCleanBridge`.

Добавлен `scripts/check-v38.py` (версия/сборка и регрессия на escaping-сигнатуру `runBackground`), подключён в `codemagic.yaml` и `.github/workflows/build.yml` вместо `check-v37.py`.

Проверено статически: YAML, `check-v38.py`, `check-resources.py`, `check-runtime-integrity.py`, `check-v34.py`, `test_gestalt_tree.py`, синтаксис Swift, сигнатура `runBackground` отдельно проверена компилятором Swift (`-typecheck`). Полная нативная сборка Xcode/Codemagic и запуск на устройстве/симуляторе здесь по-прежнему не выполнялись.

Файл: `PocketForge-v38-source.zip`. Загрузи СОДЕРЖИМОЕ архива в корень репозитория с заменой файлов и пересобери. Подробности: `UPDATE-v38.md`.

---

---

# PocketForge / TendiesMaker v28 — полный проект

Исправлена ошибка компиляции WorseQueryEngine: во всех ветках supportNotice теперь есть третий элемент isWarning. Все функции пользовательского v27 сохранены. Версия 2.5.8, сборка 29. Подробности: UPDATE-v28.md.

В архив включён codemagic.yaml. Загрузи содержимое внешней папки TendiesMaker в корень репозитория с заменой файлов и повтори сборку. Конфигурация и синтаксис проверены; Xcode/XCTest локально не запускались.

---

# PocketForge / TendiesMaker v27 — полный проект

Custom Display: перед первой записью оригинальный `com.apple.iokit.IOMobileGraphicsFamily.plist` сохраняется целиком, а «Вернуть всё как было» записывает его обратно и сбрасывает кэш (раньше восстановление только удаляло файл и могло оставлять неверный размер). Tweaks: убрано преждевременное «Неподдерживаемая версия iOS» — на iOS 26 и нетестированных версиях приложение пробует применить твики и показывает точную ошибку; укреплён разбор CacheData и запись plist, чтобы снизить риск вылета при применении.

Прочее из v26 сохранено: Telegram-подписи, стеклянная нижняя панель, Animation Speed, Status Bar, обои, код-пароль, respring. Версия 2.5.7, сборка 28. Подробнее: UPDATE-v27.md.

Архив полный, с codemagic.yaml. Загрузи СОДЕРЖИМОЕ внешней папки TendiesMaker в корень репозитория с заменой файлов, затем собери IPA через прежний workflow.

Проверены синтаксис 67 Swift-файлов, YAML, ресурсы и целостность архива. Нативная компиляция, XCTest и проверка на iPhone здесь не выполнялись.
