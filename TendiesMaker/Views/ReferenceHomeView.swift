import SwiftUI
import UIKit
import Darwin

enum DeviceIdentity {
    static var hardware: String {
        var size = 0
        guard sysctlbyname("hw.machine", nil, &size, nil, 0) == 0, size > 0 else { return UIDevice.current.model }
        var bytes = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.machine", &bytes, &size, nil, 0) == 0 else { return UIDevice.current.model }
        return String(cString: bytes)
    }
    static let models: [String: String] = [
        "iPhone11,8": "iPhone XR", "iPhone11,2": "iPhone XS", "iPhone11,4": "iPhone XS Max", "iPhone11,6": "iPhone XS Max",
        "iPhone12,1": "iPhone 11", "iPhone12,3": "iPhone 11 Pro", "iPhone12,5": "iPhone 11 Pro Max",
        "iPhone12,8": "iPhone SE (2)", "iPhone13,1": "iPhone 12 mini", "iPhone13,2": "iPhone 12",
        "iPhone13,3": "iPhone 12 Pro", "iPhone13,4": "iPhone 12 Pro Max",
        "iPhone14,4": "iPhone 13 mini", "iPhone14,5": "iPhone 13", "iPhone14,2": "iPhone 13 Pro",
        "iPhone14,3": "iPhone 13 Pro Max", "iPhone14,6": "iPhone SE (3)", "iPhone14,7": "iPhone 14",
        "iPhone14,8": "iPhone 14 Plus", "iPhone15,2": "iPhone 14 Pro", "iPhone15,3": "iPhone 14 Pro Max",
        "iPhone15,4": "iPhone 15", "iPhone15,5": "iPhone 15 Plus", "iPhone16,1": "iPhone 15 Pro",
        "iPhone16,2": "iPhone 15 Pro Max", "iPhone17,3": "iPhone 16", "iPhone17,4": "iPhone 16 Plus",
        "iPhone17,1": "iPhone 16 Pro", "iPhone17,2": "iPhone 16 Pro Max",
        "iPhone18,3": "iPhone 17", "iPhone18,1": "iPhone 17 Pro", "iPhone18,2": "iPhone 17 Pro Max"
    ]
    static var detectedName: String { models[hardware] ?? hardware }
}

struct ReferenceHomeView: View {
    @ObservedObject var projects: ProjectsStore
    @EnvironmentObject private var settings: AppSettings
    @AppStorage("device.display.model") private var model = ""
    @AppStorage("device.photo.revision") private var portraitRevision = 0
    @State private var tab: ForgeTab = .home
    @State private var destination: ForgeFeature?
    @State private var query = ""
    @State private var toolCategory: ForgeToolCategory?
    @State private var collapsedToolCategories = Set<ForgeToolCategory>()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var displayed: String { model.isEmpty ? DeviceIdentity.detectedName : model }

    var body: some View {
        Group {
            switch tab {
            case .home: home
            case .tools: tools
            case .settings: SettingsView(store: projects).safeAreaInset(edge: .bottom, spacing: 0) { dock }
            }
        }
        .fullScreenCover(item: $destination) { feature in
            Group {
            switch feature {
            case .pets:
                NavigationStack {
                    PetSettingsView().toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Готово") { destination = nil }
                        }
                    }
                }.forgeFeatureLifecycle()
            case .wallpaper: WallpapersHubView(projects: projects, onClose: { destination = nil }).forgeFeatureLifecycle()
            case .passcode: PasscodeView(onClose: { destination = nil }).forgeFeatureLifecycle()
            case .customDisplay:
                NavigationStack { CustomDisplayView(onClose: { destination = nil }) }.forgeFeatureLifecycle()
            case .collections:
                CollectionsView(title: "Каталог обоев", onClose: { destination = nil }).forgeFeatureLifecycle()
            case .statusBar:
                StatusBarDraftView(onClose: { destination = nil }).forgeFeatureLifecycle()
            case .animationSpeed:
                AnimationSpeedDraftView(onClose: { destination = nil }).forgeFeatureLifecycle()
            case .therminal:
                TherminalDraftView(onClose: { destination = nil }).forgeFeatureLifecycle()
            case .dynamicIsland:
                DynamicIslandDraftView(onClose: { destination = nil }).forgeFeatureLifecycle()
            }
            }.overlay {
                if settings.petEnabled { PetOverlay().environmentObject(settings).ignoresSafeArea() }
            }
        }
    }

    private var home: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    NavigationLink { DeviceAppearanceView() } label: {
                        ForgeDeviceHero(model: displayed)
                    }.buttonStyle(ForgePressStyle()).id(portraitRevision)
                    HStack(alignment: .center, spacing: 12) {
                        ForgeMark().frame(width: 33, height: 32)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("PocketForge").font(.system(size: 29, weight: .bold, design: .rounded)).tracking(-0.9)
                            Text("\(displayed) · iOS \(UIDevice.current.systemVersion)")
                                .font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        Spacer(minLength: 0)
                    }
                    CreatorCredits()
                    HStack(spacing: 10) {
                        shortcut(.passcode)
                        shortcut(.wallpaper)
                        shortcut(.customDisplay)
                    }
                    HStack(alignment: .top, spacing: 12) {
                        Button { destination = .wallpaper } label: {
                            ForgeWallpaperTile().frame(height: 190)
                        }.buttonStyle(ForgePressStyle())
                        Button { destination = .customDisplay } label: {
                            VStack(alignment: .leading, spacing: 15) {
                                Image(systemName: "iphone").font(.system(size: 28, weight: .light))
                                Spacer(minLength: 5)
                                Text("Custom\nDisplay").font(.system(size: 21, weight: .semibold)).tracking(-0.5)
                                HStack {
                                    Text("Разрешение").font(.system(size: 11)).foregroundStyle(.secondary)
                                    Spacer(minLength: 0)
                                    Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold))
                                }
                            }.padding(18).frame(maxWidth: .infinity, minHeight: 190, maxHeight: 190, alignment: .leading)
                                .forgeSurface()
                        }.buttonStyle(ForgePressStyle())
                    }
                    Button {
                        withAnimation(reduceMotion ? nil : .snappy(duration: 0.25)) { tab = .tools }
                    } label: {
                        HStack {
                            Text("Все инструменты").font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Image(systemName: "arrow.right").font(.system(size: 14, weight: .medium))
                        }.padding(.vertical, 10)
                    }.buttonStyle(ForgePressStyle())
                }.padding(.horizontal, 20).padding(.bottom, 16)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { dock }
            .background { forgeBackground }
            .toolbar(.hidden, for: .navigationBar)
        }.tint(.white)
    }

    private var toolsAccent: Color { Color(red: 0.12, green: 0.73, blue: 1) }
    private var tools: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Инструменты").font(.system(size: 32, weight: .bold)).tracking(-1)
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("Поиск", text: $query).autocorrectionDisabled()
                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }.accessibilityLabel("Очистить поиск")
                        }
                    }.padding(.horizontal, 15).padding(.vertical, 12).forgeSurface(radius: 16)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            toolsFilter(nil, title: "Все")
                            ForEach(ForgeToolCategory.allCases) { category in
                                toolsFilter(category, title: category.title)
                            }
                        }.padding(.vertical, 3)
                    }
                    ForEach(ForgeToolCategory.allCases) { category in
                        let features = filteredFeatures.filter { $0.category == category }
                        if !features.isEmpty { toolsGroup(category, features: features) }
                    }
                    if filteredFeatures.isEmpty { ContentUnavailableView.search(text: query) }
                    if toolCategory == nil && query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        NavigationLink { DeviceAppearanceView() } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "iphone").foregroundStyle(toolsAccent).frame(width: 26)
                                Text("Цвет и модель iPhone").font(.subheadline.weight(.medium))
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                            }.padding(16).forgeSurface(radius: 18)
                        }.buttonStyle(ForgePressStyle())
                    }
                }.padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) { dock }
            .background(Color.black).toolbar(.hidden, for: .navigationBar)
        }.tint(toolsAccent)
    }

    private func toolsFilter(_ category: ForgeToolCategory?, title: String) -> some View {
        let selected = toolCategory == category
        return Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                toolCategory = category
            }
        } label: {
            Text(title).font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white).padding(.horizontal, 14).padding(.vertical, 10)
                .background {
                    Capsule().fill(selected ? toolsAccent : Color(white: 0.11))
                }
                .overlay(Capsule().strokeBorder(selected ? Color.white.opacity(0.35) : Color.white.opacity(0.1), lineWidth: 1))
                .shadow(color: selected ? toolsAccent.opacity(0.25) : .clear, radius: 8, y: 2)
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func toolsGroup(_ category: ForgeToolCategory, features: [ForgeFeature]) -> some View {
        let searching = !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let expanded = searching || !collapsedToolCategories.contains(category)
        return VStack(alignment: .leading, spacing: 10) {
            Button {
                guard !searching else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                    if collapsedToolCategories.contains(category) { collapsedToolCategories.remove(category) }
                    else { collapsedToolCategories.insert(category) }
                }
            } label: {
                HStack {
                    Text(category.title).font(.system(size: 18, weight: .semibold))
                    Text(String(features.count)).font(.caption.weight(.medium)).foregroundStyle(.secondary)
                    Spacer()
                    Image(systemName: expanded ? "chevron.down" : "chevron.right")
                        .font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
                }.padding(.horizontal, 2).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityValue(expanded ? "Развёрнуто" : "Свёрнуто")
            if expanded {
                VStack(spacing: 0) {
                    ForEach(features) { feature in
                        Button { destination = feature } label: {
                            HStack(spacing: 13) {
                                Image(systemName: feature.icon).font(.system(size: 21, weight: .regular))
                                    .foregroundStyle(toolsAccent).frame(width: 28)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(feature.title).font(.system(size: 16, weight: .semibold))
                                    Text(feature.subtitle).font(.system(size: 12)).foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(.secondary)
                            }.padding(.horizontal, 16).padding(.vertical, 15)
                                .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(ForgePressStyle())
                        if feature.id != features.last?.id {
                            Divider().overlay(Color.white.opacity(0.035)).padding(.leading, 57)
                        }
                    }
                }.forgeSurface(radius: 19)
            }
        }
    }

    private var filteredFeatures: [ForgeFeature] {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return ForgeFeature.allCases.filter { feature in
            (toolCategory == nil || feature.category == toolCategory) &&
            (search.isEmpty || (feature.title + " " + feature.subtitle + " " + feature.category.title)
                .localizedCaseInsensitiveContains(search))
        }
    }
    private var forgeBackground: some View {
        RadialGradient(colors: [Color(white: 0.09), .black],
                       center: .topTrailing, startRadius: 0, endRadius: 620)
    }
    private func shortcut(_ feature: ForgeFeature) -> some View {
        Button { destination = feature } label: {
            VStack(spacing: 10) {
                Image(systemName: feature.icon).font(.system(size: 22, weight: .regular))
                Text(feature.title).font(.system(size: 11, weight: .medium)).multilineTextAlignment(.center).lineLimit(2)
            }.padding(.horizontal, 6).frame(maxWidth: .infinity).frame(height: 88).forgeSurface(radius: 20)
        }.buttonStyle(ForgePressStyle())
    }
    private var dock: some View {
        HStack(spacing: 6) {
            ForEach(ForgeTab.allCases) { item in
                Button {
                    withAnimation(reduceMotion ? nil : .snappy(duration: 0.25)) { tab = item }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: item.icon).font(.system(size: 17, weight: .medium))
                        Text(item.title).font(.system(size: 10, weight: .medium))
                    }.frame(maxWidth: .infinity).padding(.vertical, 11)
                        .foregroundStyle(tab == item ? (item == .tools ? toolsAccent : .white) : Color(white: 0.55))
                        .background {
                            if tab == item {
                                ForgeDockSelection().matchedGeometryEffect(id: "dock", in: dockAnimation)
                            }
                        }
                        .contentShape(Capsule())
                }.buttonStyle(ForgePressStyle()).accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }.padding(6).modifier(ForgeDockGlass())
            .shadow(color: .black.opacity(0.35), radius: 18, y: 7)
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 8)
    }
    @Namespace private var dockAnimation
}

private extension View {
    func forgeFeatureLifecycle() -> some View {
        modifier(ToolSurfaceLifecycle())
    }
}

private struct ToolSurfaceLifecycle: ViewModifier {
    @State private var ready = false

    func body(content: Content) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if ready { content.transition(.opacity) }
        }
        .task { await Task.yield(); ready = true }
        .onDisappear { Hotd0gEngine.discardRuntimeState() }
    }
}

private enum ForgeTab: String, CaseIterable, Identifiable {
    case home, tools, settings
    var id: String { rawValue }
    var title: String {
        switch self { case .home: return "Главная"; case .tools: return "Инструменты"; case .settings: return "Настройки" }
    }
    var icon: String {
        switch self { case .home: return "house.fill"; case .tools: return "square.grid.2x2"; case .settings: return "gearshape" }
    }
}

// Add new modules here; both the searchable tools screen and routing use this registry.
private enum ForgeToolCategory: String, CaseIterable, Identifiable {
    case appearance, system, entertainment
    var id: String { rawValue }
    var title: String {
        switch self {
        case .appearance: return "Оформление"
        case .system: return "Система"
        case .entertainment: return "Развлечения"
        }
    }
}

private enum ForgeFeature: String, CaseIterable, Identifiable {
    case passcode, wallpaper, customDisplay, collections, statusBar, animationSpeed, therminal, dynamicIsland, pets
    var category: ForgeToolCategory {
        switch self {
        case .passcode, .wallpaper, .customDisplay, .collections: return .appearance
        case .statusBar, .animationSpeed, .therminal, .dynamicIsland: return .system
        case .pets: return .entertainment
        }
    }
    var id: String { rawValue }
    var title: String {
        switch self {
        case .pets: return "Питомцы"
        case .passcode: return "Код-пароль"
        case .wallpaper: return "Обои .tendies"
        case .customDisplay: return "Custom Display"
        case .collections: return "Каталог обоев"
        case .statusBar: return "Status Bar"
        case .animationSpeed: return "Animation Speed"
        case .therminal: return "Therminal"
        case .dynamicIsland: return "Dynamic Island"
        }
    }
    var subtitle: String {
        switch self {
        case .pets: return "Персонажи, прыжки по карточкам и лазание"
        case .passcode: return "Фото, клавиши и темы экрана пароля"
        case .wallpaper: return "Создание и импорт анимированных обоев"
        case .customDisplay: return "Своя ширина и высота экрана"
        case .collections: return "Сохранённые проекты и пакеты"
        case .statusBar: return "Название оператора и скрытие значков Wi-Fi, VPN, батареи"
        case .animationSpeed: return "Скорость анимаций открытия и закрытия приложений"
        case .therminal: return "Встроенный терминал: команды и файлы"
        case .dynamicIsland: return "Отключение Dynamic Island"
        }
    }
    var icon: String {
        switch self {
        case .pets: return "pawprint"
        case .passcode: return "lock"
        case .wallpaper: return "photo.on.rectangle.angled"
        case .customDisplay: return "iphone"
        case .collections: return "square.grid.2x2"
        case .statusBar: return "antenna.radiowaves.left.and.right"
        case .animationSpeed: return "timer"
        case .therminal: return "terminal"
        case .dynamicIsland: return "capsule.portrait"
        }
    }
}

struct ReferenceRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 19, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 34, height: 36).background(color.gradient, in: RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline).foregroundStyle(.white)
                if !subtitle.isEmpty { Text(subtitle).font(.caption).foregroundStyle(.secondary) }
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
        }.padding(.vertical, 5).contentShape(Rectangle())
    }
}
