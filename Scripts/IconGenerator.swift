import Foundation
import Cocoa
import CoreGraphics

func drawGitIcon(context: CGContext, size: CGSize, isTemplate: Bool) {
    let width = size.width
    let height = size.height
    
    // Config
    let strokeWidth = width * 0.08
    let nodeRadius = width * 0.12
    let mainColor = isTemplate ? NSColor.black : NSColor.white
    
    context.saveGState()
    
    if !isTemplate {
        // App Icon Background: Dark Rounded Rect
        let rect = CGRect(origin: .zero, size: size)
        let bgPath = CGPath(roundedRect: rect, cornerWidth: width * 0.22, cornerHeight: height * 0.22, transform: nil)
        context.addPath(bgPath)
        context.clip()
        
        // Gradient
        let colors = [NSColor(white: 0.25, alpha: 1.0).cgColor, NSColor(white: 0.15, alpha: 1.0).cgColor] as CFArray
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
            context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: height), end: CGPoint(x: 0, y: 0), options: [])
        }
        
        // Border
        context.addPath(bgPath)
        context.setLineWidth(width * 0.02)
        context.setStrokeColor(NSColor(white: 0.4, alpha: 1.0).cgColor)
        context.strokePath()
    }
    
    // Draw Git Graph
    // Coordinates
    let centerX = width * 0.35
    let branchX = width * 0.65
    let bottomY = height * 0.15
    let topY = height * 0.85
    let splitY = height * 0.4
    let mergeY = height * 0.7
    
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.setLineWidth(strokeWidth)
    context.setStrokeColor(mainColor.cgColor)
    context.setFillColor(mainColor.cgColor)
    
    // Main line (vertical)
    context.move(to: CGPoint(x: centerX, y: bottomY))
    context.addLine(to: CGPoint(x: centerX, y: topY))
    context.strokePath()
    
    // Branch line (curved)
    let branchPath = CGMutablePath()
    branchPath.move(to: CGPoint(x: centerX, y: splitY))
    // Curve out
    branchPath.addCurve(to: CGPoint(x: branchX, y: splitY + (mergeY - splitY)/2), control1: CGPoint(x: centerX, y: splitY + (mergeY - splitY)/4), control2: CGPoint(x: branchX, y: splitY + (mergeY - splitY)/4))
    // Straight up
    branchPath.addLine(to: CGPoint(x: branchX, y: mergeY))
    
    context.addPath(branchPath)
    context.strokePath()
    
    // Nodes (Circles)
    let nodes = [
        CGPoint(x: centerX, y: bottomY), // Start
        CGPoint(x: centerX, y: topY),    // End
        CGPoint(x: branchX, y: mergeY)   // Branch tip
    ]
    
    for point in nodes {
        let nodeRect = CGRect(x: point.x - nodeRadius, y: point.y - nodeRadius, width: nodeRadius * 2, height: nodeRadius * 2)
        if isTemplate {
             // For template, maybe just fill or stroke? Fill is better for visibility.
             context.fillEllipse(in: nodeRect)
        } else {
             context.setFillColor(NSColor.white.cgColor)
             context.fillEllipse(in: nodeRect)
        }
    }
    
    context.restoreGState()
}

func generateAppIcon() {
    let sizes = [16, 32, 128, 256, 512]
    let iconsetURL = URL(fileURLWithPath: "GitConf.iconset")
    
    try? FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)
    
    for size in sizes {
        // @1x
        savePng(size: size, scale: 1, to: iconsetURL)
        // @2x
        savePng(size: size, scale: 2, to: iconsetURL)
    }
    
    // Convert to icns
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    task.arguments = ["-c", "icns", "GitConf.iconset"]
    try? task.run()
    task.waitUntilExit()
    
    // Move to Resources
    let dest = URL(fileURLWithPath: "Sources/Resources/AppIcon.icns")
    try? FileManager.default.removeItem(at: dest)
    try? FileManager.default.moveItem(at: URL(fileURLWithPath: "GitConf.icns"), to: dest)
    
    // Cleanup
    try? FileManager.default.removeItem(at: iconsetURL)
}

func savePng(size: Int, scale: Int, to folder: URL) {
    let pixelSize = size * scale
    let imgSize = CGSize(width: pixelSize, height: pixelSize)
    let img = NSImage(size: imgSize)
    
    img.lockFocus()
    if let ctx = NSGraphicsContext.current?.cgContext {
        drawGitIcon(context: ctx, size: imgSize, isTemplate: false)
    }
    img.unlockFocus()
    
    if let tiff = img.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
        let filename = "icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"
        try? png.write(to: folder.appendingPathComponent(filename))
    }
}

func generateMenuBarIcon() {
    let size = CGSize(width: 22, height: 22) // Standard menu bar icon size
    let pdfData = NSMutableData()
    var mediaBox = CGRect(origin: .zero, size: size)
    
    if let consumer = CGDataConsumer(data: pdfData as CFMutableData),
       let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) {
        
        context.beginPage(mediaBox: &mediaBox)
        drawGitIcon(context: context, size: size, isTemplate: true)
        context.endPage()
        context.closePDF()
    }
    
    let dest = URL(fileURLWithPath: "Sources/Resources/MenuBarIcon.pdf")
    try? pdfData.write(to: dest, options: .atomic)
}

// Ensure Resources dir exists
try? FileManager.default.createDirectory(atPath: "Sources/Resources", withIntermediateDirectories: true)

generateAppIcon()
generateMenuBarIcon()
print("Icons generated successfully.")
