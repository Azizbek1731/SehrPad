import PadCore
import SwiftUI

/// "Shmd" dizayni: pastel ranglar, oq kartochkalar, bo'rtiq (3D) belgilar va yulduzcha.
enum Shmd {
    static func c(_ h: UInt32) -> Color {
        Color(red: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255)
    }
    static let ink = c(0x3B2A7A), soft = c(0x75659F), accent = c(0x7C5CE6)
    static let lilac = [c(0xBBA8FF), c(0x8B6FF0)], pink = [c(0xFFB6D2), c(0xF2749F)], honey = [c(0xFFE08A), c(0xF5B93F)]
    static let mint = [c(0xA4E8CB), c(0x4FBF93)], sky = [c(0xACD6FF), c(0x639FF2)]
    static let backdrop = [c(0xE3D8FF), c(0xF9DDF0), c(0xFFEFDB), c(0xDBF3EA)]

    static func clamp(_ v: Double) -> Double { min(1, max(0, v)) }
    /// Biroz oshib ketib joyiga qaytadigan harakat.
    static func pop(_ t: Double) -> Double { let x = clamp(t) - 1; return 1 + 2.7 * x * x * x + 1.7 * x * x }
}

private extension Shape {
    /// Plastilindek bo'rtiq sirt.
    func clay(_ c: [Color], _ k: CGFloat) -> some View {
        fill(LinearGradient(colors: c, startPoint: .topLeading, endPoint: .bottomTrailing)
            .shadow(.inner(color: .white.opacity(0.75), radius: 2.5 * k, x: 1.5 * k, y: 2.5 * k))
            .shadow(.inner(color: c.last!.mix(with: .black, by: 0.3).opacity(0.55), radius: 3 * k, x: -k, y: -2.5 * k)))
            .shadow(color: c.last!.opacity(0.35), radius: 4 * k, y: 2.5 * k)
    }
}

private extension View {
    func at(_ f: CGRect) -> some View { frame(width: max(0, f.width), height: max(0, f.height)).offset(x: f.minX, y: f.minY) }
}

// MARK: Bezaklar

struct PuffyStar: Shape {
    func path(in r: CGRect) -> Path {
        let R = min(r.width, r.height) / 2, w = R * 0.44
        let core = Path { p in
            for i in 0..<10 {
                let a = -Double.pi / 2 + Double(i) * .pi / 5, d = i % 2 == 0 ? R - w / 2 : R * 0.42
                let q = CGPoint(x: r.midX + d * cos(a), y: r.midY + R * 0.05 + d * sin(a))
                if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
            }
            p.closeSubpath()
        }
        return core.union(core.strokedPath(StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round)))
    }
}

private struct Cloud: Shape {
    func path(in r: CGRect) -> Path {
        let w = r.width, h = r.height
        func e(_ x: Double, _ y: Double, _ a: Double, _ b: Double) -> Path { Path(ellipseIn: CGRect(x: r.minX + x * w, y: r.minY + y * h, width: a * w, height: b * h)) }
        return Path(roundedRect: CGRect(x: r.minX, y: r.minY + h * 0.5, width: w, height: h * 0.5), cornerRadius: h * 0.25)
            .union(e(0.10, 0.22, 0.38, 0.66)).union(e(0.36, 0, 0.44, 0.88))
    }
}

private struct Smile: Shape {
    func path(in r: CGRect) -> Path { Path { p in p.move(to: CGPoint(x: r.minX, y: r.minY)); p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY), control: CGPoint(x: r.midX, y: r.maxY * 2)) } }
}

/// Yuzli yulduzcha.
struct StarBuddy: View {
    var size: CGFloat
    var body: some View {
        let eye = Ellipse().fill(Shmd.ink).overlay(alignment: .topTrailing) { Circle().fill(.white).frame(width: size * 0.032).offset(x: -size * 0.008, y: size * 0.014) }.frame(width: size * 0.075, height: size * 0.1)
        let cheek = Ellipse().fill(Shmd.pink[1].opacity(0.55)).frame(width: size * 0.1, height: size * 0.06)
        ZStack {
            PuffyStar().clay(Shmd.honey, size / 55)
            HStack(spacing: size * 0.13) { eye; eye }.offset(y: -size * 0.01)
            HStack(spacing: size * 0.28) { cheek; cheek }.offset(y: size * 0.085)
            Smile().stroke(Shmd.ink, style: StrokeStyle(lineWidth: size * 0.03, lineCap: .round)).frame(width: size * 0.12, height: size * 0.05).offset(y: size * 0.1)
        }.frame(width: size, height: size)
    }
}

/// Pastel osmon: bulutlar, yulduzchalar, yurakchalar.
struct ShmdSky: View {
    var colors = Shmd.backdrop
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height, u = min(w, h) / 100
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                cloud(26 * u).position(x: w * 0.13, y: h * 0.16)
                cloud(20 * u).position(x: w * 0.88, y: h * 0.27)
                cloud(30 * u).position(x: w * 0.82, y: h * 0.9)
                sign("sparkle", Shmd.honey, 6 * u).position(x: w * 0.3, y: h * 0.09)
                sign("star.fill", Shmd.honey, 5 * u).position(x: w * 0.93, y: h * 0.62)
                sign("heart.fill", Shmd.pink, 5 * u).position(x: w * 0.07, y: h * 0.7)
                sign("sparkle", Shmd.lilac, 5 * u).position(x: w * 0.2, y: h * 0.92)
                sign("heart.fill", Shmd.pink, 4 * u).position(x: w * 0.7, y: h * 0.08)
            }
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
    private func cloud(_ s: CGFloat) -> some View { Cloud().fill(.white.opacity(0.75)).frame(width: s, height: s * 0.56).shadow(color: Shmd.accent.opacity(0.12), radius: s * 0.08, y: s * 0.05) }
    private func sign(_ n: String, _ c: [Color], _ s: CGFloat) -> some View { Image(systemName: n).font(.system(size: s)).foregroundStyle(LinearGradient(colors: c, startPoint: .top, endPoint: .bottom)) }
}

// MARK: Panel

/// Trackpad paneli. O'lchamlar 600 birlik enga nisbatan, zonalar `settings.layout` dan olinadi.
struct ShmdMapView: View {
    let settings: Settings
    var zone: Zone?
    var finger: Pt?
    var stroke: [Pt] = []
    var highlight: Int?
    var content = HUDContent.none
    var levels: [Zone: Double] = [:]
    var animated = false
    var onTap: ((Zone) -> Void)?
    @Environment(\.accessibilityReduceMotion) private var calm

    private var own: Bool { settings.color == .asl }
    private var palette: Palette { .of(settings.color, .shmd) }
    private func tile(_ i: Int) -> [Color] { own ? [Shmd.lilac, Shmd.pink, Shmd.honey, Shmd.mint, Shmd.sky][i % 5] : [palette.vol, palette.bri, palette.seek, palette.pick, palette.vol][i % 5] }
    private var sky: [Color] { own ? Shmd.backdrop : [palette.vol[0], palette.bri[0], palette.seek[0]].map { $0.mix(with: .white, by: 0.72) } }

    var body: some View {
        GeometryReader { g in
            let s = g.size, k = s.width / 600, slab = RoundedRectangle(cornerRadius: 40 * k, style: .continuous)
            ZStack(alignment: .topLeading) {
                slab.fill(LinearGradient(colors: sky, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(slab.strokeBorder(.white.opacity(0.9), lineWidth: 2.5 * k))
                    .background(slab.fill(sky[0]).shadow(color: Shmd.ink.opacity(0.28), radius: 14 * k, y: 6 * k))
                ForEach([Zone.shape, .seek, .buttons, .brightness, .volume], id: \.self) { z in
                    if z == .shape || settings.isOn(z) {
                        let f = frame(z, s, k)
                        card(z, f, k)
                        Color.clear.contentShape(Rectangle()).onTapGesture { onTap?(z) }.at(f).allowsHitTesting(onTap != nil).accessibilityLabel(z.title)
                    }
                }
                if stroke.count > 1 { line(s, k) }
                if let finger, zone != .seek { touch(k).position(x: finger.x * s.width, y: (1 - finger.y) * s.height) }
            }
        }
        .aspectRatio(1.625, contentMode: .fit)
        .environment(\.colorScheme, .light)
        .foregroundStyle(Shmd.ink)
        .animation(.easeOut(duration: 0.18), value: zone)
    }

    private func frame(_ z: Zone, _ s: CGSize, _ k: CGFloat) -> CGRect {
        let r = settings.layout.rect(z)
        // Chetki kartochkalar taglikning chetidan bir xil uzoqlikda tursin.
        let x0 = r.minX < 0.001 ? 12.0 : 5, x1 = r.maxX > 0.999 ? 12.0 : 5, y0 = r.maxY > 0.999 ? 12.0 : 5, y1 = r.minY < 0.001 ? 12.0 : 5
        return CGRect(x: r.minX * s.width + x0 * k, y: (1 - r.maxY) * s.height + y0 * k, width: r.width * s.width - (x0 + x1) * k, height: r.height * s.height - (y0 + y1) * k)
    }

    @ViewBuilder private func card(_ z: Zone, _ f: CGRect, _ k: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 28 * k, style: .continuous), on = zone == z && z != .shape
        shape.fill(.white.opacity(z == .shape ? 0.55 : 0.86)).shadow(color: Shmd.accent.opacity(0.16), radius: 6 * k, y: 3 * k)
            .overlay(shape.strokeBorder(on ? AnyShapeStyle(palette.fill(z)) : AnyShapeStyle(.white), lineWidth: (on ? 3 : 1.5) * k)).at(f)
        switch z {
        case .volume, .brightness: slider(z, f, k)
        case .buttons: buttons(f, k)
        case .seek: seek(f, k)
        case .shape: center(k).at(f)
        }
    }

    private func num(_ s: CGFloat) -> Font { .system(size: s, weight: .heavy, design: .rounded).monospacedDigit() }
    private func badge(_ c: [Color], _ d: CGFloat, _ k: CGFloat, @ViewBuilder _ art: () -> some View) -> some View {
        RoundedRectangle(cornerRadius: d * 0.32, style: .continuous).clay(c, k).frame(width: d, height: d).overlay { art().foregroundStyle(.white).shadow(color: c.last!.mix(with: .black, by: 0.3).opacity(0.5), radius: k, y: k) }
    }

    private func slider(_ z: Zone, _ f: CGRect, _ k: CGFloat) -> some View {
        let level = levels[z], v = Shmd.clamp(level ?? 0), on = zone == z, c = palette.colors(z)
        let w = (on ? 50 : 42) * k, top = f.minY + 48 * k, h = f.height - 48 * k - 60 * k, bar = max(w * 0.5, h * v), r = 15 * k
        return ZStack(alignment: .topLeading) {
            Text(level.map { "\(Int(($0 * 100).rounded()))" } ?? "–").font(num(22 * k)).position(x: f.midX, y: f.minY + 27 * k)
            RoundedRectangle(cornerRadius: r, style: .continuous).fill(c[0].opacity(0.26)).at(CGRect(x: f.midX - w / 2, y: top, width: w, height: h))
            if v > 0 {
                RoundedRectangle(cornerRadius: min(r, bar / 2), style: .continuous).clay(c, k)
                    .overlay(alignment: .top) {
                        if bar > 58 * k { Image(systemName: z == .volume ? "music.note" : "star.fill").font(.system(size: 17 * k, weight: .bold)).foregroundStyle(.white.opacity(0.95)).padding(.top, 13 * k) }
                    }
                    .at(CGRect(x: f.midX - w / 2, y: top + h - bar, width: w, height: bar))
            }
            badge(c, 40 * k, k) { Image(systemName: z.levelSymbol(v)).font(.system(size: 18 * k, weight: .bold)) }.position(x: f.midX, y: f.maxY - 31 * k)
        }
    }

    /// Ovoz o'chgan paytda shu tugma uni yoqadi.
    private func unmutes(_ a: PadAction) -> Bool { a.kind == .mute && levels[.volume].map { $0 < 0.005 } == true }
    private func title(_ a: PadAction) -> String { unmutes(a) ? T("Ovozni yoqish", "Включить звук", "Unmute") : a.title }
    @ViewBuilder private func art(_ a: PadAction, _ i: Int, _ d: CGFloat, _ k: CGFloat) -> some View {
        if let icon = a.appIcon { Image(nsImage: icon).resizable().frame(width: d * 1.12, height: d * 1.12).frame(width: d, height: d) }
        else { badge(tile(i), d, k) { Image(systemName: unmutes(a) ? "speaker.wave.2.fill" : a.kind.symbol).font(.system(size: d * 0.43, weight: .bold)) } }
    }

    private func buttons(_ f: CGRect, _ k: CGFloat) -> some View {
        let w = f.width / 5
        return ForEach(Array(settings.buttons.enumerated()), id: \.offset) { i, a in
            let on = highlight == i, cell = CGRect(x: f.minX + CGFloat(i) * w, y: f.minY, width: w, height: f.height)
            RoundedRectangle(cornerRadius: 20 * k, style: .continuous).fill(tile(i)[0].opacity(on ? 0.45 : 0)).at(cell.insetBy(dx: 5 * k, dy: 6 * k))
            VStack(spacing: 5 * k) {
                art(a, i, 40 * k, k).scaleEffect(on ? 1.16 : 1)
                Text(title(a)).font(.system(size: 11 * k, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
            }.padding(.horizontal, 7 * k).at(cell)
        }.animation(.snappy(duration: 0.18), value: highlight)
    }

    private func seek(_ f: CGRect, _ k: CGFloat) -> some View {
        let r = settings.layout.rect(.seek), q = zone == .seek ? Shmd.clamp(finger.map { ($0.x - r.minX) / r.width } ?? 0.5) : 0.5
        let x0 = f.minX + 66 * k, w = f.width - 132 * k, knob = x0 + w * q, h = 12 * k, c = palette.seek
        return ZStack(alignment: .topLeading) {
            Capsule().fill(c[0].opacity(0.32)).at(CGRect(x: x0, y: f.midY - h / 2, width: w, height: h))
            Capsule().clay(c, k * 0.7).at(CGRect(x: x0, y: f.midY - h / 2, width: max(h, w * q), height: h))
            Circle().fill(.white).shadow(color: c[1].opacity(0.5), radius: 4 * k, y: 2 * k).overlay { PuffyStar().clay(own ? Shmd.honey : palette.bri, k * 0.6).padding(5 * k) }.frame(width: 34 * k, height: 34 * k).position(x: knob, y: f.midY)
            badge(tile(1), 38 * k, k) { Image(systemName: "backward.fill").font(.system(size: 16 * k, weight: .bold)) }.position(x: f.minX + 32 * k, y: f.midY)
            badge(tile(0), 38 * k, k) { Image(systemName: "forward.fill").font(.system(size: 16 * k, weight: .bold)) }.position(x: f.maxX - 32 * k, y: f.midY)
        }
    }

    @ViewBuilder private func center(_ k: CGFloat) -> some View {
        switch content {
        case .level(let z, let v):
            VStack(spacing: 0) {
                Text("\(Int((v * 100).rounded()))").font(num(74 * k))
                Text(z.title).font(.system(size: 17 * k, weight: .bold, design: .rounded)).foregroundStyle(Shmd.soft)
            }
        case .buttons(let i?) where settings.buttons.indices.contains(i):
            note(title(settings.buttons[i]), k) { art(settings.buttons[i], i, 66 * k, k * 1.4) }
        case .seek(let dir):
            note(dir > 0 ? T("Oldinga", "Вперёд", "Forward") : T("Orqaga", "Назад", "Back"), k) { badge(tile(dir > 0 ? 0 : 1), 66 * k, k * 1.4) { Image(systemName: dir > 0 ? "forward.fill" : "backward.fill").font(.system(size: 28 * k, weight: .bold)) } }
        case .message(let symbol, let text, let ok):
            note(text, k) { badge(ok ? tile(3) : Shmd.honey, 66 * k, k * 1.4) { Image(systemName: symbol).font(.system(size: 28 * k, weight: .bold)) } }
        default:
            if stroke.isEmpty {
                VStack(spacing: 4 * k) {
                    TimelineView(.animation(minimumInterval: 1 / 30, paused: !animated || calm)) { t in
                        let q = animated && !calm ? t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000) : 0
                        StarBuddy(size: 104 * k).rotationEffect(.degrees(4 * sin(q * 2.2))).offset(y: 3 * k * sin(q * 3.1))
                            .background {
                                ZStack {
                                    cloud(74 * k).offset(x: -112 * k, y: (22 + 3 * sin(q * 1.3)) * k)
                                    cloud(58 * k).offset(x: 112 * k, y: (-20 + 3 * sin(q * 1.3 + 2)) * k)
                                    decor("heart.fill", tile(1), 15 * k).offset(x: 88 * k, y: (32 + 2 * sin(q * 2)) * k)
                                    decor("sparkle", tile(2), 18 * k).offset(x: -82 * k, y: (-34 + 2 * sin(q * 2 + 1)) * k)
                                }
                            }
                    }
                    if settings.isOn(.shape) { Text(T("Shakl chizing", "Нарисуйте фигуру", "Draw a shape")).font(.system(size: 15 * k, weight: .bold, design: .rounded)) }
                }
            }
        }
    }
    private func cloud(_ s: CGFloat) -> some View { Cloud().fill(.white.opacity(0.9)).frame(width: s, height: s * 0.56).shadow(color: Shmd.accent.opacity(0.18), radius: s * 0.07, y: s * 0.05) }
    private func decor(_ n: String, _ c: [Color], _ s: CGFloat) -> some View { Image(systemName: n).font(.system(size: s)).foregroundStyle(LinearGradient(colors: c, startPoint: .top, endPoint: .bottom)) }
    private func note(_ text: String, _ k: CGFloat, @ViewBuilder _ art: () -> some View) -> some View {
        VStack(spacing: 14 * k) { art(); Text(text).font(.system(size: 19 * k, weight: .bold, design: .rounded)).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7) }.padding(.horizontal, 20 * k)
    }

    private func line(_ s: CGSize, _ k: CGFloat) -> some View {
        let p = Path { p in p.addLines(stroke.map { CGPoint(x: $0.x * s.width, y: (1 - $0.y) * s.height) }) }
        return ZStack {
            p.stroke(.white, style: StrokeStyle(lineWidth: 14 * k, lineCap: .round, lineJoin: .round)).shadow(color: Shmd.accent.opacity(0.3), radius: 5 * k)
            p.stroke(LinearGradient(colors: [tile(0)[1], tile(1)[1]], startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: 8 * k, lineCap: .round, lineJoin: .round))
        }
    }
    private func touch(_ k: CGFloat) -> some View {
        let c = palette.colors(zone ?? .shape)[1]
        return Circle().fill(RadialGradient(colors: [.white, c.opacity(0.65), c.opacity(0)], center: .center, startRadius: k, endRadius: 24 * k))
            .frame(width: 48 * k, height: 48 * k).opacity(zone == .buttons ? 0 : 1).allowsHitTesting(false)
    }
}

// MARK: Imzo va kirish sahnasi

/// "made by Azizbek for Shmd": harflar bo'ylab to'lqin yuguradi.
struct MadeBy: View {
    static let line = "made by Azizbek for Shmd"
    private static let letters: [(Character, Bool, Bool)] = line.split(separator: " ", omittingEmptySubsequences: false).enumerated().flatMap { i, w in
        (i == 0 ? [] : [(Character(" "), false, false)]) + w.map { ($0, w == "Azizbek", w == "Shmd") }
    }
    var size: CGFloat = 13
    /// To'lqin vaqti; nil — harakatsiz.
    var time: Double?
    /// Kirish sahnasida harflar birin-ketin chiqadi: shu paytdan boshlab o'tgan vaqt.
    var typed: Double?

    var body: some View {
        let n = Double(Self.letters.count), x = time.map { $0.truncatingRemainder(dividingBy: 3.6) / 3.6 * (n + 16) - 8 }
        HStack(spacing: 0) {
            ForEach(Self.letters.indices, id: \.self) { i in
                let (ch, me, you) = Self.letters[i], d = x.map { exp(-pow(Double(i) - $0, 2) / 5) } ?? 0
                let p = typed.map { ($0 - Double(i) * 0.035) / 0.32 } ?? 1
                Text(String(ch)).font(.system(size: size, weight: me || you ? .heavy : .semibold, design: .rounded))
                    .foregroundStyle((me ? Shmd.accent : you ? Shmd.pink[1] : Color.secondary).mix(with: Shmd.honey[1], by: d * 0.75))
                    .scaleEffect(typed == nil ? 1 + 0.18 * d : max(0.01, Shmd.pop(p)), anchor: .bottom).opacity(Shmd.clamp(p * 2)).offset(y: -size * 0.32 * d)
            }
        }
        .environment(\.layoutDirection, .leftToRight).fixedSize()
        .accessibilityElement(children: .ignore).accessibilityLabel(Self.line)
    }
}

/// Oynaning pastidagi qator. Oyna faol bo'lmasa harakat to'xtaydi, protsessor band bo'lmaydi.
struct MadeByFooter: View {
    @Environment(\.accessibilityReduceMotion) private var calm
    @Environment(\.controlActiveState) private var active
    var body: some View {
        let still = calm || active == .inactive
        TimelineView(.animation(minimumInterval: 1 / 30, paused: still)) { t in MadeBy(time: still ? nil : t.date.timeIntervalSinceReferenceDate) }
            .frame(maxWidth: .infinity).frame(height: 34).background(.thinMaterial)
    }
}

/// Oyna ochilganda bir marta o'ynaladigan sahna.
final class Intro: ObservableObject {
    static let shared = Intro()
    static let length = 3.0
    @Published private(set) var start: Date?
    private var done: (() -> Void)?

    func play(then: @escaping () -> Void) {
        done = then
        guard start == nil else { return }
        let s = Date(); start = s
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.length) { [weak self] in if self?.start == s { self?.finish() } }
    }
    func finish() {
        guard start != nil else { return }
        withAnimation(.easeOut(duration: 0.35)) { start = nil }
        let f = done; done = nil; f?()
    }
}

struct IntroOverlay: View {
    @ObservedObject var intro: Intro
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        ZStack {
            if let s = intro.start {
                TimelineView(.animation(paused: calm)) { t in IntroScene(e: calm ? Intro.length : t.date.timeIntervalSince(s)) }
                    .contentShape(Rectangle()).onTapGesture { intro.finish() } // bosilsa darhol o'tib ketadi
                    .transition(.opacity)
            }
        }.ignoresSafeArea()
    }
}

/// Sahnaning `e` soniyadagi ko'rinishi.
struct IntroScene: View {
    let e: Double
    var body: some View {
        let star = Shmd.pop(e / 0.55), name = Shmd.pop((e - 0.4) / 0.4), bob = sin(max(0, e - 0.55) * 4)
        ZStack {
            ShmdSky()
            VStack(spacing: 16) {
                ZStack {
                    ForEach(0..<8, id: \.self) { i in
                        let a = Double(i) / 8 * 2 * .pi + 0.3, p = Shmd.clamp((e - 0.3) / 0.7), d = 70 + 75 * p
                        Image(systemName: i % 2 == 0 ? "sparkle" : "heart.fill").font(.system(size: 17)).foregroundStyle([Shmd.pink, Shmd.lilac, Shmd.mint, Shmd.honey][i % 4][1])
                            .scaleEffect(max(0.01, p)).opacity(e < 0.3 ? 0 : 1 - 0.35 * Shmd.clamp((e - 1.4) / 1)).offset(x: d * cos(a), y: d * 0.72 * sin(a))
                    }
                    StarBuddy(size: 170).scaleEffect(max(0.01, star)).rotationEffect(.degrees((1 - Shmd.clamp(e / 0.55)) * -50 + 4 * bob)).offset(y: 4 * bob)
                }.frame(height: 250)
                Text(verbatim: "Sehrpad").font(.system(size: 50, weight: .heavy, design: .rounded)).foregroundStyle(Shmd.ink).scaleEffect(max(0.01, name)).opacity(Shmd.clamp((e - 0.4) * 5))
                MadeBy(size: 21, typed: e - 0.85)
            }
        }.environment(\.colorScheme, .light)
    }
}

/// Shmd tanlanganda oyna yorug' ko'rinishda bo'ladi, boshqa dizaynlarda tizim ko'rinishi qaytadi.
struct WindowLook: NSViewRepresentable {
    let light: Bool
    func makeNSView(context: Context) -> NSView { NSView() }
    func updateNSView(_ v: NSView, context: Context) {
        let look = light ? NSAppearance(named: .aqua) : nil
        DispatchQueue.main.async { if let w = v.window, w.appearance != look { w.appearance = look } }
    }
}
