import AppKit
import Foundation

struct Canvas {
    let size = CGSize(width: 1320, height: 2868)
    let image: NSImage

    init() {
        image = NSImage(size: size)
        image.lockFocus()
        NSColor(red: 0.043, green: 0.071, blue: 0.125, alpha: 1).setFill()
        NSRect(origin: .zero, size: size).fill()
    }

    func finish(to url: URL) throws {
        image.unlockFocus()
        guard
            let tiff = image.tiffRepresentation,
            let rep = NSBitmapImageRep(data: tiff),
            let png = rep.representation(using: .png, properties: [:])
        else {
            throw NSError(domain: "OnePDFScreenshots", code: 1)
        }
        try png.write(to: url)
    }
}

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> NSColor {
    NSColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: 1)
}

func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ fill: NSColor, radius: CGFloat = 0) {
    fill.setFill()
    let path = NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: radius, yRadius: radius)
    path.fill()
}

func strokeRect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, stroke: NSColor, radius: CGFloat = 0, width: CGFloat = 2) {
    stroke.setStroke()
    let path = NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: radius, yRadius: radius)
    path.lineWidth = width
    path.stroke()
}

func text(_ value: String, _ x: CGFloat, _ y: CGFloat, size: CGFloat, weight: NSFont.Weight = .regular, fill: NSColor = .white, align: NSTextAlignment = .left, width: CGFloat = 1080) {
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = align
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: fill,
        .paragraphStyle: paragraph
    ]
    value.draw(in: NSRect(x: x, y: y, width: width, height: size * 1.4), withAttributes: attrs)
}

func pageGlyph(x: CGFloat, y: CGFloat, scale: CGFloat = 1) {
    rect(x, y, 402 * scale, 628 * scale, color(248, 251, 255))
    rect(x, y + 126 * scale, 126 * scale, 502 * scale, color(227, 236, 247))
    let fold = NSBezierPath()
    fold.move(to: CGPoint(x: x + 276 * scale, y: y))
    fold.line(to: CGPoint(x: x + 402 * scale, y: y + 126 * scale))
    fold.line(to: CGPoint(x: x + 276 * scale, y: y + 126 * scale))
    fold.close()
    color(184, 202, 223).setFill()
    fold.fill()
    rect(x + 50 * scale, y + 282 * scale, 292 * scale, 34 * scale, color(88, 112, 139), radius: 17 * scale)
    rect(x + 50 * scale, y + 388 * scale, 292 * scale, 34 * scale, color(88, 112, 139), radius: 17 * scale)
}

func phoneFrame() {
    rect(150, 228, 1020, 2120, color(248, 251, 255), radius: 86)
    rect(195, 358, 930, 1860, color(242, 245, 249), radius: 40)
    text("OnePDF", 195, 2090, size: 34, weight: .bold, fill: color(17, 24, 39), align: .center, width: 930)
}

func caption(title: String, subtitle: String) {
    text(title, 120, 2588, size: 92, weight: .bold, fill: color(248, 251, 255), width: 1080)
    text(subtitle, 120, 2498, size: 44, fill: color(184, 202, 223), width: 1080)
}

func scanScreenshot(to url: URL) throws {
    let canvas = Canvas()
    caption(title: "Scan paper fast", subtitle: "Open OnePDF and start with the iOS document scanner.")
    phoneFrame()
    pageGlyph(x: 330, y: 868)
    let teal = color(49, 214, 180)
    rect(240, 1748, 210, 56, teal, radius: 28)
    rect(240, 1594, 56, 210, teal, radius: 28)
    rect(870, 1748, 210, 56, teal, radius: 28)
    rect(1024, 1594, 56, 210, teal, radius: 28)
    rect(240, 698, 210, 56, teal, radius: 28)
    rect(240, 698, 56, 210, teal, radius: 28)
    rect(870, 698, 210, 56, teal, radius: 28)
    rect(1024, 698, 56, 210, teal, radius: 28)
    rect(300, 590, 720, 88, color(0, 122, 255), radius: 28)
    text("Scan again", 300, 609, size: 34, weight: .bold, fill: .white, align: .center, width: 720)
    try canvas.finish(to: url)
}

func thumbnail(_ x: CGFloat, _ label: String) {
    rect(x, 1160, 230, 310, .white, radius: 18)
    strokeRect(x, 1160, 230, 310, stroke: color(205, 213, 223), radius: 18, width: 3)
    rect(x + 40, 1360, 150, 28, color(95, 120, 149), radius: 14)
    rect(x + 40, 1280, 130, 28, color(95, 120, 149), radius: 14)
    rect(x + 162, 1412, 76, 76, color(243, 244, 246), radius: 38)
    text(label, x, 1058, size: 28, weight: .bold, fill: color(107, 114, 128), width: 230)
}

func reviewScreenshot(to url: URL) throws {
    let canvas = Canvas()
    caption(title: "Review each page", subtitle: "Check thumbnails and remove pages before sharing.")
    phoneFrame()
    text("PDF ready", 270, 1940, size: 52, weight: .bold, fill: color(17, 24, 39), width: 780)
    text("3 pages scanned", 270, 1880, size: 34, fill: color(107, 114, 128), width: 780)
    rect(270, 1766, 780, 92, color(0, 122, 255), radius: 28)
    text("Share PDF", 270, 1787, size: 34, weight: .bold, fill: .white, align: .center, width: 780)
    thumbnail(270, "Page 1")
    thumbnail(545, "Page 2")
    thumbnail(820, "Page 3")
    rect(270, 1018, 780, 88, .white, radius: 28)
    strokeRect(270, 1018, 780, 88, stroke: color(205, 213, 223), radius: 28, width: 3)
    text("Scan again", 270, 1038, size: 34, weight: .bold, fill: color(0, 122, 255), align: .center, width: 780)
    try canvas.finish(to: url)
}

func shareScreenshot(to url: URL) throws {
    let canvas = Canvas()
    caption(title: "Share one PDF", subtitle: "Export through the iOS share sheet with no account.")
    phoneFrame()
    text("PDF ready", 270, 1940, size: 52, weight: .bold, fill: color(17, 24, 39), width: 780)
    text("Ready to share", 270, 1880, size: 34, fill: color(107, 114, 128), width: 780)
    rect(270, 1766, 780, 92, color(0, 122, 255), radius: 28)
    text("Share PDF", 270, 1787, size: 34, weight: .bold, fill: .white, align: .center, width: 780)
    rect(240, 688, 840, 650, .white, radius: 52)
    strokeRect(240, 688, 840, 650, stroke: color(209, 213, 219), radius: 52, width: 3)
    rect(570, 1268, 180, 10, color(209, 213, 219), radius: 5)
    text("OnePDF.pdf", 240, 1180, size: 34, weight: .bold, fill: color(17, 24, 39), align: .center, width: 840)
    let items: [(String, String, NSColor, NSColor, CGFloat)] = [
        ("M", "Mail", color(229, 243, 255), color(0, 122, 255), 310),
        ("F", "Files", color(232, 248, 238), color(40, 167, 69), 515),
        ("S", "Save", color(238, 242, 255), color(88, 86, 214), 720)
    ]
    for item in items {
        rect(item.4, 968, 130, 130, item.2, radius: 32)
        text(item.0, item.4, 1004, size: 52, weight: .bold, fill: item.3, align: .center, width: 130)
        text(item.1, item.4, 908, size: 24, fill: color(55, 65, 81), align: .center, width: 130)
    }
    rect(310, 786, 700, 72, color(243, 244, 246), radius: 22)
    text("Choose where your PDF goes", 310, 804, size: 30, fill: color(17, 24, 39), align: .center, width: 700)
    try canvas.finish(to: url)
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let output = root.appendingPathComponent("Release/Screenshots/iphone-6.9")
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
try scanScreenshot(to: output.appendingPathComponent("01-scan-paper-fast.png"))
try reviewScreenshot(to: output.appendingPathComponent("02-review-pages.png"))
try shareScreenshot(to: output.appendingPathComponent("03-share-one-pdf.png"))
