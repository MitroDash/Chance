
import SwiftUI
import simd

struct RollArt: View {
    let mode: RollMode
    let index: Int?
    var previous: Int? = nil
    var progress = 1.0
    var wheelAngle = 0.0
    var wheelStart: Double? = nil
    var wheelLayer: WheelLayer = .all
    var widgetNeutral = false
    var language: ChanceLanguage = .ru

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            Group {
                switch mode {
                case .ball: BallArt(index: index, progress: progress, language: language)
                case .coin: CoinArt(index: index, previous: previous, progress: progress, neutral: widgetNeutral, language: language)
                case .die: DieArt(face: (index ?? 0) + 1,
                                  previous: ((previous ?? index) ?? 0) + 1, progress: progress,
                                  neutral: widgetNeutral)
                case .roulette: WheelArt(angle: wheelAngle, start: wheelStart ?? wheelAngle, progress: progress, layer: wheelLayer, language: language)
                }
            }
            .frame(width: 200, height: 200)
            .scaleEffect(size / 200)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityHidden(true)
    }
}

private struct Triangle: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.midX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
            p.closeSubpath()
        }
    }
}

private struct BallFace: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: r.width * x, y: r.height * y)
            }
            p.move(to: at(0.13, 0.04))
            p.addLine(to: at(0.87, 0.04))
            p.addQuadCurve(to: at(0.96, 0.22), control: at(1.00, 0.04))
            p.addLine(to: at(0.62, 0.90))
            p.addQuadCurve(to: at(0.38, 0.90), control: at(0.50, 1.08))
            p.addLine(to: at(0.04, 0.22))
            p.addQuadCurve(to: at(0.13, 0.04), control: at(0.00, 0.04))
            p.closeSubpath()
        }
    }
}

private struct BallArt: View, Animatable {
    let index: Int?
    var progress: Double
    let language: ChanceLanguage
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let reveal = index == nil ? 1 : min(1, max(0, (progress - 0.48) / 0.46))
        let wave = sin(progress * .pi * 12) * (1 - progress)
        ZStack {
            Ellipse().fill(Color.black.opacity(0.42))
                .frame(width: 156, height: 20).blur(radius: 7).offset(y: 84)
            shell
            window(reveal: reveal, wave: wave)
        }
        .padding(10)
        .rotationEffect(.degrees(wave * 15))
        .offset(x: wave * 9)
    }

    private var shell: some View {
        ZStack {
            Circle().fill(RadialGradient(
                colors: [Color(white: 0.37), Color(white: 0.15), Color(white: 0.025), .black],
                center: UnitPoint(x: 0.68, y: 0.24), startRadius: 4, endRadius: 139))
            Circle().strokeBorder(Color(red: 0.15, green: 0.17, blue: 0.27), lineWidth: 1.6)
            Circle().trim(from: 0.25, to: 0.51)
                .stroke(.linearGradient(colors: [.clear, .white.opacity(0.88), .clear],
                                        startPoint: .bottomTrailing, endPoint: .topLeading),
                        style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                .padding(4)
            Circle().trim(from: 0.00, to: 0.069)
                .stroke(.white.opacity(0.88), lineWidth: 13)
                .rotationEffect(.degrees(-58)).padding(15)
            Circle().trim(from: 0.00, to: 0.041)
                .stroke(.white.opacity(0.80), lineWidth: 11)
                .rotationEffect(.degrees(-80)).padding(17)
        }
    }

    private func window(reveal: Double, wave: Double) -> some View {
        ZStack {
            Circle().fill(.linearGradient(
                colors: [Color(white: 0.74), .black, Color(white: 0.47)],
                startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().fill(RadialGradient(
                colors: [Color(red: 0.13, green: 0.25, blue: 0.50), Color(white: 0.015)],
                center: .center, startRadius: 2, endRadius: 57)).padding(2)
            ZStack {
                BallFace().fill(.linearGradient(
                    colors: [Color(red: 0.25, green: 0.40, blue: 0.78),
                             Color(red: 0.08, green: 0.16, blue: 0.39)],
                    startPoint: .top, endPoint: .bottom))
                BallFace().stroke(Color(red: 0.42, green: 0.57, blue: 0.92).opacity(0.62), lineWidth: 1)
                if let index {
                    Text(RollMode.ball.outcomes(in: language)[index])
                        .font(.system(size: 11, weight: .bold))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.66)
                        .frame(width: 66, height: 36)
                        .offset(y: -9)
                        .shadow(color: .black.opacity(0.8), radius: 1, y: 1)
                } else {
                    Text("8").font(.system(size: 30, weight: .bold, design: .rounded))
                        .offset(y: -7)
                }
            }
            .foregroundStyle(.white)
            .frame(width: 94, height: 83)
            .rotationEffect(.degrees((1 - reveal) * 105 + wave * 16))
            .scaleEffect(0.57 + reveal * 0.43)
            .offset(x: wave * 15, y: 26 * (1 - reveal) + 3)
            .opacity(0.24 + reveal * 0.76)
            Circle().strokeBorder(.white.opacity(0.48), lineWidth: 0.8).padding(1)
        }
        .frame(width: 108, height: 108)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.75), radius: 3, y: 2)
    }
}

private struct CoinArt: View, Animatable {
    let index: Int?
    let previous: Int?
    var progress: Double
    let neutral: Bool
    let language: ChanceLanguage
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let start = Double(previous ?? index ?? 0) * .pi
        let end = Double(index ?? 0) * .pi
        let spin = start + (6 * Double.pi + end - start) * progress
        let face = progress == 1 ? (index ?? 0) : (cos(spin) >= 0 ? 0 : 1)
        let breadth = max(0.055, abs(cos(spin)))
        let cream = Color(red: 1, green: 0.95, blue: 0.66)
        let gold = Color(red: 0.96, green: 0.74, blue: 0.29)
        let amber = Color(red: 0.68, green: 0.43, blue: 0.12)
        let brass = Color(red: 0.35, green: 0.18, blue: 0.045)
        ZStack {
            Ellipse().fill(brass.opacity(0.38))
                .frame(width: 143, height: 16).blur(radius: 7).offset(x: 4, y: 87)
            Circle().fill(.linearGradient(colors: [brass, gold, brass],
                                          startPoint: .top, endPoint: .bottom))
                .overlay {
                    Circle().strokeBorder(brass.opacity(0.65),
                                          style: StrokeStyle(lineWidth: 5, dash: [1, 1.5]))
                }
                .offset(x: 4, y: 4)
            Circle().fill(AngularGradient(
                colors: [cream, amber, gold, cream, amber, gold, cream],
                center: .center, startAngle: .degrees(-42), endAngle: .degrees(318)))
            Circle().strokeBorder(.linearGradient(
                colors: [cream, gold, brass, amber], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 2)
            Circle().fill(AngularGradient(stops: [
                .init(color: gold, location: 0), .init(color: cream, location: 0.17),
                .init(color: amber, location: 0.33), .init(color: gold, location: 0.51),
                .init(color: cream, location: 0.63), .init(color: amber, location: 0.78),
                .init(color: gold, location: 1)
            ], center: .center, startAngle: .degrees(-9), endAngle: .degrees(351)))
                .overlay {
                    Circle().strokeBorder(.linearGradient(
                        colors: [brass.opacity(0.78), .clear, cream.opacity(0.9)],
                        startPoint: .top, endPoint: .bottom), lineWidth: 2)
                }
                .padding(9)
            Circle().strokeBorder(brass.opacity(0.5),
                                  style: StrokeStyle(lineWidth: 1, dash: [0.65, 2.7]))
                .padding(13)
            wreath(cream: cream, gold: gold, brass: brass)
            VStack(spacing: 2) {
                Text(RollMode.coin.outcomes(in: language)[face].uppercased())
                    .tracking(2.4)
                    .font(.system(size: 12, weight: .black, design: .serif))
                ZStack {
                    relief(face).foregroundStyle(brass.opacity(0.94)).offset(x: 1.2, y: 2.3)
                    relief(face).foregroundStyle(.linearGradient(
                        colors: [cream, gold, amber, cream.opacity(0.87)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                .frame(height: 86)
                .scaleEffect(0.82)
                Text("CHANCE").tracking(2.8)
                    .font(.system(size: 10, weight: .black, design: .serif))
            }
            .foregroundStyle(brass)
            .shadow(color: cream.opacity(0.93), radius: 0.35, x: 0, y: -0.65)
            .opacity(neutral ? 0 : 1)
        }
        .frame(width: 170, height: 170)
        .scaleEffect(x: breadth, y: 1)
        .rotationEffect(.degrees(-sin(progress * .pi) * 14))
        .offset(y: -sin(progress * .pi) * 12)
    }

    private func wreath(cream: Color, gold: Color, brass: Color) -> some View {
        Canvas { ctx, _ in
            for side in [-1.0, 1.0] {
                func point(_ radius: Double, _ angle: Double) -> CGPoint {
                    CGPoint(x: 85 + side * radius * cos(angle), y: 85 + radius * sin(angle))
                }
                let stem = Path { p in
                    p.move(to: point(56, -0.88))
                    for n in 1...24 { p.addLine(to: point(56, -0.88 + 1.76 * Double(n) / 24)) }
                }
                ctx.stroke(stem.offsetBy(dx: 0.6, dy: 0.75), with: .color(brass), lineWidth: 1.6)
                ctx.stroke(stem, with: .color(gold), lineWidth: 1.45)
                for i in 0..<8 {
                    let angle = -0.72 + 0.19 * Double(i)
                    for outer in [true, false] {
                        let root = point(56, angle)
                        let tip = point(outer ? 69 : 46, angle - (outer ? 0.24 : 0.21))
                        let control = point(outer ? 67 : 48, angle + 0.02)
                        let back = point(outer ? 58 : 55, angle - 0.23)
                        let leaf = Path { p in
                            p.move(to: root)
                            p.addQuadCurve(to: tip, control: control)
                            p.addQuadCurve(to: root, control: back)
                            p.closeSubpath()
                        }
                        ctx.fill(leaf.offsetBy(dx: 0.7, dy: 1.0), with: .color(brass.opacity(0.85)))
                        ctx.fill(leaf, with: .linearGradient(
                            Gradient(colors: [cream, gold, brass]),
                            startPoint: CGPoint(x: tip.x, y: tip.y - 2), endPoint: root))
                    }
                }
            }
        }
    }

    @ViewBuilder private func relief(_ face: Int) -> some View {
        if face == 0 {
            Canvas { ctx, size in
                let l = size.width / 2 - 46
                let t = size.height / 2 - 38
                func point(_ x: Double, _ y: Double) -> CGPoint { .init(x: l + x, y: t + y) }
                var bird = Path()
                bird.move(to: point(45, 27))
                for (x,y) in [(37.0,29.0),(25,24),(0,4),(7,28),(17,40),(10,38),
                              (24,51),(37,55),(27,67),(39,65),(45,74),(53,66),(65,68),
                              (54,55),(67,51),(81,38),(74,40),(85,27),(92,4),
                              (67,24),(57,29),(53,20),(58,18),(51,16),(47,21)] {
                    bird.addLine(to: point(x,y))
                }
                bird.closeSubpath()
                ctx.fill(bird, with: .foreground)
                for mirror in [false, true] {
                    for i in 0..<4 {
                        let x = 11.0 + Double(i) * 6
                        let d = Double(i) * 2
                        let a = mirror ? 92 - x : x
                        let b = mirror ? 66 - d : 26 + d
                        let feather = Path { p in
                            p.move(to: point(a, 21 + d))
                            p.addQuadCurve(to: point(b, 37 + d), control: point(a, 32 + d))
                        }
                        ctx.stroke(feather, with: .color(.black.opacity(0.33)), lineWidth: 0.8)
                    }
                }
            }.frame(width: 92, height: 86)
        } else {
            Text("✦").font(.system(size: 78, weight: .black, design: .serif))
        }
    }
}

private struct DieArt: View, Animatable {
    let face: Int
    let previous: Int
    var progress: Double
    let neutral: Bool
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
    typealias V = SIMD3<Double>

    // Right-handed local axes; opposite faces add to seven.
    static let faces: [(Int, V, V, V)] = [
        (1, V(0,0,1), V(1,0,0), V(0,1,0)),
        (6, V(0,0,-1), V(-1,0,0), V(0,1,0)),
        (2, V(1,0,0), V(0,0,-1), V(0,1,0)),
        (5, V(-1,0,0), V(0,0,1), V(0,1,0)),
        (3, V(0,1,0), V(1,0,0), V(0,0,-1)),
        (4, V(0,-1,0), V(1,0,0), V(0,0,1))
    ]

    func pose(_ number: Int) -> simd_quatd {
        let forward = V(0,0,1)
        let normal = Self.faces.first { $0.0 == number }!.1
        return normal.z == -1
            ? simd_quatd(angle: .pi, axis: V(0,1,0))
            : simd_quatd(from: normal, to: forward)
    }

    var body: some View {
        Canvas { ctx, _ in
            let base = simd_quatd(angle: 0.50, axis: V(1,0,0))
                * simd_quatd(angle: -0.50, axis: V(0,1,0))
                * simd_quatd(angle: 0.09, axis: V(0,0,1))
            let spin = simd_quatd(angle: progress * .pi * 4,
                                  axis: simd_normalize(V(1,0.75,0.33)))
            let q = base * spin * simd_slerp(pose(previous), pose(face), progress)
            let lift = sin(.pi * progress) * 18
            func project(_ v: V) -> CGPoint {
                let p = q.act(v)
                let s = 267 / (5.75 - p.z)
                return CGPoint(x: 100 + p.x * s, y: 97 - p.y * s - lift)
            }
            ctx.drawLayer { layer in
                layer.addFilter(.blur(radius: 8))
                layer.fill(Path(ellipseIn: CGRect(x: 43, y: 159, width: 126, height: 22)),
                           with: .color(.black.opacity(0.31 - lift / 100)))
            }
            let lightDirection = simd_normalize(V(-0.44, 0.72, 0.58))
            let halfway = simd_normalize(lightDirection + V(0,0,1))
            let camera = V(0,0,5.75)
            // Each patch lies on the same convex body, so the visible patches do not overlap.
            ctx.drawLayer { porcelain in
                for patch in Self.roundedSurface {
                    let center = q.act(patch.center)
                    let normal = q.act(patch.normal)
                    guard simd_dot(normal, camera - center) > 0 else { continue }
                    let points = patch.vertices.map { project($0.position) }
                    let shades = patch.vertices.map { vertex in
                        let n = q.act(vertex.normal)
                        let diffuse = max(0, simd_dot(n, lightDirection))
                        let reflected = pow(max(0, simd_dot(n, halfway)), 18)
                        let bounce = max(0, n.x) * 0.025
                        return min(1, 0.60 + 0.38 * diffuse + 0.075 * reflected + bounce)
                    }
                    let dark = shades.indices.min { shades[$0] < shades[$1] }!
                    let bright = shades.indices.max { shades[$0] < shades[$1] }!
                    let shape = Path { p in
                        p.addLines(points)
                        p.closeSubpath()
                    }
                    func glaze(_ l: Double) -> Color {
                        Color(red: l, green: min(1, l + 0.007), blue: min(1, l + 0.018))
                    }
                    let sx = points[1].x - points[0].x
                    let sy = points[1].y - points[0].y
                    let tx = points[3].x - points[0].x
                    let ty = points[3].y - points[0].y
                    let determinant = sx * ty - sy * tx
                    let range = shades[bright] - shades[dark]
                    let shading: GraphicsContext.Shading
                    if range > 0.002, abs(determinant) > 0.05 {
                        let ds = shades[1] - shades[0], dt = shades[3] - shades[0]
                        let gx = (ds * ty - dt * sy) / determinant
                        let gy = (sx * dt - tx * ds) / determinant
                        let square = gx * gx + gy * gy
                        if square > 0.000_000_001 {
                            let start = points[dark]
                            let end = CGPoint(x: start.x + gx * range / square,
                                              y: start.y + gy * range / square)
                            shading = .linearGradient(Gradient(colors: [glaze(shades[dark]), glaze(shades[bright])]),
                                                      startPoint: start, endPoint: end)
                        } else {
                            shading = .color(glaze(shades.reduce(0, +) / 4))
                        }
                    } else {
                        shading = .color(glaze(shades.reduce(0, +) / 4))
                    }
                    porcelain.fill(shape, with: shading)
                    porcelain.stroke(shape, with: shading, lineWidth: 0.40)
                }
            }

            let visible = Self.faces.filter { q.act($0.1).z * 5.75 > 1 }
            for (number, n, u, v) in visible {
                for (x,y) in neutral ? [] : RollMode.diePips(number) {
                    let dot = n + Double(x) * 0.39 * u + Double(y) * 0.39 * v
                    let pip = faceCircle(at: dot, radius: 0.135, u: u, v: v, project: project)
                    ctx.fill(pip, with: .linearGradient(
                        Gradient(colors: [.black, Color(white: 0.17)]),
                        startPoint: project(dot + 0.15 * v), endPoint: project(dot - 0.15 * v)))
                    ctx.stroke(pip, with: .linearGradient(
                        Gradient(colors: [.black, .white.opacity(0.66)]),
                        startPoint: project(dot + 0.15 * v), endPoint: project(dot - 0.15 * v)),
                        lineWidth: 0.85)
                    let glint = faceCircle(at: dot - 0.052 * u + 0.056 * v,
                                           radius: 0.030, u: u, v: v, project: project)
                    ctx.fill(glint, with: .color(.white.opacity(0.69)))
                }
            }
        }
    }

    private func faceCircle(at center: V, radius: Double, u: V, v: V,
                            project: (V) -> CGPoint) -> Path {
        Path { p in
            for k in 0..<24 {
                let a = Double(k) * .pi / 12
                let point = project(center + radius * cos(a) * u + radius * sin(a) * v)
                if k == 0 { p.move(to: point) } else { p.addLine(to: point) }
            }
            p.closeSubpath()
        }
    }

    private struct Vertex {
        let position: V
        let normal: V
    }

    private struct Patch {
        let vertices: [Vertex]
        let center: V
        let normal: V
    }

    // A narrow bevel protects the straight edges; a spherical cut rounds only their ends.
    private static let roundedSurface: [Patch] = {
        let bevel = 0.055
        let cornerRadius = 1.53
        let blend = 0.10
        let positive: [Double] = [0.25, 0.48, 0.59, 0.71, 0.80, 0.88, 0.94, 0.975, 1]
        let grid = positive.reversed().map { -$0 } + positive
        func field(_ p: V) -> Double {
            let d = V(abs(p.x), abs(p.y), abs(p.z)) - V(repeating: 1 - bevel)
            let outside = V(max(d.x, 0), max(d.y, 0), max(d.z, 0))
            let box = simd_length(outside) + min(max(d.x, max(d.y, d.z)), 0) - bevel
            let ball = simd_length(p) - cornerRadius
            let join = max(0, blend - abs(box - ball)) / blend
            return max(box, ball) + blend * 0.25 * join * join
        }
        var patches: [Patch] = []
        let dx = V(0.0002, 0, 0), dy = V(0, 0.0002, 0), dz = V(0, 0, 0.0002)
        for (_, n, u, v) in faces {
            func vertex(_ x: Double, _ y: Double) -> Vertex {
                let ray = n + x * u + y * v
                var low = 0.8, high = 1.001
                for _ in 0..<19 {
                    let mid = (low + high) / 2
                    if field(ray * mid) > 0 { high = mid } else { low = mid }
                }
                let point = ray * ((low + high) / 2)
                let normal = simd_normalize(V(field(point + dx) - field(point - dx),
                                              field(point + dy) - field(point - dy),
                                              field(point + dz) - field(point - dz)))
                return Vertex(position: point, normal: normal)
            }
            let vertices = grid.map { x in grid.map { y in vertex(x, y) } }
            for x in 0..<(grid.count - 1) {
                for y in 0..<(grid.count - 1) {
                    let corners = [vertices[x][y], vertices[x+1][y],
                                   vertices[x+1][y+1], vertices[x][y+1]]
                    let middle = vertex((grid[x] + grid[x+1]) / 2, (grid[y] + grid[y+1]) / 2)
                    patches.append(Patch(vertices: corners, center: middle.position, normal: middle.normal))
                }
            }
        }
        return patches
    }()

}

enum WheelLayer: String, CaseIterable {
    case all, frame, rotor, pointer, lever
}

private struct WheelArt: View, Animatable {
    let angle: Double
    let start: Double
    var progress: Double
    let layer: WheelLayer
    let language: ChanceLanguage
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let brass = Color(red: 0.52, green: 0.29, blue: 0.10)
        let gold = Color(red: 0.94, green: 0.73, blue: 0.36)
        let pull = pow(max(0, sin(min(1, progress * 2.25) * .pi)), 0.65)
        ZStack {
            if layer == .all || layer == .lever {
            ZStack {
                Capsule().fill(.linearGradient(colors: [brass, gold, brass],
                                               startPoint: .leading, endPoint: .trailing))
                    .frame(width: 8, height: 54).offset(y: -24)
                Circle().fill(.radialGradient(colors: [.orange, .red, .black],
                                              center: .topLeading, startRadius: 1, endRadius: 19))
                    .frame(width: 18, height: 18).offset(y: -51)
            }
            .rotationEffect(.degrees(15 + 132 * pull))
            .offset(x: 70, y: 28)
            }

            ZStack {
                if layer == .all || layer == .frame {
                Circle().fill(.linearGradient(colors: [gold, brass, gold, .black],
                                              startPoint: .topLeading, endPoint: .bottomTrailing))
                Circle().strokeBorder(brass, style: StrokeStyle(lineWidth: 3, dash: [2, 6]))
                    .padding(4)
                }
                if layer == .all || layer == .rotor {
                Canvas { ctx, size in
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    let r = size.width / 2 - 1
                    for i in 0..<8 {
                        let mid = Double(i) * 45 - 90
                        let wedge = Path { p in
                            p.move(to: c)
                            p.addArc(center: c, radius: r, startAngle: .degrees(mid - 22.5),
                                     endAngle: .degrees(mid + 22.5), clockwise: false)
                            p.closeSubpath()
                        }
                        ctx.fill(wedge, with: .linearGradient(
                            Gradient(colors: i % 2 == 0
                                ? [Color(red: 0.20, green: 0.44, blue: 0.32), .black]
                                : [Color(red: 0.63, green: 0.16, blue: 0.13), .black]),
                            startPoint: .zero, endPoint: .init(x: size.width, y: size.height)))
                        ctx.stroke(wedge, with: .color(gold), lineWidth: 0.95)
                        let a = mid * .pi / 180
                        var label = ctx
                        label.translateBy(x: c.x + cos(a) * r * 0.71, y: c.y + sin(a) * r * 0.71)
                        label.rotate(by: .degrees(Double(i) * 45))
                        label.draw(Text(RollMode.roulette.outcomes(in: language)[i % 2].uppercased())
                            .font(.system(size: 14, weight: .black, design: .serif))
                            .foregroundStyle(.white), at: .zero)
                    }
                }
                .padding(11)
                .rotationEffect(.degrees(RollMode.wheelPosition(from: start, to: angle, phase: progress)))
                }
                if layer == .all || layer == .pointer {
                Circle().fill(.radialGradient(colors: [.white, gold, brass],
                                             center: .topLeading, startRadius: 1, endRadius: 24))
                    .frame(width: 28, height: 28)
                    .overlay { Circle().strokeBorder(brass, lineWidth: 1).padding(3) }
                Triangle().fill(.linearGradient(colors: [gold, brass],
                                                startPoint: .leading, endPoint: .trailing))
                    .frame(width: 15, height: 19)
                    .rotationEffect(.degrees(180))
                    .offset(y: -68)
                }
            }
            .frame(width: 164, height: 164)
            .offset(x: -8, y: 5)
        }
        .frame(width: 200, height: 200)
    }
}
