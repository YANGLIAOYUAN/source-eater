import SwiftUI

enum AppTheme {
    static let red = Color(red: 0.894, green: 0.000, blue: 0.169)
    static let orange = Color(red: 0.941, green: 0.373, blue: 0.125)
    static let herbs = Color(red: 0.180, green: 0.388, blue: 0.239)
    static let ink = Color(red: 0.125, green: 0.129, blue: 0.141)
    static let night = Color(red: 0.047, green: 0.051, blue: 0.059)
    static let background = Color(red: 0.976, green: 0.969, blue: 0.953)
    static let surface = Color(red: 1.000, green: 0.996, blue: 0.988)
    static let raisedSurface = Color(red: 1.000, green: 0.985, blue: 0.957)
    static let secondaryInk = Color(red: 0.365, green: 0.365, blue: 0.380)
    static let accent = red
    static let accentDeep = Color(red: 0.690, green: 0.020, blue: 0.090)
    static let accentSoft = Color(red: 1.000, green: 0.890, blue: 0.865)
    static let orangeSoft = Color(red: 1.000, green: 0.920, blue: 0.820)
    static let green = herbs
    static let greenSoft = Color(red: 0.870, green: 0.930, blue: 0.875)
    static let gold = orange
    static let line = Color.black.opacity(0.09)
    static let strongLine = ink.opacity(0.16)

    static let avatarPalette: [Color] = [
        red,
        herbs,
        orange,
        Color(red: 0.220, green: 0.290, blue: 0.450)
    ]

    static func categoryGradient(_ category: RecipeCategory) -> [Color] {
        switch category {
        case .meat:
            [accentDeep, red, orange]
        case .vegetable:
            [herbs, Color(red: 0.310, green: 0.550, blue: 0.345), Color(red: 0.650, green: 0.760, blue: 0.430)]
        case .soup:
            [Color(red: 0.180, green: 0.355, blue: 0.410), Color(red: 0.340, green: 0.570, blue: 0.585), Color(red: 0.660, green: 0.780, blue: 0.685)]
        case .staple:
            [Color(red: 0.420, green: 0.230, blue: 0.090), Color(red: 0.720, green: 0.440, blue: 0.160), orange]
        case .breakfast:
            [orange, Color(red: 0.970, green: 0.590, blue: 0.170), Color(red: 0.985, green: 0.800, blue: 0.410)]
        case .dessert:
            [Color(red: 0.530, green: 0.120, blue: 0.250), Color(red: 0.850, green: 0.310, blue: 0.420), Color(red: 0.980, green: 0.610, blue: 0.570)]
        case .homeCooking, .other:
            [ink, Color(red: 0.310, green: 0.270, blue: 0.245), red.opacity(0.85)]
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
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(AppTheme.line, lineWidth: 1)
            }
            .shadow(color: AppTheme.ink.opacity(0.08), radius: 18, x: 0, y: 10)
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
    var highlight: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [color, highlight ?? color],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .opacity(configuration.isPressed ? 0.78 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
            .shadow(color: color.opacity(0.20), radius: 12, y: 7)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

struct AppStripeBar: View {
    var height: CGFloat = 4

    var body: some View {
        HStack(spacing: 0) {
            AppTheme.red
            AppTheme.orange
            AppTheme.herbs
        }
        .frame(height: height)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }
}
