import AppKit
import Foundation

// Original procedural UI alpha masks. CoreGraphics renders the glow explicitly:
// SVG filter support in NSImage varies, so it is not used for these assets.
let destination = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Recolte/Media")
let space = CGColorSpaceCreateDeviceRGB()
let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
func render(_ name: String, _ draw: (CGContext) -> Void) throws {
    let width = 512, height = 512
    var rgba = [UInt8](repeating: 0, count: width * height * 4)
    let info = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
    let image: CGImage? = rgba.withUnsafeMutableBytes { bytes in
        guard let c = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                bytesPerRow: width * 4, space: space, bitmapInfo: info) else { return nil }
        c.setShouldAntialias(true)
        c.translateBy(x: 0, y: 512); c.scaleBy(x: 1, y: -1)
        draw(c)
        return c.makeImage()
    }
    guard let cg = image else { fatalError("Cannot render \(name)") }
    var tga = [UInt8](repeating: 0, count: 18)
    tga[2] = 2; tga[13] = 2; tga[15] = 2; tga[16] = 32; tga[17] = 0x28
    for row in 0..<height {
        for column in 0..<width {
            let i = (row * width + column) * 4, a = Int(rgba[i + 3])
            func straight(_ v: UInt8) -> UInt8 { a == 0 ? 0 : UInt8(min(255, (Int(v) * 255 + a / 2) / a)) }
            tga += [straight(rgba[i + 2]), straight(rgba[i + 1]), straight(rgba[i]), UInt8(a)]
        }
    }
    try Data(tga).write(to: destination.appendingPathComponent(name + ".tga"))
    if let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) {
        try png.write(to: URL(fileURLWithPath: "/tmp/recolte-" + name + ".png"))
    }
    print(name + ".tga · 512 × 512 · straight alpha")
}
func glow(_ c: CGContext, path: CGPath, width: CGFloat, alpha: CGFloat = 1) {
    c.saveGState()
    c.setLineCap(.round); c.setLineJoin(.round)
    c.setShadow(offset: .zero, blur: 25, color: CGColor(red: 1, green: 1, blue: 1, alpha: 0.85))
    c.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: alpha))
    c.setLineWidth(width); c.addPath(path); c.strokePath()
    c.restoreGState()
}
try render("EffectHalo") { c in
    let p = CGPath(ellipseIn: CGRect(x: 47, y: 195, width: 418, height: 122), transform: nil)
    glow(c, path: p, width: 6, alpha: 1)
}
try render("EffectWisp") { c in
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 235, y: 472))
    p.addCurve(to: CGPoint(x: 270, y: 241), control1: CGPoint(x: 130, y: 378), control2: CGPoint(x: 356, y: 341))
    p.addCurve(to: CGPoint(x: 287, y: 38), control1: CGPoint(x: 190, y: 151), control2: CGPoint(x: 312, y: 123))
    glow(c, path: p, width: 8, alpha: 0.35)
    c.saveGState(); c.setLineWidth(7); c.setLineCap(.round)
    c.addPath(p); c.replacePathWithStrokedPath(); c.clip()
    let colors = [CGColor(red: 1, green: 1, blue: 1, alpha: 0), white,
                  CGColor(red: 1, green: 1, blue: 1, alpha: 0)] as CFArray
    let g = CGGradient(colorsSpace: space, colors: colors, locations: [0, 0.50, 1])!
    c.drawLinearGradient(g, start: CGPoint(x: 256, y: 38), end: CGPoint(x: 256, y: 472), options: [])
    c.restoreGState()
}
try render("EffectMote") { c in
    let colors = [white, CGColor(red: 1, green: 1, blue: 1, alpha: 0.65),
                  CGColor(red: 1, green: 1, blue: 1, alpha: 0)] as CFArray
    let g = CGGradient(colorsSpace: space, colors: colors, locations: [0, 0.12, 1])!
    c.drawRadialGradient(g, startCenter: CGPoint(x: 256, y: 256), startRadius: 0,
                        endCenter: CGPoint(x: 256, y: 256), endRadius: 224, options: [])
    let p = CGMutablePath()
    let points: [(CGFloat,CGFloat)] = [(256,130),(273,239),(382,256),(273,273),(256,382),(239,273),(130,256),(239,239)]
    p.move(to: CGPoint(x: points[0].0, y: points[0].1))
    for q in points.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }; p.closeSubpath()
    c.setFillColor(white); c.addPath(p); c.fillPath()
}
for i in 1...3 {
    try render("EffectRune\(i)") { c in
        let p = CGMutablePath()
        if i == 1 {
            p.move(to: CGPoint(x: 350, y: 166))
            p.addCurve(to: CGPoint(x: 249, y: 350), control1: CGPoint(x: 211, y: 71), control2: CGPoint(x: 91, y: 291))
            p.addCurve(to: CGPoint(x: 273, y: 252), control1: CGPoint(x: 341, y: 383), control2: CGPoint(x: 379, y: 245))
            p.addLine(to: CGPoint(x: 291, y: 303)); p.move(to: CGPoint(x: 138, y: 379)); p.addLine(to: CGPoint(x: 372, y: 133))
        } else {
            let strokes: [[CGPoint]] = i == 2 ?
                [[CGPoint(x:155,y:344),CGPoint(x:256,y:128),CGPoint(x:357,y:344)],
                 [CGPoint(x:204,y:253),CGPoint(x:308,y:253)], [CGPoint(x:169,y:388),CGPoint(x:343,y:388)]] :
                [[CGPoint(x:341,y:136),CGPoint(x:170,y:244),CGPoint(x:341,y:351)],
                 [CGPoint(x:170,y:136),CGPoint(x:170,y:351)], [CGPoint(x:170,y:244),CGPoint(x:298,y:244)]]
            for stroke in strokes { p.move(to: stroke[0]); for q in stroke.dropFirst() { p.addLine(to: q) } }
        }
        glow(c, path: p, width: 24)
    }
}
try render("EffectBloom") { c in
    let colors = [0.0, 0.0, 0.10, 0.68, 0.18, 0.0].map { CGColor(red: 1, green: 1, blue: 1, alpha: $0) } as CFArray
    let g = CGGradient(colorsSpace: space, colors: colors, locations: [0, 0.22, 0.38, 0.55, 0.76, 1])!
    c.drawRadialGradient(g, startCenter: CGPoint(x:256,y:256), startRadius: 0,
                        endCenter: CGPoint(x:256,y:256), endRadius: 236, options: [])
}
try render("EffectCorona") { c in
    glow(c, path: CGPath(ellipseIn: CGRect(x:72,y:72,width:368,height:368), transform:nil), width:6)
    glow(c, path: CGPath(ellipseIn: CGRect(x:90,y:90,width:332,height:332), transform:nil), width:2.5, alpha:0.65)
    for i in 0..<8 {
        let angle=CGFloat(i)*CGFloat.pi/4
        let p=CGMutablePath()
        p.move(to:CGPoint(x:256+cos(angle)*198,y:256+sin(angle)*198))
        p.addLine(to:CGPoint(x:256+cos(angle)*(i%2==0 ? 231:216),y:256+sin(angle)*(i%2==0 ? 231:216)))
        glow(c,path:p,width:2.5,alpha:0.7)
    }
}
try render("EffectSeal") { c in
    for radius: CGFloat in [210,185] {
        glow(c,path:CGPath(ellipseIn:CGRect(x:256-radius,y:256-radius,width:radius*2,height:radius*2),transform:nil),width:3.5)
    }
    for offset in 0...1 {
        let p=CGMutablePath()
        for i in 0...3 {
            let a=CGFloat(i*2+offset)*CGFloat.pi/3-CGFloat.pi/2
            let q=CGPoint(x:256+cos(a)*169,y:256+sin(a)*169)
            if i==0 { p.move(to:q) } else { p.addLine(to:q) }
        }
        glow(c,path:p,width:5)
    }
    for i in 0..<6 {
        let a=CGFloat(i)*CGFloat.pi/3
        let q=CGPoint(x:256+cos(a)*198,y:256+sin(a)*198)
        glow(c,path:CGPath(ellipseIn:CGRect(x:q.x-6,y:q.y-6,width:12,height:12),transform:nil),width:3)
    }
    c.setBlendMode(.clear); c.fillEllipse(in:CGRect(x:168,y:168,width:176,height:176)); c.setBlendMode(.normal)
}
try render("EffectBeam") { c in
    let center=CGPoint(x:256,y:256)
    let colors=[CGColor(red:1,green:1,blue:1,alpha:0.9),CGColor(red:1,green:1,blue:1,alpha:0.26),CGColor(red:1,green:1,blue:1,alpha:0)] as CFArray
    let g=CGGradient(colorsSpace:space,colors:colors,locations:[0,0.28,1])!
    c.saveGState(); c.translateBy(x:center.x,y:center.y); c.scaleBy(x:84,y:236)
    c.drawRadialGradient(g,startCenter:.zero,startRadius:0,endCenter:.zero,endRadius:1,options:[]); c.restoreGState()
    c.saveGState(); c.clip(to:CGRect(x:249,y:34,width:14,height:444))
    let lineColors=[0.0,1.0,0.90,0.0].map { CGColor(red:1,green:1,blue:1,alpha:$0) } as CFArray
    let line=CGGradient(colorsSpace:space,colors:lineColors,locations:[0,0.18,0.8,1])!
    c.drawLinearGradient(line,start:CGPoint(x:256,y:34),end:CGPoint(x:256,y:478),options:[]); c.restoreGState()
}
try render("EffectDiamond") { c in
    for inset: CGFloat in [0,69] {
        let p=CGMutablePath()
        p.move(to:CGPoint(x:256,y:45+inset)); p.addLine(to:CGPoint(x:393-inset*0.6,y:256))
        p.addLine(to:CGPoint(x:256,y:467-inset)); p.addLine(to:CGPoint(x:119+inset*0.6,y:256)); p.closeSubpath()
        glow(c,path:p,width:inset==0 ? 10:5,alpha:inset==0 ? 1:0.75)
    }
    let core=CGMutablePath()
    core.move(to:CGPoint(x:256,y:151)); core.addLine(to:CGPoint(x:318,y:256))
    core.addLine(to:CGPoint(x:256,y:361)); core.addLine(to:CGPoint(x:194,y:256)); core.closeSubpath()
    c.setShadow(offset:.zero,blur:28,color:CGColor(red:1,green:1,blue:1,alpha:0.8))
    c.setFillColor(CGColor(red:1,green:1,blue:1,alpha:0.95)); c.addPath(core); c.fillPath()
}
try render("EffectVortex") { c in
    for arm in 0..<3 {
        let p=CGMutablePath()
        for i in 0...160 {
            let t=CGFloat(i)/160
            let angle=t*CGFloat.pi*2.7+CGFloat(arm)*CGFloat.pi*2/3
            let radius=65+t*145
            let q=CGPoint(x:256+cos(angle)*radius,y:256+sin(angle)*radius)
            if i==0 { p.move(to:q) } else { p.addLine(to:q) }
        }
        glow(c,path:p,width:5.5)
    }
}
