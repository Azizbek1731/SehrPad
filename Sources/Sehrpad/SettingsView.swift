import PadCore
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers

enum Page: String, CaseIterable, Identifiable {
    case general, design, zones, buttons, shapes
    var id: String { rawValue }
    var title: String { switch self { case .general: T("Umumiy", "Основные", "General"); case .design: T("Dizayn", "Дизайн", "Design"); case .zones: T("Zonalar", "Зоны", "Zones"); case .buttons: T("Tugmalar", "Кнопки", "Buttons"); case .shapes: T("Shakllar", "Фигуры", "Shapes") } }
    var symbol: String { switch self { case .general: "gearshape"; case .design: "paintpalette"; case .zones: "rectangle.inset.filled"; case .buttons: "square.grid.2x2"; case .shapes: "scribble.variable" } }
}

final class Navigation: ObservableObject {
    @Published var page: Page?
    /// Tugmalar bo'limida tanlangan ilova; nil — umumiy tugmalar.
    @Published var app: String?
    init(_ p: Page, _ a: String? = nil) { page = p; app = a }
}

struct SettingsView: View {
    @ObservedObject var c: Controller
    @ObservedObject var nav: Navigation
    @ObservedObject var updater = Updater.shared
    private var shmd: Bool { c.settings.style == .shmd }
    private var page: Page { get { nav.page ?? .general } nonmutating set { nav.page = newValue } }

    var body: some View {
        NavigationSplitView {
            List(Page.allCases, selection: $nav.page) { p in Label(p.title, systemImage: p.symbol).tag(p) }
                .navigationSplitViewColumnWidth(200)
                .safeAreaInset(edge: .bottom, spacing: 0) { UpdateBadge(u: updater) }
                .scrollContentBackground(shmd ? .hidden : .automatic)
                .background { if shmd { LinearGradient(colors: [Shmd.backdrop[0], Shmd.backdrop[1]], startPoint: .top, endPoint: .bottom).ignoresSafeArea() } }
        } detail: {
            Form {
                switch page {
                case .general: general
                case .design: design
                case .zones: zones
                case .buttons: buttons
                case .shapes: shapes
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(shmd ? .hidden : .automatic)
            .background { if shmd { LinearGradient(colors: Shmd.backdrop, startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea() } }
            .safeAreaInset(edge: .bottom, spacing: 0) { MadeByFooter() }
            .navigationTitle(page.title)
        }
        .id(c.settings.lang) // til almashsa, hamma yozuv qayta chiziladi
        .environment(\.layoutDirection, c.settings.lang.rightToLeft ? .rightToLeft : .leftToRight)
        .tint(shmd ? Shmd.accent : nil)
        .background(WindowLook(light: shmd))
        .overlay { KeyTipOverlay(tip: .shared) }
        .overlay { IntroOverlay(intro: .shared) }
        .onChange(of: c.settings.trigger) { KeyTip.shared.finish() }
        .onChange(of: c.trusted) { KeyTip.shared.startIfNew() }
        .frame(minWidth: 780, minHeight: 620)
    }

    /// Tugmalar bo'limida tanlangan ilovaning paneli ko'rsatiladi.
    private var shown: Settings {
        var s = c.settings
        if page == .buttons { s.buttons = s.buttons(for: nav.app) }
        return s
    }

    @ViewBuilder private var preview: some View {
        Section {
            PadMapView(settings: shown, zone: nil) { z in
                switch z { case .buttons: page = .buttons; case .shape: page = .shapes; default: page = .zones }
            }
            .environment(\.layoutDirection, .leftToRight) // trackpadning o'ngi va chapi tilga bog'liq emas
            .frame(maxWidth: 470).padding(20).frame(maxWidth: .infinity)
            .background(wall(c.settings.style).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder private func wall(_ s: PadStyle) -> some View { if s == .shmd { ShmdSky(colors: [Shmd.sky[0], Shmd.lilac[0], Shmd.pink[0]]) } else { Wallpaper() } }

    private var holdHint: String {
        let k = c.settings.trigger.title
        return T("{0} tugmasini bosib turing — trackpad boshqaruv paneliga aylanadi. Qo‘yib yuborsangiz, yana oddiy trackpad.",
                 "Удерживайте {0} — трекпад станет панелью управления. Отпустите — снова обычный трекпад.",
                 "Hold {0} and the trackpad becomes a control panel. Let go and it’s a normal trackpad again.", k)
    }

    @ViewBuilder private var general: some View {
        if !c.trusted {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("Bitta ruxsat kerak", "Нужно одно разрешение", "One permission needed"), systemImage: "hand.raised.fill").font(.headline).foregroundStyle(.orange)
                    Text(T("Sehrpad tugma bosilganini bilishi va kursorni to‘xtatib turishi uchun Universal kirish (Accessibility) ruxsati zarur. Ro‘yxatda Sehrpad’ni yoqing, ilova o‘zi ishga tushadi.", "Sehrpad нужен «Универсальный доступ», чтобы видеть нажатие клавиши и удерживать курсор на месте. Включите Sehrpad в списке — приложение заработает само.", "Sehrpad needs Accessibility access to notice the key press and hold the pointer still. Turn Sehrpad on in the list and it starts by itself."))
                        .fixedSize(horizontal: false, vertical: true).foregroundStyle(.secondary)
                    HStack {
                        Button(T("Ruxsat so‘rash", "Запросить доступ", "Request access")) { c.requestAccess() }.buttonStyle(.glassProminent)
                        Button(T("Tizim sozlamalarini ochish", "Открыть Системные настройки", "Open System Settings")) { c.openAccessSettings() }.buttonStyle(.glass)
                    }
                }.padding(.vertical, 4)
            }
        }
        preview
        Section {
            Picker(T("Til", "Язык", "Language"), selection: $c.settings.lang) { ForEach(Lang.allCases) { Text($0.title).tag($0) } }
            Toggle(T("Sehrpad yoqilgan", "Sehrpad включён", "Sehrpad enabled"), isOn: $c.settings.enabled)
            Picker(T("Bosib turiladigan tugma", "Клавиша удержания", "Key to hold"), selection: $c.settings.trigger) { ForEach(TriggerKey.allCases) { Text($0.title).tag($0) } }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { KeyTip.shared.row = $0 }
            Toggle(T("Ekranda trackpad xaritasini ko‘rsatish", "Показывать карту трекпада на экране", "Show trackpad map on screen"), isOn: $c.settings.showMap)
            Toggle(T("Dock’da ko‘rsatish", "Показывать в Dock", "Show in Dock"), isOn: $c.settings.showInDock)
            Toggle(T("Mac yonganda ochilsin", "Открывать при входе в систему", "Open at login"), isOn: Binding(get: { c.loginStatus == .enabled || c.loginStatus == .requiresApproval }, set: { c.setLogin($0) }))
            if c.loginStatus == .requiresApproval {
                Text(T("Tizim sozlamalari → Kirish obyektlarida tasdiqlang.", "Подтвердите в Системных настройках → Объекты входа.", "Approve it in System Settings → Login Items.")).font(.callout).foregroundStyle(.orange)
            }
            if updater.official {
                Toggle(isOn: $c.settings.autoUpdate) {
                    Text(T("Avtomatik yangilash", "Обновлять автоматически", "Update automatically"))
                    Text(T("Yangi versiya Mac bo‘sh turganda o‘zi o‘rnatiladi.", "Новая версия установится сама, когда Mac не используется.", "New versions install by themselves while your Mac is idle."))
                }
            }
            if let e = c.loginError { Text(e).font(.callout).foregroundStyle(.red) }
        } footer: {
            Text(holdHint)
        }
        Section(T("Holat", "Состояние", "Status")) {
            status(T("Universal kirish ruxsati", "Универсальный доступ", "Accessibility access"), c.trusted, c.trusted ? T("Berilgan", "Разрешён", "Granted") : T("Berilmagan", "Не разрешён", "Not granted"))
            status(T("Trackpad", "Трекпад", "Trackpad"), c.touchpads > 0, c.touchpads > 0 ? T("Ulangan", "Подключён", "Connected") : T("Topilmadi", "Не найден", "Not found"))
            status(T("Tugma kuzatuvi", "Отслеживание клавиши", "Key monitoring"), c.running, c.running ? T("Ishlayapti", "Работает", "Running") : c.settings.enabled ? T("Kutmoqda", "Ожидание", "Waiting") : T("O‘chirilgan", "Выключено", "Off"))
        }
    }

    private func status(_ t: String, _ ok: Bool, _ v: String) -> some View {
        LabeledContent(t) { Label(v, systemImage: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill").foregroundStyle(ok ? .green : .orange) }
    }

    @ViewBuilder private var design: some View {
        preview
        Section {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                ForEach(PadStyle.allCases) { s in
                    choice(s.title, c.settings.style == s, { c.settings.style = s }) {
                        PadMapView(settings: { var x = c.settings; x.style = s; return x }(), zone: nil).environment(\.layoutDirection, .leftToRight).allowsHitTesting(false)
                            .padding(7).background(wall(s).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)))
                    }
                }
            }.padding(.vertical, 4)
        } header: { Text(T("Ko‘rinish", "Вид", "Style")) } footer: {
            Text(T("Dizayn bilan birga trackpaddagi joylar ham ko‘chadi: qayerda chizilgan bo‘lsa, barmoq o‘sha yerda ishlaydi.", "Вместе с дизайном меняются и места на трекпаде: палец работает там, где нарисован элемент.", "The touch areas move with the design: your finger works exactly where each control is drawn."))
        }
        Section(T("Ranglar", "Цвета", "Colours")) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                ForEach(PadColor.allCases) { p in
                    let q = Palette.of(p, c.settings.style)
                    choice(p.title, c.settings.color == p, { c.settings.color = p }) {
                        HStack(spacing: 5) { ForEach([Zone.brightness, .seek, .volume], id: \.self) { Capsule().fill(q.fill($0)) } }
                            .frame(height: 34).padding(8).frame(maxWidth: .infinity).background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(white: 0.13)))
                    }
                }
            }.padding(.vertical, 4)
        }
    }

    private func choice(_ title: String, _ on: Bool, _ pick: @escaping () -> Void, @ViewBuilder _ art: () -> some View) -> some View {
        Button(action: pick) {
            VStack(spacing: 6) {
                art().overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(on ? Color.accentColor : .primary.opacity(0.12), lineWidth: on ? 3 : 1))
                Text(title).font(.callout).fontWeight(on ? .semibold : .regular).lineLimit(1).minimumScaleFactor(0.8)
            }.contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder private var zones: some View {
        preview
        Section(T("Faol zonalar", "Активные зоны", "Active zones")) {
            zoneToggle(.volume, T("O‘ng chet: tepaga-pastga suring", "Правый край: ведите вверх-вниз", "Right edge: slide up or down"))
            zoneToggle(.brightness, c.settings.layout.slidersRight
                ? T("O‘ngda, ovozning yonida: tepaga-pastga suring", "Справа, рядом с громкостью: ведите вверх-вниз", "Right side, next to volume: slide up or down")
                : T("Chap chet: tepaga-pastga suring", "Левый край: ведите вверх-вниз", "Left edge: slide up or down"))
            zoneToggle(.seek, c.settings.layout.flipped
                ? T("Tepa chiziq: suring yoki uchiga bir marta teging", "Верхняя полоса: ведите или коснитесь конца", "Top strip: slide, or tap an end")
                : T("Past chet: suring yoki uchiga bir marta teging", "Нижний край: ведите или коснитесь конца", "Bottom edge: slide, or tap an end"))
            zoneToggle(.buttons, c.settings.layout.flipped
                ? T("Past chet: suring va barmoqni ko‘taring", "Нижний край: ведите и поднимите палец", "Bottom edge: slide, then lift your finger")
                : T("Tepa chiziq: suring va barmoqni ko‘taring", "Верхняя полоса: ведите и поднимите палец", "Top strip: slide, then lift your finger"))
            zoneToggle(.shape, T("O‘rta qism: shakl chizing", "Середина: нарисуйте фигуру", "Middle: draw a shape"))
        }
        Section(T("Ovoz va yorqinlik", "Громкость и яркость", "Volume and brightness")) {
            Picker(T("Boshqarish usuli", "Способ управления", "Control style"), selection: $c.settings.absoluteLevels) {
                Text(T("Surish bilan (nisbiy)", "Скольжением (относительно)", "Slide (relative)")).tag(false)
                Text(T("Barmoq turgan joy (aniq)", "По месту пальца (точно)", "Finger position (absolute)")).tag(true)
            }
            LabeledContent(T("Sezgirlik", "Чувствительность", "Sensitivity")) {
                Slider(value: $c.settings.sensitivity, in: 0.5...2, step: 0.25) { EmptyView() } minimumValueLabel: { Text(T("Past", "Низкая", "Low")) } maximumValueLabel: { Text(T("Yuqori", "Высокая", "High")) }.frame(width: 260)
            }.disabled(c.settings.absoluteLevels)
        }
        Section { Picker(T("Video chizig‘i nimani o‘tkazadi", "Что листает полоса видео", "Video strip skips"), selection: $c.settings.seekMode) { ForEach(SeekMode.allCases) { Text($0.title).tag($0) } } }
        footer: { Text(T("Video ichida: faol oynaga ← → tugmalari yuboriladi. YouTube va ko‘pchilik pleyerlar shu bilan bir necha soniyaga siljiydi.", "Внутри видео: активному окну отправляются клавиши ← →. YouTube и большинство плееров перематывают по ним на несколько секунд.", "Within a video: the ← → keys are sent to the active window. YouTube and most players skip a few seconds with them.")) }
    }

    private func zoneToggle(_ z: Zone, _ hint: String) -> some View {
        Toggle(isOn: Binding(get: { c.settings.isOn(z) }, set: { if $0 { c.settings.zones.insert(z.rawValue) } else { c.settings.zones.remove(z.rawValue) } })) {
            HStack(spacing: 10) {
                Image(systemName: z.symbol).foregroundStyle(.white).font(.system(size: 12, weight: .semibold)).frame(width: 26, height: 26)
                    .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(z.color.mix(with: .black, by: 0.25)))
                VStack(alignment: .leading, spacing: 1) { Text(z.title); Text(hint).font(.caption).foregroundStyle(.secondary) }
            }
        }
    }

    @ViewBuilder private var buttons: some View {
        preview
        Section {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                chip(nil)
                ForEach(c.settings.appButtons) { chip($0.id) }
                addApp
            }.padding(.vertical, 4)
        } header: { Text(T("Qaysi ilovada", "В каком приложении", "In which app")) } footer: {
            Text(T("Ilova oldinda turganda panelda uning o‘z tugmalari chiqadi, qolgan joyda umumiylari.", "Когда приложение активно, на панели его собственные кнопки, в остальных местах — общие.", "When an app is in front, the panel shows its own buttons. Everywhere else it shows the common ones."))
        }
        Section { ForEach(0..<5, id: \.self) { i in ActionRow(title: T("{0}-tugma", "Кнопка {0}", "Button {0}", "\(i + 1)"), symbol: nil, action: button(i)) } }
        footer: {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("Barmoqni tugmalar bo‘ylab suring, keraklisida ko‘taring. Bekor qilish uchun trackpad o‘rtasiga suring.", "Ведите пальцем по кнопкам и поднимите на нужной. Для отмены уведите палец к середине.", "Slide along the buttons and lift on the one you want. To cancel, move your finger to the middle."))
                Text(T("“Matn yozish” matnni kursor turgan joyga yozadi. Parol saqlamang: matn shifrlanmaydi.", "«Вставить текст» печатает текст там, где стоит курсор. Не храните пароли: текст не шифруется.", "“Type text” types at the cursor. Don’t store passwords here: the text isn’t encrypted."))
            }
        }
        Section {
            HStack {
                Button(T("Boshlang‘ich holatga qaytarish", "Вернуть исходные", "Restore defaults")) {
                    let d = Settings().buttons
                    c.settings.setButtons(nav.app.map { AppButtons.template($0, d) } ?? d, for: nav.app)
                }.buttonStyle(.glass)
                if let id = nav.app {
                    Spacer()
                    Button(T("Bu ilova tugmalarini olib tashlash", "Убрать кнопки этого приложения", "Remove this app’s buttons"), role: .destructive) { nav.app = nil; c.settings.appButtons.removeAll { $0.id == id } }.buttonStyle(.glass)
                }
            }
        }
    }

    private func button(_ i: Int) -> Binding<PadAction> {
        let id = nav.app
        return Binding(get: { c.settings.buttons(for: id)[i] }, set: { var b = c.settings.buttons(for: id); b[i] = $0; c.settings.setButtons(b, for: id) })
    }

    private func chip(_ id: String?) -> some View {
        let on = nav.app == id, shape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        return Button { nav.app = id } label: {
            HStack(spacing: 8) {
                if let id, let i = AppButtons.icon(id) { Image(nsImage: i).resizable().frame(width: 24, height: 24) }
                else { Image(systemName: id == nil ? "globe" : "app.dashed").font(.system(size: 16)).frame(width: 24, height: 24) }
                Text(id.map(AppButtons.name) ?? T("Hamma joyda", "Везде", "Everywhere")).fontWeight(on ? .semibold : .regular).lineLimit(1).minimumScaleFactor(0.75)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10).frame(height: 40).background(shape.fill(.primary.opacity(on ? 0.1 : 0.05)))
            .overlay(shape.strokeBorder(on ? (shmd ? Shmd.accent : .accentColor) : .clear, lineWidth: 2)).contentShape(shape)
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Ochiq turgan ilovalar ro'yxatdan, qolganlari fayldan tanlanadi.
    private var addApp: some View {
        let used = Set(c.settings.appButtons.map(\.id) + [Bundle.main.bundleIdentifier ?? ""])
        let open = Set(NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }.compactMap(\.bundleIdentifier)).subtracting(used)
            .map { ($0, AppButtons.name($0)) }.sorted { $0.1.localizedCaseInsensitiveCompare($1.1) == .orderedAscending }
        return Menu {
            ForEach(open, id: \.0) { id, name in Button(name) { add(id) } }
            Divider()
            Button(T("Boshqa ilova…", "Другое приложение…", "Other app…")) {
                let p = NSOpenPanel()
                p.directoryURL = URL(filePath: "/Applications"); p.allowedContentTypes = [.application]; p.allowsMultipleSelection = false
                p.prompt = T("Tanlash", "Выбрать", "Choose"); p.message = T("Ilova tanlang", "Выберите приложение", "Choose an app")
                if p.runModal() == .OK, let u = p.url, let id = Bundle(url: u)?.bundleIdentifier { add(id) }
            }
        } label: { Label(T("Ilova qo‘shish", "Добавить приложение", "Add app"), systemImage: "plus").frame(maxWidth: .infinity) }
        .menuStyle(.button).buttonStyle(.glass).controlSize(.large)
    }
    private func add(_ id: String) {
        if !c.settings.appButtons.contains(where: { $0.id == id }) { c.settings.appButtons.append(AppButtons(id: id, buttons: AppButtons.template(id, c.settings.buttons))) }
        nav.app = id
    }

    @ViewBuilder private var shapes: some View {
        Section {
            ForEach(PadShape.allCases, id: \.self) { s in
                ActionRow(title: s.title, symbol: s.symbol, action: Binding(
                    get: { c.settings.shapes[s.rawValue] ?? PadAction(.none) }, set: { c.settings.shapes[s.rawValue] = $0 }))
            }
        } header: { Text(T("Shakl → amal", "Фигура → действие", "Shape → action")) } footer: { Text(T("Shaklni trackpad o‘rtasida bir harakatda chizing va barmoqni ko‘taring.", "Нарисуйте фигуру одним движением в середине трекпада и поднимите палец.", "Draw the shape in one stroke in the middle of the trackpad, then lift your finger.")) }
        Section { Button(T("Boshlang‘ich holatga qaytarish", "Вернуть исходные", "Restore defaults")) { c.settings.shapes = Settings().shapes }.buttonStyle(.glass) }
    }
}

struct ActionRow: View {
    let title: String
    let symbol: String?
    @Binding var action: PadAction

    var body: some View {
        LabeledContent {
            HStack(spacing: 8) {
                if action.kind == .openApp { Button(action.value == nil ? T("Tanlash…", "Выбрать…", "Choose…") : action.title) { chooseApp() }.buttonStyle(.glass) }
                if action.kind == .openURL {
                    TextField("", text: Binding(get: { action.value ?? "" }, set: { action.value = $0 }), prompt: Text("youtube.com"))
                        .labelsHidden().textFieldStyle(.roundedBorder).frame(width: 150)
                }
                if action.kind == .typeText {
                    TextField("", text: Binding(get: { action.value ?? "" }, set: { action.value = $0 }), prompt: Text(T("Matn", "Текст", "Text")), axis: .vertical)
                        .labelsHidden().textFieldStyle(.roundedBorder).lineLimit(1...4).multilineTextAlignment(.leading).frame(width: 190)
                }
                Picker("", selection: Binding(get: { action.kind }, set: { k in
                    guard k != action.kind else { return }
                    if k == .openApp { chooseApp() } else { action = PadAction(k) }
                })) {
                    ForEach(ActionKind.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }.labelsHidden().frame(width: 200, alignment: .trailing)
            }
        } label: {
            HStack(spacing: 10) {
                if let symbol { Image(systemName: symbol).font(.system(size: 15, weight: .medium)).foregroundStyle(Zone.shape.color).frame(width: 30) }
                else { ActionIcon(action: action, size: 15).frame(width: 30) }
                Text(title)
            }
        }
    }

    private func chooseApp() {
        let p = NSOpenPanel()
        p.directoryURL = URL(filePath: "/Applications"); p.allowedContentTypes = [.application]
        p.allowsMultipleSelection = false; p.prompt = T("Tanlash", "Выбрать", "Choose"); p.message = T("Ochiladigan ilovani tanlang", "Выберите приложение для запуска", "Choose the app to open")
        if p.runModal() == .OK, let u = p.url { action = PadAction(.openApp, u.path(percentEncoded: false)) }
    }
}

/// Shisha ostidagi rangli fon: usiz shishaning o'zi ko'rinmaydi.
struct Wallpaper: View {
    var body: some View {
        MeshGradient(width: 3, height: 3,
                     points: [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.55, 0.45], [1, 0.5], [0, 1], [0.5, 1], [1, 1]],
                     colors: [Color(red: 0.16, green: 0.12, blue: 0.42), Color(red: 0.42, green: 0.22, blue: 0.62), Color(red: 0.86, green: 0.40, blue: 0.48),
                              Color(red: 0.08, green: 0.26, blue: 0.58), Color(red: 0.24, green: 0.42, blue: 0.80), Color(red: 0.62, green: 0.34, blue: 0.68),
                              Color(red: 0.04, green: 0.16, blue: 0.34), Color(red: 0.06, green: 0.44, blue: 0.58), Color(red: 0.12, green: 0.22, blue: 0.52)])
    }
}
