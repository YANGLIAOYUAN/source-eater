import SwiftUI
import UIKit

struct AvatarView: View {
    let member: FamilyMember
    var size: CGFloat = 44
    var isSelected: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.avatarColor(member.colorIndex).opacity(0.30),
                            AppTheme.surface
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text(member.emoji)
                .font(.system(size: size * 0.48))

            if isSelected {
                Circle()
                    .fill(AppTheme.orange)
                    .frame(width: size * 0.19, height: size * 0.19)
                    .overlay {
                        Circle().stroke(AppTheme.surface, lineWidth: 2)
                    }
                    .offset(x: size * 0.34, y: size * 0.34)
            }
        }
        .frame(width: size, height: size)
        .overlay {
            Circle()
                .stroke(
                    isSelected ? AppTheme.accent : AppTheme.strongLine,
                    lineWidth: isSelected ? 3 : 1
                )
        }
        .accessibilityLabel(member.name)
    }
}

struct RecipeVisual: View {
    let recipe: Recipe
    var cornerRadius: CGFloat = 20
    var symbolScale: CGFloat = 0.34

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: AppTheme.categoryGradient(recipe.category),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(.white.opacity(0.12))
                    .frame(width: proxy.size.width * 0.72)
                    .offset(
                        x: proxy.size.width * 0.34,
                        y: -proxy.size.height * 0.30
                    )

                Circle()
                    .stroke(.white.opacity(0.16), lineWidth: 1)
                    .frame(width: proxy.size.width * 0.48)
                    .offset(
                        x: -proxy.size.width * 0.34,
                        y: proxy.size.height * 0.32
                    )

                if let imageData = recipe.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: recipe.category.systemImage)
                        .font(.system(size: min(proxy.size.width, proxy.size.height) * symbolScale))
                        .foregroundStyle(.white.opacity(0.82))
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                }

                StripePattern()
                    .stroke(.white.opacity(0.12), lineWidth: 7)
                    .rotationEffect(.degrees(-18))
                    .frame(width: proxy.size.width * 1.35, height: proxy.size.height)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct MealSlotBadge: View {
    let slot: MealSlot

    private var color: Color {
        switch slot {
        case .breakfast: AppTheme.gold
        case .lunch: AppTheme.accent
        case .dinner: AppTheme.green
        }
    }

    var body: some View {
        Label(slot.title, systemImage: slot.systemImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.11))
            .clipShape(Capsule())
    }
}

struct VisibilityBadge: View {
    let visibility: ContentVisibility

    private var color: Color {
        switch visibility {
        case .publicFeed: AppTheme.orange
        case .family: AppTheme.herbs
        case .privateOnly: AppTheme.ink
        }
    }

    var body: some View {
        Label(visibility.shortTitle, systemImage: visibility.systemImage)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.94))
            .clipShape(Capsule())
    }
}

struct DraftBadge: View {
    var body: some View {
        Text("草稿")
            .font(.caption2.weight(.bold))
            .foregroundStyle(AppTheme.ink)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(AppTheme.orangeSoft)
            .clipShape(Capsule())
            .overlay {
                Capsule().stroke(AppTheme.orange.opacity(0.28), lineWidth: 1)
            }
    }
}

struct SectionHeading: View {
    let title: String
    var subtitle: String?
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.ink)

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryInk)
                }
            }

            Spacer()

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
            }
        }
    }
}

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 13) {
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 72, height: 72)
                .background(AppTheme.accentSoft.opacity(0.6))
                .clipShape(Circle())

            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryInk)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.bordered)
                    .tint(AppTheme.accent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .cardSurface()
    }
}

struct DayChip: View {
    let date: Date
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Text(date.isToday ? "今天" : date.shortChineseWeekday)
                    .font(.caption.weight(.medium))
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.title3.weight(.bold))
            }
            .foregroundStyle(isSelected ? Color.white : AppTheme.secondaryInk)
            .frame(width: 43, height: 68)
            .background {
                if isSelected {
                    LinearGradient(
                        colors: [AppTheme.accent, AppTheme.orange],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    AppTheme.surface
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                if !isSelected {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppTheme.line, lineWidth: 1)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(date.monthDayText) \(date.isToday ? "今天" : date.shortChineseWeekday)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct MemberRequestRow: View {
    let member: FamilyMember
    let title: String
    let note: String

    var body: some View {
        HStack(spacing: 11) {
            AvatarView(member: member, size: 34)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(member.name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryInk)
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.ink)
                }

                if !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryInk)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)
        }
    }
}

struct AppLogo: View {
    var size: CGFloat = 72

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.accentDeep, AppTheme.red, AppTheme.orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            StripePattern()
                .stroke(.white.opacity(0.16), lineWidth: size * 0.055)
                .rotationEffect(.degrees(-18))

            RoundedRectangle(cornerRadius: size * 0.13, style: .continuous)
                .fill(AppTheme.surface)
                .frame(width: size * 0.54, height: size * 0.54)

            Image(systemName: "fork.knife")
                .font(.system(size: size * 0.27, weight: .black))
                .foregroundStyle(AppTheme.ink)

            Capsule()
                .fill(AppTheme.herbs)
                .frame(width: size * 0.28, height: size * 0.05)
                .offset(y: size * 0.22)
        }
        .frame(width: size, height: size)
        .shadow(color: AppTheme.accent.opacity(0.24), radius: 18, y: 9)
    }
}

struct StripePattern: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let spacing = max(rect.width / 7, 20)
        var x = -rect.width
        while x < rect.width * 2 {
            path.move(to: CGPoint(x: x, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + rect.width, y: rect.minY))
            x += spacing
        }
        return path
    }
}

struct KickerLabel: View {
    let text: String
    var color: Color = AppTheme.accent

    var body: some View {
        HStack(spacing: 7) {
            AppStripeBar()
                .frame(width: 18, height: 3)

            Text(text.uppercased())
                .font(.caption2.weight(.black))
                .tracking(1.2)
                .foregroundStyle(color)
        }
        .accessibilityElement(children: .combine)
    }
}

struct KitchenStamp: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2.weight(.black))
            .tracking(1)
            .foregroundStyle(.white)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(AppTheme.ink)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(alignment: .bottom) {
                AppStripeBar(height: 3)
                    .offset(y: 2)
            }
    }
}
