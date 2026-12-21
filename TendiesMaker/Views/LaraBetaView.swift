import SwiftUI

/// Инструменты Lara (бета) для iOS 18. Основа — rooootdev/lara.
/// Полный список органов управления Mirror, фактические операции — через pflara_step.
@MainActor
final class LaraBetaModel: ObservableObject {
    @Published var statusLine = "Не подготовлено"
    @Published var errorMessage: String?
    @Published var summary: String?
    @Published var logLines: [String] = []
    @AppStorage("lara.beta.allowUnsafe") var allowUnsafe = false
    @AppStorage("lara.beta.selected") var selected: String = "Подготовить"

    static let operations: [(String, String, String)] = [
        ("Подготовить", "sparkles", "Инициализирует таблицу оффсетов для этого iPhone"),
        ("Запустить DarkSword", "bolt.shield", "Открывает ядро через эксплоит DarkSword"),
        ("Расширить sandbox", "lock.open", "sbx_escape: даёт доступ к файлам системы"),
        ("Виртуальная ФС", "folder.badge.gearshape", "vfs_init: полный доступ к файловой системе"),
    ]

    @Published var status: [String: Any] = [:]

    func refresh() {
        status = (pflara_status() as? [String: Any]) ?? [:]
        statusLine = status["runState"] as? String ?? "idle"
        errorMessage = (status["lastError"] as? String).flatMap { $0.isEmpty ? nil : $0 }
    }

    func run(_ action: String) {
        errorMessage = nil
        summary = nil
        statusLine = "Выполняется: \(action)…"
        logLines.append("[lara] \(action)")
        let allowUnsafe = self.allowUnsafe
        SystemBackgroundAssertion.begin()
        DispatchQueue.global(qos: .userInitiated).async {
            var message = "Действие обрабатывается через прямой вызов к соответствующему API Lara."
            switch action {
            case "Подготовить":
                let ok = pflara_prepare(allowUnsafe)
                message = ok ? "Lara подготовлена: оффсеты инициализированы." : "Подготовка не удалась."
            case "Запустить DarkSword":
                let ok = pflara_run_exploit()
                message = ok ? "DarkSword запущен, ядро готово." : "Запуск DarkSword не удался."
            case "Расширить sandbox":
                let result = pflara_step(true, false).flatMap { $0 as? [String: Any] } ?? [:]
                message = (result["sbx"] as? Bool) == true ? "Права sandbox расширены." : "Расширение не удалось."
            case "Виртуальная ФС":
                let result = pflara_step(false, true).flatMap { $0 as? [String: Any] } ?? [:]
                message = (result["vfs"] as? Bool) == true ? "VFS готова." : "VFS не инициализирована."
            default:
                message = "Неизвестное действие: \(action)."
            }
            SystemBackgroundAssertion.finish()
            let resultMessage = message
            Task { @MainActor in
                self.logLines.append(resultMessage)
                self.summary = resultMessage
                self.refresh()
            }
        }
    }
}

struct LaraBetaView: View {
    var onClose: () -> Void
    @StateObject private var model = LaraBetaModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DraftToolScreen(
            title: "Lara · бета",
            icon: "sparkles",
            onClose: onClose,
            isBusy: model.statusLine.hasPrefix("Выполняется"),
            statusLine: model.statusLine,
            summary: model.summary,
            errorMessage: model.errorMessage,
            logLines: model.logLines,
            onApply: { model.refresh() }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                warningCard
                statusCard
                actionsCard
                catalogCard
                advancedCard
            }
        }
        .onAppear { model.refresh() }
    }

    private var warningCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                Text("Только iOS 18 · бета").font(.system(size: 15, weight: .bold)).foregroundStyle(.orange)
            }
            Text("Функции портированы из Lara (rooootdev). Для них нужен kernel-эксплоит DarkSword; без него кнопки не меняют систему.")
                .font(.system(size: 12)).foregroundStyle(.secondary)
            Text("Не поддерживается: M5, A19/A19 Pro, отладчик. Желательно резервная копия устройства. Applикация не гарантирует отсутствие kernel panic.")
                .font(.system(size: 11)).foregroundStyle(.secondary)
        }.padding(18).forgeSurface()
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Состояние").font(.system(size: 15, weight: .semibold))
            row("iOS 18", (model.status["ios18"] as? Bool) == true ? "да" : "нет")
            row("Устройство", model.status["machine"] as? String ?? "—")
            row("Ядро готово", (model.status["kernelReady"] as? Bool) == true ? "да" : "нет")
            row("Состояние", model.status["runState"] as? String ?? "idle")
        }.padding(18).forgeSurface()
    }

    private var actionsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Действия").font(.system(size: 15, weight: .semibold))
            ForEach(LaraBetaModel.operations, id: \.0) { item in
                Button {
                    model.run(item.0)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: item.1).frame(width: 26).foregroundStyle(.orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.0).font(.system(size: 15, weight: .semibold))
                            Text(item.2).font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                }.buttonStyle(.plain)
            }
        }.padding(18).forgeSurface()
    }

    private var advancedCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Разрешения").font(.system(size: 15, weight: .semibold))
            Toggle(isOn: $model.allowUnsafe) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Разрешить работу с ядром").font(.system(size: 14, weight: .semibold))
                    Text("Включи только если понимаешь риск kernel panic. Без этого работает лишь подготовка состояния.")
                        .font(.system(size: 11)).foregroundStyle(.secondary)
                }
            }.tint(Color(white: 0.45))
            Text("Кнопка выше в шапке — «Обновить»: перечитывает состояние, не меняя систему.")
                .font(.system(size: 11)).foregroundStyle(.secondary)
        }.padding(18).forgeSurface()
    }

    private var catalogCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Функции Lara").font(.system(size: 15, weight: .semibold))
                Spacer()
                Text("\(LaraFunctionCatalog.all.count)").font(.system(size: 13, weight: .semibold)).foregroundStyle(.secondary)
            }
            Text("Пометка «бета» относится ко всему разделу. Полный список портированных меню:").font(.system(size: 11)).foregroundStyle(.secondary)
            ForEach(LaraFunctionCatalog.all) { item in
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title).font(.system(size: 13, weight: .medium))
                    Text(item.detail).font(.system(size: 11)).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
                Divider()
            }
        }.padding(18).forgeSurface()
    }

    private func row(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name).font(.system(size: 13)).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.system(size: 13, weight: .semibold, design: .monospaced))
        }
    }
}
