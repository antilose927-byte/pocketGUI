import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var store: ProjectsStore
    @AppStorage("device.display.model") private var selectedModel = ""
    private var displayedModel: String { selectedModel.isEmpty ? DeviceIdentity.detectedName : selectedModel }

    var body: some View {
        NavigationStack {
            ZStack {
                MenuBackground()
                ScrollView {
                    VStack(spacing: 17) {
                        NavigationLink { DeviceAppearanceView() } label: {
                            VStack(spacing: 7) {
                                DevicePortrait(model: displayedModel).frame(width: 158, height: 174)
                                    .shadow(color: Color.purple.opacity(0.18), radius: 24, y: 8)
                                Text("PocketForge").font(.system(size: 26, weight: .bold)).tracking(-0.5)
                                Text("Твой iPhone").font(.system(size: 15)).foregroundStyle(.secondary)
                                HStack(spacing: 5) {
                                    Text(displayedModel)
                                    Image(systemName: "chevron.right").font(.system(size: 9, weight: .semibold))
                                }.font(.system(size: 12, weight: .medium)).foregroundStyle(Color(white: 0.65))
                            }.frame(maxWidth: .infinity).padding(.top, 5).padding(.bottom, 14)
                        }.buttonStyle(ForgePressStyle())
                            .accessibilityLabel("PocketForge. Твой iPhone. \(displayedModel). Изменить цвет и модель")
                        NavigationLink { AppearanceSettingsView() } label: {
                            SettingsCategoryCard(kind: .appearance)
                        }.buttonStyle(ForgePressStyle())
                        NavigationLink { PetSettingsView() } label: {
                            SettingsCategoryCard(kind: .pets)
                        }.buttonStyle(ForgePressStyle())
                        NavigationLink { ApplicationSettingsView(store: store) } label: {
                            SettingsCategoryCard(kind: .application)
                        }.buttonStyle(ForgePressStyle())
                        VStack(spacing: 9) {
                            Text("Версия " + PocketForgeBuildInfo.version)
                                .font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
                            Link("by tg @velykodnna", destination: URL(string: "https://t.me/velykodnna")!)
                            Link("collaboration @recplaylive_official", destination: URL(string: "https://t.me/recplaylive_official")!)
                        }.font(.system(size: 11)).foregroundStyle(Color(white: 0.6))
                            .padding(.top, 9).padding(.bottom, 18)
                    }.padding(.horizontal, 20).padding(.bottom, 18)
                }
            }
            .navigationTitle("Настройки").navigationBarTitleDisplayMode(.large)
        }.tint(Color(red: 0.72, green: 0.57, blue: 1))
    }
}

enum PocketForgeBuildInfo {
    static var version: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "2.9.4" }
    static var build: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "42" }
}

private enum SettingsCardKind {
    case appearance, pets, application
    var title: String {
        switch self {
        case .appearance: return "Оформление"
        case .pets: return "Питомцы"
        case .application: return "Приложение"
        }
    }
    var subtitle: String {
        switch self {
        case .appearance: return "Цвет акцента, фон и рисунок"
        case .pets: return "Твой маленький спутник в PocketForge"
        case .application: return "Импорт, проекты и информация"
        }
    }
    var icon: String {
        switch self {
        case .appearance: return "paintpalette"
        case .pets: return "pawprint"
        case .application: return "iphone"
        }
    }
}

private struct SettingsCategoryCard: View {
    let kind: SettingsCardKind
    @EnvironmentObject private var settings: AppSettings
    private let accent = Color(red: 0.74, green: 0.6, blue: 1)
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 24).fill(LinearGradient(
                    colors: [Color(red: 0.16, green: 0.14, blue: 0.24), Color(white: 0.075)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                RadialGradient(colors: [accent.opacity(0.24), .clear], center: .trailing,
                               startRadius: 5, endRadius: 210)
                artwork.frame(width: 120, height: 125).rotationEffect(.degrees(-9))
                    .position(x: geo.size.width - 53, y: 80)
                    .allowsHitTesting(false).accessibilityHidden(true)
                HStack(alignment: .top, spacing: 13) {
                    Image(systemName: kind.icon).font(.system(size: 24, weight: .regular))
                        .foregroundStyle(accent).frame(width: 31, height: 30)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(kind.title).font(.system(size: 20, weight: .bold)).tracking(-0.3)
                        Text(kind.subtitle).font(.system(size: 12)).foregroundStyle(Color(white: 0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }.frame(maxWidth: geo.size.width * 0.5, alignment: .leading)
                    Spacer(minLength: 0)
                }.padding(20)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85)).padding(8)
                    .background(.white.opacity(0.11), in: Circle())
                    .position(x: geo.size.width - 25, y: geo.size.height - 23)
            }.clipShape(RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(LinearGradient(
                    colors: [accent.opacity(0.48), .white.opacity(0.08), accent.opacity(0.18)],
                    startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
                .background(PetPlatformMarker().allowsHitTesting(false))
        }.frame(height: 145)
    }

    @ViewBuilder private var artwork: some View {
        switch kind {
        case .appearance:
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(LinearGradient(
                    colors: [Color(red: 0.52, green: 0.38, blue: 0.85), Color(red: 0.13, green: 0.13, blue: 0.3)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "photo.on.rectangle.angled").font(.system(size: 54, weight: .ultraLight))
                    .foregroundStyle(.white.opacity(0.55))
            }.frame(width: 90, height: 115).rotationEffect(.degrees(9))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.25), lineWidth: 1))
        case .pets:
            if let image = (PetCompanion(rawValue: settings.petCharacter) ?? .ghost).image {
                Image(uiImage: image).resizable().scaledToFit().opacity(0.65)
            } else {
                Image(systemName: "pawprint.fill").font(.system(size: 85)).foregroundStyle(accent.opacity(0.5))
            }
        case .application:
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 18).fill(LinearGradient(colors: [accent.opacity(0.36), .black], startPoint: .topLeading, endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 18).strokeBorder(accent.opacity(0.7), lineWidth: 1.5)
                Capsule().fill(.black).frame(width: 33, height: 9).padding(.top, 8)
                Image(systemName: "gearshape").font(.system(size: 38, weight: .light)).foregroundStyle(accent.opacity(0.8)).padding(.top, 47)
            }.frame(width: 75, height: 127)
        }
    }
}

private struct ApplicationSettingsView: View {
    @ObservedObject var store: ProjectsStore
    @EnvironmentObject private var collection: WallpaperCollectionStore
    @State private var importing = false
    @State private var error: String?
    var body: some View {
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(spacing: 24) {
                    PanelSection(title: "Обои и проекты") {
                        Button { importing = true } label: {
                            settingsRow("Импортировать .tendies", icon: "square.and.arrow.down")
                        }
                        Divider()
                        NavigationLink { RecentlyDeletedView(store: store) } label: {
                            settingsRow("Недавно удалённые", icon: "trash")
                        }
                    }
                    PanelSection(title: "О приложении") {
                        HStack {
                            Text("PocketForge").font(.headline)
                            Spacer()
                            Text(PocketForgeBuildInfo.version).foregroundStyle(.secondary)
                        }.padding(.vertical, 8)
                        HStack {
                            Text("Сборка")
                            Spacer()
                            Text(PocketForgeBuildInfo.build).foregroundStyle(.secondary)
                        }.font(.subheadline)
                        Divider()
                        Text("Оформление iPhone, темы код-пароля, обои и питомцы.")
                            .font(.footnote).foregroundStyle(.secondary)
                        CreatorCredits().padding(.top, 8)
                    }
                }.padding(20).padding(.bottom, 24)
            }
        }.navigationTitle("Приложение").navigationBarTitleDisplayMode(.inline)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.item]) { result in
            do {
                let url = try result.get()
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                try collection.importPackage(url)
            } catch { self.error = error.localizedDescription }
        }
        .alert("Импорт", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("ОК") { error = nil }
        } message: { Text(error ?? "") }
    }

    private func settingsRow(_ title: String, icon: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon).foregroundStyle(Color.accentColor).frame(width: 28)
            Text(title).foregroundStyle(.white)
            Spacer()
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
        }.padding(.vertical, 10).contentShape(Rectangle())
    }
}

struct AppearanceSettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var pickPhoto = false
    @State private var pickVideo = false
    @State private var draw = false
    @State private var busy = false
    @State private var error: String?
    private let colors = ["#0A84FF", "#5E5CE6", "#BF5AF2", "#FF375F", "#FF453A",
                          "#FF9F0A", "#FFD60A", "#30D158", "#64D2FF", "#98989D"]
    var body: some View {
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(spacing: 28) {
                    PanelSection(title: "Акцентный цвет") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                            ForEach(colors, id: \.self) { hex in
                                Button { settings.accentHex = hex } label: {
                                    Circle().fill(Color(hex: hex)).frame(width: 44, height: 44)
                                        .overlay {
                                            if settings.accentHex == hex {
                                                Image(systemName: "checkmark").font(.headline).foregroundStyle(.white)
                                            }
                                        }
                                        .overlay(Circle().stroke(.white.opacity(settings.accentHex == hex ? 1 : 0), lineWidth: 2).padding(-4))
                                }.accessibilityLabel(hex)
                            }
                        }.padding(.vertical, 8)
                        Divider()
                        ColorPicker("Свой цвет", selection: Binding(
                            get: { settings.accent }, set: { settings.accentHex = $0.hexString }
                        ), supportsOpacity: false)
                    }
                    PanelSection(title: "Фон главного меню") {
                        Button { pickPhoto = true } label: { Label("Фото из галереи", systemImage: "photo") }
                        Divider()
                        Button { pickVideo = true } label: { Label("Видео из галереи · до 6 с", systemImage: "video") }
                        if !settings.backgroundName.isEmpty {
                            Divider()
                            Button("Убрать фон", role: .destructive) { settings.backgroundName = "" }
                        }
                        if busy { ProgressView("Подготавливаю фон…") }
                    }.disabled(busy)
                    PanelSection(title: "Рисунок") {
                        Button { draw = true } label: { Label("Рисовать в главном меню", systemImage: "paintbrush.pointed") }
                    }
                }.padding(20)
            }
        }
        .navigationTitle("Оформление").navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $pickPhoto) {
            PhotoPicker(onLoading: { busy = true }, onFailure: { busy = false; error = $0 }) { image in
                busy = true
                DispatchQueue.global(qos: .userInitiated).async {
                    let name = UUID().uuidString + ".png"
                    do {
                        try FileManager.default.createDirectory(at: AppSettings.mediaDirectory, withIntermediateDirectories: true)
                        guard let data = image.pngData() else { throw MediaError.encoding }
                        try data.write(to: AppSettings.mediaDirectory.appendingPathComponent(name), options: .atomic)
                        DispatchQueue.main.async { settings.backgroundIsVideo = false; settings.backgroundName = name; busy = false }
                    } catch { DispatchQueue.main.async { self.error = error.localizedDescription; busy = false } }
                }
            }
        }
        .sheet(isPresented: $pickVideo) {
            VideoPicker { result in
                switch result {
                case .failure(let failure): error = failure.localizedDescription
                case .success(let url):
                    busy = true
                    Task {
                        do {
                            let name = try await MenuMedia.saveVideo(from: url)
                            settings.backgroundIsVideo = true
                            settings.backgroundName = name
                        } catch { self.error = error.localizedDescription }
                        try? FileManager.default.removeItem(at: url)
                        busy = false
                    }
                }
            }
        }
        .sheet(isPresented: $draw) { MenuDrawingView() }
        .alert("Не удалось изменить фон", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("ОК") { error = nil }
        } message: { Text(error ?? "") }
    }
}

struct PetSettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    private var selected: PetCompanion { PetCompanion(rawValue: settings.petCharacter) ?? .ghost }
    var body: some View {
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 12) {
                        if let image = selected.image {
                            Image(uiImage: image).resizable().scaledToFit()
                                .frame(height: 180).padding(.top, 16)
                        }
                        Text(selected.title).font(.title2.bold())
                        Text("Маленький спутник внутри PocketForge")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Toggle("Показывать питомца", isOn: $settings.petEnabled)
                            .padding(18)
                    }.padding(12).forgeSurface()
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(PetCompanion.allCases) { companion in
                            Button {
                                settings.petCharacter = companion.rawValue
                                settings.petEnabled = true
                            } label: {
                                VStack(spacing: 10) {
                                    if let image = companion.image {
                                        Image(uiImage: image).resizable().scaledToFit().frame(height: 112)
                                    }
                                    HStack(spacing: 6) {
                                        Text(companion.title).font(.system(size: 12, weight: .semibold)).lineLimit(2)
                                        if selected == companion {
                                            Image(systemName: "checkmark.circle.fill").foregroundStyle(settings.accent)
                                        }
                                    }.frame(minHeight: 32)
                                }.frame(maxWidth: .infinity).padding(12).forgeSurface(radius: 20)
                                    .overlay(RoundedRectangle(cornerRadius: 20)
                                        .strokeBorder(selected == companion ? settings.accent : .clear, lineWidth: 2))
                            }.buttonStyle(ForgePressStyle())
                                .accessibilityLabel(companion.title)
                                .accessibilityAddTraits(selected == companion ? [.isSelected] : [])
                        }
                    }
                    PanelSection(title: "Поведение") {
                        Toggle("Самостоятельные прыжки", isOn: $settings.petAutonomy)
                        Toggle("Лазать по краям экрана", isOn: $settings.petClimb)
                        Toggle("Раскачиваться и отдыхать", isOn: $settings.petSwing)
                        Toggle("Гравитация и наклон", isOn: $settings.petGravity)
                        GlassSlider(title: "Размер", value: $settings.petSize, range: 48...140) { String(format: "%.0f", $0) }
                    }
                    Text("Нажми на питомца — он подпрыгнет. Перетащи и отпусти — полетит с инерцией. Он приземляется на карточки, забирается по краям и раскачивается. Наклон и встряхивание меняют движение. При включённом уменьшении движения автопрыжки отключаются. Питомец появляется только внутри приложения.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding(20).padding(.bottom, 30)
            }
        }.navigationTitle("Питомцы").navigationBarTitleDisplayMode(.inline)
    }
}

struct MenuDrawingView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var drawing = BrushLayerData()
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    ColorPicker("Цвет", selection: Binding(get: { Color(hex: drawing.strokeColorHex) },
                        set: { drawing.strokeColorHex = $0.hexString }), supportsOpacity: false)
                    Button("Отменить штрих") { if !drawing.strokes.isEmpty { drawing.strokes.removeLast() } }
                }
                Slider(value: $drawing.lineWidth, in: 1...30)
                GeometryReader { geo in
                    BrushDrawingCanvas(data: $drawing, canvasSize: geo.size)
                        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 24))
                }
                Button("Очистить", role: .destructive) { drawing.strokes = [] }
            }.padding(20)
                .navigationTitle("Рисунок меню").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Готово") { settings.drawing = drawing; dismiss() }
                    }
                }
        }.onAppear { drawing = settings.drawing }
    }
}

struct RecentlyDeletedView: View {
    @ObservedObject var store: ProjectsStore
    @State private var deleting: WallpaperProject?
    var body: some View {
        List {
            if store.deletedProjects.isEmpty { Text("Удалённых проектов нет").foregroundStyle(.secondary) }
            ForEach(store.deletedProjects) { project in
                VStack(alignment: .leading, spacing: 10) {
                    Text(project.name).font(.headline)
                    HStack {
                        Button("Восстановить") { store.restore(project) }.buttonStyle(.bordered)
                        Spacer()
                        Button("Удалить навсегда", role: .destructive) { deleting = project }.buttonStyle(.borderless)
                    }
                }.padding(.vertical, 6)
            }
        }
        .navigationTitle("Недавно удалённые").navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Удалить проект без возможности восстановления?", isPresented: Binding(
            get: { deleting != nil }, set: { if !$0 { deleting = nil } }
        ), titleVisibility: .visible) {
            if let project = deleting {
                Button("Удалить навсегда", role: .destructive) { store.permanentlyDelete(project); deleting = nil }
            }
        }
    }
}

extension Color {
    var hexString: String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
