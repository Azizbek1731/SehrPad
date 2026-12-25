import AppKit
import SwiftUI
// Ilova belgisi: pastel osmonda jilmaygan yulduzcha.
// swift scripts/icon.swift <iconset papkasi>            — Mac belgisi
// swift scripts/icon.swift --windows <Assets papkasi>   — Sehrpad.ico va logo.png
func h(_ v: UInt32) -> Color { Color(red: Double(v >> 16 & 255) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255) }
let ink = h(0x3B2A7A), honey = [h(0xFFE08A), h(0xF5B93F)], pink = h(0xF2749F)

struct Star: Shape {
    func path(in r: CGRect) -> Path {
        let R = min(r.width, r.height) / 2, w = R * 0.44
        let core = Path { p in
            p.addLines((0..<10).map { i in
                let a = -Double.pi / 2 + Double(i) * .pi / 5, d = i % 2 == 0 ? R - w / 2 : R * 0.42
                return CGPoint(x: r.midX + d * cos(a), y: r.midY + R * 0.05 + d * sin(a))
            })
            p.closeSubpath()
        }
        return core.union(core.strokedPath(StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round)))
    }
}
struct Smile: Shape {
    func path(in r: CGRect) -> Path { Path { p in p.move(to: CGPoint(x: r.minX, y: r.minY)); p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY), control: CGPoint(x: r.midX, y: r.maxY * 2)) } }
}
struct Logo: View {
    /// Kichik o'lchamda yulduz va ko'zlar yirikroq, mayda bezaklar yo'q.
    let small: Bool
    var body: some View {
        let s: CGFloat = small ? 760 : 660, e: CGFloat = small ? 1.35 : 1, card = RoundedRectangle(cornerRadius: 186, style: .continuous)
        ZStack {
            card.fill(LinearGradient(colors: [h(0xCDBBFF), h(0xF7CFEA), h(0xFFE3C2)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: .black.opacity(0.26), radius: 20, y: 12)
            if !small {
                Image(systemName: "heart.fill").font(.system(size: 78)).foregroundStyle(pink.opacity(0.85)).rotationEffect(.degrees(-14)).offset(x: -300, y: 262)
                Image(systemName: "sparkle").font(.system(size: 104)).foregroundStyle(.white).offset(x: 296, y: -292)
                Image(systemName: "sparkle").font(.system(size: 60)).foregroundStyle(.white.opacity(0.9)).offset(x: -316, y: -236)
            }
            Star().fill(LinearGradient(colors: honey, startPoint: .topLeading, endPoint: .bottomTrailing)
                .shadow(.inner(color: .white.opacity(0.8), radius: 26, x: 16, y: 26)).shadow(.inner(color: h(0xB57C10).opacity(0.5), radius: 32, x: -12, y: -26)))
                .shadow(color: h(0xB57C10).opacity(0.38), radius: 34, y: 22).frame(width: s, height: s).offset(y: 6)
            HStack(spacing: s * 0.13 / e) { ForEach(0..<2, id: \.self) { _ in Ellipse().fill(ink).frame(width: s * 0.078 * e, height: s * 0.105 * e).overlay(alignment: .topTrailing) { Circle().fill(.white).frame(width: s * 0.034).offset(x: -s * 0.009, y: s * 0.016).opacity(small ? 0 : 1) } } }
            HStack(spacing: s * 0.29) { ForEach(0..<2, id: \.self) { _ in Ellipse().fill(pink.opacity(0.6)).frame(width: s * 0.1, height: s * 0.062) } }.offset(y: s * 0.095).opacity(small ? 0 : 1)
            Smile().stroke(ink, style: StrokeStyle(lineWidth: s * 0.03 * e, lineCap: .round)).frame(width: s * 0.13 * e, height: s * 0.05 * e).offset(y: s * 0.115)
            card.strokeBorder(LinearGradient(colors: [.white, .white.opacity(0.35)], startPoint: .top, endPoint: .bottom), lineWidth: 10)
        }.frame(width: 824, height: 824).frame(width: 1024, height: 1024)
    }
}
MainActor.assumeIsolated {
    @MainActor func png(_ px: Int) -> Data {
        let r = ImageRenderer(content: Logo(small: px <= 40)); r.scale = CGFloat(px) / 1024
        let img = r.cgImage!
        precondition(img.width == px && img.height == px, "o'lcham noto'g'ri: \(img.width)")
        return NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])!
    }
    let a = CommandLine.arguments
    if a[1] == "--windows" {
        let sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256], files = sizes.map(png)
        var ico = Data()
        func put(_ v: Int, _ bytes: Int) { for i in 0..<bytes { ico.append(UInt8(v >> (8 * i) & 255)) } }
        put(0, 2); put(1, 2); put(sizes.count, 2)
        var at = 6 + 16 * sizes.count
        for (s, f) in zip(sizes, files) { put(s & 255, 1); put(s & 255, 1); put(0, 2); put(1, 2); put(32, 2); put(f.count, 4); put(at, 4); at += f.count }
        files.forEach { ico.append($0) }
        try! ico.write(to: URL(filePath: a[2] + "/Sehrpad.ico")); try! png(256).write(to: URL(filePath: a[2] + "/logo.png"))
    } else {
        for s in [16, 32, 128, 256, 512] { try! png(s).write(to: URL(filePath: "\(a[1])/icon_\(s)x\(s).png")); try! png(s * 2).write(to: URL(filePath: "\(a[1])/icon_\(s)x\(s)@2x.png")) }
    }
}
