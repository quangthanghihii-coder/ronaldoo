import SwiftUI

// Motion is optional and follows the device accessibility setting.
struct RevealEffect: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("effectsEnabled") private var effectsEnabled = true
    @State private var appeared = false
    func body(content: Content) -> some View {
        content
            .opacity(!effectsEnabled || reduceMotion || appeared ? 1 : 0)
            .offset(y: !effectsEnabled || reduceMotion || appeared ? 0 : 14)
            .onAppear {
                guard effectsEnabled && !reduceMotion else { appeared = true; return }
                withAnimation(.easeOut(duration: 0.6)) { appeared = true }
            }
    }
}

struct StadiumEffects: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("effectsEnabled") private var effectsEnabled = true
    @Environment(\.scenePhase) private var scenePhase
    var body: some View {
        if effectsEnabled && !reduceMotion && scenePhase == .active {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { context in
                StadiumCanvas(time: context.date.timeIntervalSinceReferenceDate)
            }
        } else {
            StadiumCanvas(time: 0)
        }
    }
}

private struct StadiumCanvas: View {
    let time: Double
    var body: some View {
        Canvas { context, size in
            let t = time.truncatingRemainder(dividingBy: 10_000)
            // Gold spotlights move slowly behind the hero title.
            for index in 0..<3 {
                let phase = t * 0.3 + Double(index) * 2.1
                let x = size.width * (0.28 + 0.3 * sin(phase))
                let center = CGPoint(x: x, y: -size.height * 0.1)
                let radius = size.width * 0.65
                let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .radialGradient(Gradient(colors: [Color(red: 0.93, green: 0.68, blue: 0.25).opacity(0.12), .clear]), center: center, startRadius: 0, endRadius: radius))
            }
            // Deterministic sparkles avoid random jumps as the canvas redraws.
            for index in 0..<22 {
                let seed = Double(index)
                let x = size.width * ((seed * 0.6180339).truncatingRemainder(dividingBy: 1))
                let baseY = (seed * 0.4142136).truncatingRemainder(dividingBy: 1)
                let y = size.height * (baseY + t * (0.012 + seed.truncatingRemainder(dividingBy: 3) * 0.003)).truncatingRemainder(dividingBy: 1)
                let pulse = 0.25 + 0.5 * (sin(t * 1.5 + seed) + 1) / 2
                let diameter = index % 5 == 0 ? 3.0 : 1.5
                let point = CGRect(x: x, y: y, width: diameter, height: diameter)
                context.fill(Path(ellipseIn: point), with: .color(.yellow.opacity(pulse)))
            }
            let sweep = (sin(t * 0.28) + 1) / 2
            let start = CGPoint(x: size.width * sweep - 100, y: 0)
            let end = CGPoint(x: size.width * sweep + 100, y: size.height)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [.clear, .white.opacity(0.035), .clear]), startPoint: start, endPoint: end))
        }
    }
}
