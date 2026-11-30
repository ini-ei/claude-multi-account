import AppKit
import CoreImage

// 使い方: swift makeicon.swift <元の.icns> <出力iconset> <色相の回転(ラジアン)> <バッジ文字> <full|rounded>
//   full    : macOS 26 以降向け。端まで塗った正方形（OS が角丸に切り抜く）
//   rounded : macOS 15 以前向け。元アイコンの角丸の形のまま
let a = CommandLine.arguments
guard a.count >= 6, let src = NSImage(contentsOfFile: a[1]), let angle = Double(a[3]) else {
    FileHandle.standardError.write("usage: makeicon.swift <src.icns> <out.iconset> <hue> <letter> <full|rounded>\n".data(using: .utf8)!)
    exit(1)
}
let outDir = a[2], letter = a[4], full = (a[5] == "full")
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

func bitmap(_ px: Int) -> NSBitmapImageRep {
    NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                     colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
}

func render(_ px: Int) -> Data {
    let s = CGFloat(px)
    let rep = bitmap(px)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    src.draw(in: NSRect(x: 0, y: 0, width: s, height: s))
    NSGraphicsContext.restoreGraphicsState()

    // 色替え
    let ci = CIImage(bitmapImageRep: rep)!
    let hue = CIFilter(name: "CIHueAdjust")!
    hue.setValue(ci, forKey: kCIInputImageKey)
    hue.setValue(angle, forKey: kCIInputAngleKey)
    let cg = CIContext().createCGImage(hue.outputImage!, from: ci.extent)!

    let out = bitmap(px)
    NSGraphicsContext.saveGraphicsState()
    let g = NSGraphicsContext(bitmapImageRep: out)!
    NSGraphicsContext.current = g
    let c = g.cgContext
    var badge = NSRect(x: s * 0.60, y: s * 0.06, width: s * 0.38, height: s * 0.38)
    if full {
        // 地の色で全面を塗り、元アイコンを拡大して角丸の外側を画面外に出す
        let tinted = NSBitmapImageRep(cgImage: cg)
        (tinted.colorAt(x: Int(s * 0.25), y: Int(s * 0.5)) ?? NSColor.gray).setFill()
        NSRect(x: 0, y: 0, width: s, height: s).fill()
        let k: CGFloat = 1.32
        c.draw(cg, in: CGRect(x: s * (1 - k) / 2, y: s * (1 - k) / 2, width: s * k, height: s * k))
        badge = NSRect(x: s * 0.56, y: s * 0.08, width: s * 0.36, height: s * 0.36)
    } else {
        c.draw(cg, in: CGRect(x: 0, y: 0, width: s, height: s))
    }

    // 右下にバッジ（どの色の上でも読めるよう、濃い灰色＋白い縁）
    if !letter.isEmpty {
        NSColor.white.setFill()
        NSBezierPath(ovalIn: badge.insetBy(dx: -s * 0.015, dy: -s * 0.015)).fill()
        NSColor(white: 0.13, alpha: 1).setFill()
        NSBezierPath(ovalIn: badge).fill()
        let n = letter.count
        let font = NSFont.systemFont(ofSize: badge.width * (n == 1 ? 0.62 : 0.42), weight: .heavy)
        let str = NSAttributedString(string: letter, attributes: [.font: font, .foregroundColor: NSColor.white])
        let ts = str.size()
        str.draw(at: NSPoint(x: badge.midX - ts.width / 2, y: badge.midY - ts.height / 2))
    }
    NSGraphicsContext.restoreGraphicsState()
    return out.representation(using: .png, properties: [:])!
}

for base in [16, 32, 128, 256, 512] {
    try! render(base).write(to: URL(fileURLWithPath: "\(outDir)/icon_\(base)x\(base).png"))
    try! render(base * 2).write(to: URL(fileURLWithPath: "\(outDir)/icon_\(base)x\(base)@2x.png"))
}
