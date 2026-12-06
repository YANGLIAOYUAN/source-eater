import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.97, green: 0.95, blue: 0.91)
    static let surface = Color(red: 1.00, green: 0.99, blue: 0.97)
    static let ink = Color(red: 0.18, green: 0.16, blue: 0.14)
    static let secondaryInk = Color(red: 0.43, green: 0.39, blue: 0.35)
    static let accent = Color(red: 0.78, green: 0.28, blue: 0.18)
    static let accentSoft = Color(red: 0.96, green: 0.85, blue: 0.78)
    static let green = Color(red: 0.28, green: 0.43, blue: 0.28)
    static let greenSoft = Color(red: 0.85, green: 0.90, blue: 0.80)
    static let gold = Color(red: 0.82, green: 0.60, blue: 0.20)
    static let line = Color.black.opacity(0.07)

    static let avatarPalette: [Color] = [
        Color(red: 0.91, green: 0.58, blue: 0.43),
        Color(red: 0.55, green: 0.67, blue: 0.48),
        Color(red: 0.86, green: 0.70, blue: 0.33),
        Color(red: 0.54, green: 0.62, blue: 0.74)
    ]

    static func categoryGradient(_ category: RecipeCategory) -> [Color] {
        switch category {
        case .meat:
            [Color(red: 0.77, green: 0.31, blue: 0.18), Color(red: 0.94, green: 0.61, blue: 0.32)]
        case .vegetable:
            [Color(red: 0.28, green: 0.49, blue: 0.30), Color(red: 0.60, green: 0.73, blue: 0.43)]
        case .soup:
            [Color(red: 0.42, green: 0.59, blue: 0.66), Color(red: 0.72, green: 0.81, blue: 0.72)]
        case .staple:
            [Color(red: 0.64, green: 0.45, blue: 0.22), Color(red: 0.91, green: 0.72, blue: 0.38)]
        case .breakfast:
            [Color(red: 0.84, green: 0.47, blue: 0.22), Color(red: 0.95, green: 0.76, blue: 0.40)]
        case .dessert:
            [Color(red: 0.73, green: 0.38, blue: 0.47), Color(red: 0.93, green: 0.63, blue: 0.65)]
        case .homeCooking, .other:
            [Color(red: 0.62, green: 0.34, blue: 0.25), Color(red: 0.88, green: 0.62, blue: 0.42)]
        }
    }

    static func avatarColor(_ index: Int) -> Color {
        avatarPalette[index % avatarPalette.count]
    }
}

struct CardSurface: ViewModifier {
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.line, lineWidth: 1)
            }
            .shadow(color: AppTheme.ink.opacity(0.05), radius: 16, x: 0, y: 8)
    }
}

extension View {
    func cardSurface(padding: CGFloat = 18) -> some View {
        modifier(CardSurface(padding: padding))
    }

    func appScreen() -> some View {
        background(AppTheme.background.ignoresSafeArea())
    }
}

struct FilledCapsuleButtonStyle: ButtonStyle {
    var color: Color = AppTheme.accent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(color.opacity(configuration.isPressed ? 0.78 : 1))
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}
