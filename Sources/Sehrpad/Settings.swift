import AppKit
import PadCore

enum TriggerKey: String, Codable, CaseIterable, Identifiable {
    case rightCommand, rightOption, leftCommand, leftOption, leftControl
    var id: String { rawValue }
    var title: String {
        switch self {
        case .rightCommand: T("O‘ng ⌘ Command", "Правый ⌘ Command", "Right ⌘ Command")
        case .rightOption: T("O‘ng ⌥ Option", "Правый ⌥ Option", "Right ⌥ Option")
        case .leftCommand: T("Chap ⌘ Command", "Левый ⌘ Command", "Left ⌘ Command")
        case .leftOption: T("Chap ⌥ Option", "Левый ⌥ Option", "Left ⌥ Option")
        case .leftControl: T("Chap ⌃ Control", "Левый ⌃ Control", "Left ⌃ Control")
        }
    }
    /// Chap tugmalar kundalik birikmalarda band, sozlamada ogohlantiriladi.
    var isLeft: Bool { [.leftCommand, .leftOption, .leftControl].contains(self) }
    var symbol: String {
        switch self { case .rightCommand, .leftCommand: "command"; case .rightOption, .leftOption: "option"; case .leftControl: "control" }
    }
    var glyph: String {
        switch self { case .rightCommand, .leftCommand: "⌘"; case .rightOption, .leftOption: "⌥"; case .leftControl: "⌃" }
    }
    var keyCode: Int64 {
        switch self { case .rightCommand: 54; case .rightOption: 61; case .leftCommand: 55; case .leftOption: 58; case .leftControl: 59 }
    }
    /// Chap/o'ng tugmani ajratadigan qurilma biti.
    var deviceBit: UInt64 {
        switch self { case .rightCommand: 0x10; case .rightOption: 0x40; case .leftCommand: 0x8; case .leftOption: 0x20; case .leftControl: 0x1 }
    }
    var mask: CGEventFlags {
        switch self { case .rightCommand, .leftCommand: .maskCommand; case .rightOption, .leftOption: .maskAlternate; case .leftControl: .maskControl }
    }
}

enum ActionKind: String, Codable, CaseIterable, Identifiable {
    case none, openApp, openURL, typeText, newTab, closeTab, reopenTab, prevSlide, nextSlide, screenshot, screenshotArea, showDesktop, missionControl, appExpose
    case playPause, nextTrack, prevTrack, mute, spotlight, lockScreen, displaySleep
    var id: String { rawValue }
    var title: String {
        switch self {
        case .none: T("Hech narsa", "Ничего", "Nothing")
        case .openApp: T("Ilova ochish", "Открыть приложение", "Open app")
        case .openURL: T("Sayt ochish", "Открыть сайт", "Open website")
        case .typeText: T("Matn yozish", "Вставить текст", "Type text")
        case .newTab: T("Yangi tab", "Новая вкладка", "New tab")
        case .closeTab: T("Tabni yopish", "Закрыть вкладку", "Close tab")
        case .reopenTab: T("Yopilgan tab", "Вернуть вкладку", "Reopen tab")
        case .prevSlide: T("Oldingi slayd", "Предыдущий слайд", "Previous slide")
        case .nextSlide: T("Keyingi slayd", "Следующий слайд", "Next slide")
        case .screenshot: T("Skrinshot", "Скриншот", "Screenshot")
        case .screenshotArea: T("Skrinshot (qism)", "Снимок области", "Area screenshot")
        case .showDesktop: T("Ish stoli", "Рабочий стол", "Show Desktop")
        case .missionControl: "Mission Control"
        case .appExpose: "App Exposé"
        case .playPause: T("Play/Pauza", "Плей/Пауза", "Play/Pause")
        case .nextTrack: T("Keyingi trek", "Следующий трек", "Next track")
        case .prevTrack: T("Oldingi trek", "Предыдущий трек", "Previous track")
        case .mute: T("Ovozsiz", "Без звука", "Mute")
        case .spotlight: "Spotlight"
        case .lockScreen: T("Ekranni qulflash", "Заблокировать экран", "Lock screen")
        case .displaySleep: T("Ekranni o‘chirish", "Выключить экран", "Turn display off")
        }
    }
    var symbol: String {
        switch self {
        case .none: "circle.dashed"
        case .openApp: "app.dashed"
        case .openURL: "globe"
        case .typeText: "character.cursor.ibeam"
        case .newTab: "plus.rectangle.on.rectangle"
        case .closeTab: "xmark.rectangle.fill"
        case .reopenTab: "arrow.uturn.backward"
        case .prevSlide: "arrow.left.square.fill"
        case .nextSlide: "arrow.right.square.fill"
        case .screenshot: "camera.viewfinder"
        case .screenshotArea: "rectangle.dashed"
        case .showDesktop: "menubar.dock.rectangle"
        case .missionControl: "rectangle.3.group"
        case .appExpose: "macwindow.on.rectangle"
        case .playPause: "playpause.fill"
        case .nextTrack: "forward.end.fill"
        case .prevTrack: "backward.end.fill"
        case .mute: "speaker.slash.fill"
        case .spotlight: "magnifyingglass"
        case .lockScreen: "lock.fill"
        case .displaySleep: "moon.fill"
        }
    }
}

struct PadAction: Codable, Equatable {
    var kind: ActionKind
    /// Ilova yo'li, sayt manzili yoki yoziladigan matn.
    var value: String?

    init(_ kind: ActionKind, _ value: String? = nil) { self.kind = kind; self.value = value }

    var url: URL? {
        guard kind == .openURL, let v = value?.trimmingCharacters(in: .whitespaces), !v.isEmpty else { return nil }
        guard let u = URL(string: v.contains("://") ? v : "https://" + v),
              ["http", "https"].contains(u.scheme?.lowercased() ?? ""), u.host()?.isEmpty == false else { return nil }
        return u
    }
    var title: String {
        switch kind {
        case .openApp:
            guard let value else { return T("Ilova tanlang", "Выберите приложение", "Choose an app") }
            return (FileManager.default.displayName(atPath: value) as NSString).replacingOccurrences(of: ".app", with: "")
        case .openURL: return url?.host()?.replacingOccurrences(of: "www.", with: "") ?? T("Sayt", "Сайт", "Website")
        case .typeText:
            let line = value?.split(whereSeparator: \.isNewline).first?.trimmingCharacters(in: .whitespaces) ?? ""
            return line.isEmpty ? kind.title : line.count > 18 ? line.prefix(17) + "…" : line
        default: return kind.title
        }
    }
    var appIcon: NSImage? {
        guard kind == .openApp, let value, FileManager.default.fileExists(atPath: value) else { return nil }
        return NSWorkspace.shared.icon(forFile: value)
    }
}

enum SeekMode: String, Codable, CaseIterable, Identifiable {
    case arrows, tracks
    var id: String { rawValue }
    var title: String { self == .arrows ? T("Video ichida (← → tugmalari)", "Внутри видео (клавиши ← →)", "Within a video (← → keys)") : T("Treklar orasida", "Между треками", "Between tracks") }
}

/// Bitta ilova oldinda turgandagi tugmalar.
struct AppButtons: Codable, Equatable, Identifiable {
    /// Ilovaning bundle identifikatori.
    var id: String
    var buttons: [PadAction]

    static func url(_ id: String) -> URL? { NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) }
    static func name(_ id: String) -> String { url(id).map { FileManager.default.displayName(atPath: $0.path(percentEncoded: false)).replacingOccurrences(of: ".app", with: "") } ?? id }
    static func icon(_ id: String) -> NSImage? { url(id).map { NSWorkspace.shared.icon(forFile: $0.path(percentEncoded: false)) } }

    private static let browsers = ["com.google.Chrome", "com.apple.Safari", "org.mozilla.firefox", "com.microsoft.edgemac", "com.brave.Browser", "company.thebrowser.Browser", "com.operasoftware.Opera", "ru.yandex.desktop.yandex-browser"]
    private static let slides = ["com.apple.iWork.Keynote", "com.apple.Keynote", "com.microsoft.Powerpoint"]
    /// Tanish ilovalar uchun tayyor to'plam, boshqalarida umumiy tugmalardan boshlanadi.
    static func template(_ id: String, _ common: [PadAction]) -> [PadAction] {
        if browsers.contains(id) { return [.newTab, .closeTab, .reopenTab, .playPause, .mute].map { PadAction($0) } }
        if slides.contains(id) { return [.prevSlide, .nextSlide, .screenshot, .playPause, .mute].map { PadAction($0) } }
        return common
    }
    static let standard: [AppButtons] = (browsers.prefix(2) + slides).filter { url($0) != nil }.map { AppButtons(id: $0, buttons: template($0, [])) }
}

struct Settings: Codable, Equatable {
    var enabled = true
    var lang = Lang.preferred()
    var trigger = TriggerKey.rightCommand
    var showMap = true
    var showInDock = true
    var autoUpdate = true
    var style = PadStyle.shmd
    var color = PadColor.asl
    var zones: Set<String> = Set(Zone.allCases.map(\.rawValue))
    var sensitivity = 1.0
    var absoluteLevels = false
    var seekMode = SeekMode.arrows
    var buttons: [PadAction] = [
        PadAction(.openApp, "/System/Applications/Notes.app"), PadAction(.screenshot),
        PadAction(.showDesktop), PadAction(.playPause), PadAction(.mute),
    ]
    var appButtons = AppButtons.standard
    var shapes: [String: PadAction] = [
        PadShape.circle.rawValue: PadAction(.missionControl),
        PadShape.square.rawValue: PadAction(.screenshotArea),
        PadShape.triangle.rawValue: PadAction(.playPause),
        PadShape.check.rawValue: PadAction(.showDesktop),
        PadShape.caret.rawValue: PadAction(.appExpose),
        PadShape.zed.rawValue: PadAction(.displaySleep),
        PadShape.right.rawValue: PadAction(.nextTrack),
        PadShape.left.rawValue: PadAction(.prevTrack),
    ]

    init() {}
    /// Yangi versiyada maydon qo'shilsa ham eski sozlamalar yo'qolmaydi.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self), d = Settings()
        func get<T: Decodable>(_ k: CodingKeys, _ def: T) -> T { ((try? c.decodeIfPresent(T.self, forKey: k)) ?? nil) ?? def }
        // Til tanlovi bo'lmagan eski versiyalar faqat o'zbekcha edi.
        lang = get(.lang, .uz)
        enabled = get(.enabled, d.enabled); trigger = get(.trigger, d.trigger)
        style = get(.style, d.style); color = get(.color, d.color)
        showMap = get(.showMap, d.showMap); showInDock = get(.showInDock, d.showInDock); zones = get(.zones, d.zones)
        sensitivity = min(2, max(0.5, get(.sensitivity, d.sensitivity)))
        absoluteLevels = get(.absoluteLevels, d.absoluteLevels); seekMode = get(.seekMode, d.seekMode)
        autoUpdate = get(.autoUpdate, d.autoUpdate)
        let b = get(.buttons, d.buttons); buttons = b.count == 5 ? b : d.buttons
        appButtons = get(.appButtons, d.appButtons).filter { $0.buttons.count == 5 }
        shapes = get(.shapes, d.shapes)
    }

    /// Shu ilovaning tugmalari; alohida to'plami bo'lmasa, umumiysi.
    func buttons(for app: String?) -> [PadAction] { appButtons.first { $0.id == app }?.buttons ?? buttons }
    mutating func setButtons(_ b: [PadAction], for app: String?) {
        guard let app else { buttons = b; return }
        if let i = appButtons.firstIndex(where: { $0.id == app }) { appButtons[i].buttons = b }
    }

    func isOn(_ z: Zone) -> Bool { zones.contains(z.rawValue) }
    var layout: PadLayout {
        var l = style.layout; l.enabled = Set(Zone.allCases.filter(isOn)); return l
    }

    static let key = "settings.v1"
    static func load() -> Settings {
        guard let d = UserDefaults.standard.data(forKey: key), let s = try? JSONDecoder().decode(Settings.self, from: d) else { return Settings() }
        return s
    }
    func save() { if let d = try? JSONEncoder().encode(self) { UserDefaults.standard.set(d, forKey: Self.key) } }
}
