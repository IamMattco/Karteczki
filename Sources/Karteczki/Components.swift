import SwiftUI

enum Theme {
    static let colors: [Color] = [Color(red: 1.0, green: 0.55, blue: 0.25),
                                  Color(red: 1.0, green: 0.25, blue: 0.45),
                                  Color(red: 0.80, green: 0.25, blue: 0.95)]
    static var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var gradientH: LinearGradient {
        LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
    }
}

/// Dark background with drifting glows (motion driven by the clock, layout untouched)
struct AnimatedBackground: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let a = (sin(t / 4) + 1) / 2
            let b = (cos(t / 5) + 1) / 2
            ZStack {
                LinearGradient(colors: [Color(red: 0.07, green: 0.05, blue: 0.16),
                                        Color(red: 0.13, green: 0.06, blue: 0.22)],
                               startPoint: .top, endPoint: .bottom)
                Circle().fill(Theme.colors[0])
                    .frame(width: 260, height: 260).blur(radius: 90).opacity(0.45)
                    .offset(x: -80 - 40 * a, y: -260 - 40 * b)
                Circle().fill(Theme.colors[2])
                    .frame(width: 240, height: 240).blur(radius: 90).opacity(0.35)
                    .offset(x: 120 + 30 * b, y: 40 - 60 * a)
                Circle().fill(Color.indigo)
                    .frame(width: 280, height: 280).blur(radius: 100).opacity(0.5)
                    .offset(x: -100 + 50 * a, y: 280 + 40 * b)
            }
        }
        .allowsHitTesting(false)
    }
}

extension View {
    func glassCard(radius: CGFloat = 18) -> some View {
        background(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.white.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [Color.white.opacity(0.25), Color.white.opacity(0.03)],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing),
                                      lineWidth: 1)
                )
        )
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct CircleIconButton: View {
    let icon: String
    var size: CGFloat = 36
    var tint: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: size, height: size)
                .background(Circle().fill(Color.white.opacity(0.1)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
    }
}

struct GradientPlusButton: View {
    var size: CGFloat = 34
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: size * 0.45, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: size, height: size)
                .background(Circle().fill(Theme.gradient))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: Theme.colors[1].opacity(0.7), radius: 10, y: 3)
        }
        .buttonStyle(PressableStyle())
    }
}

struct CheckBox: View {
    let done: Bool
    let colors: [Color]
    var size: CGFloat = 18
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                    .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .opacity(done ? 1 : 0)
                RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                    .strokeBorder(Color.white.opacity(done ? 0 : 0.45), lineWidth: 1.5)
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.55, weight: .heavy))
                    .foregroundStyle(.white)
                    .opacity(done ? 1 : 0)
                    .scaleEffect(done ? 1 : 0.4)
            }
            .frame(width: size, height: size)
            .shadow(color: colors[0].opacity(done ? 0.6 : 0), radius: 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: done)
    }
}

struct ProgressBar: View {
    let value: Double
    let colors: [Color]
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.1))
                Capsule()
                    .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(height, geo.size.width * value))
                    .opacity(value > 0 ? 1 : 0)
                    .shadow(color: colors[colors.count - 1].opacity(0.6), radius: 4)
            }
        }
        .frame(height: height)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: value)
    }
}

struct GlassSegmented<T: Hashable>: View {
    @Binding var selection: T
    let options: [T]
    let title: (T) -> String
    var icon: (T) -> String? = { _ in nil }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                HStack(spacing: 4) {
                    if let name = icon(option) { Image(systemName: name) }
                    Text(title(option)).lineLimit(1)
                }
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(selection == option ? Color.white : Color.white.opacity(0.55))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Theme.gradientH)
                        .shadow(color: Theme.colors[1].opacity(0.5), radius: 6)
                        .opacity(selection == option ? 1 : 0)
                        .scaleEffect(selection == option ? 1 : 0.85)
                )
                .contentShape(Capsule())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) { selection = option }
                }
            }
        }
        .padding(4)
        .background(Capsule().fill(Color.black.opacity(0.25)))
    }
}

struct AppBadge: View {
    let icon: String
    var body: some View {
        ZStack {
            Circle().fill(LinearGradient(colors: [Color.yellow, Theme.colors[0], Theme.colors[1]],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: 28, height: 28)
        .shadow(color: Theme.colors[0].opacity(0.6), radius: 8)
    }
}

// MARK: - Placeholder

extension View {
    /// Light placeholder for plain text fields; the system one is too dark on the dark background.
    func placeholder(_ text: String, when isEmpty: Bool) -> some View {
        overlay(alignment: .leading) {
            if isEmpty {
                Text(text)
                    .foregroundStyle(Color.white.opacity(0.6))
                    .lineLimit(1)
                    .allowsHitTesting(false)
            }
        }
    }
}
