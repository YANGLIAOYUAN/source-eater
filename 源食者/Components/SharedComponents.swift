import SwiftUI
import UIKit

struct AvatarView: View {
    let member: FamilyMember
    var size: CGFloat = 44
    var isSelected: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.avatarColor(member.colorIndex).opacity(0.22))

            Text(member.emoji)
                .font(.system(size: size * 0.48))
        }
        .frame(width: size, height: size)
        .overlay {
            Circle()
                .stroke(
                    isSelected ? AppTheme.accent : AppTheme.surface,
                    lineWidth: isSelected ? 2.5 : 1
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
            .foregroundStyle(isSelected ? .white : AppTheme.secondaryInk)
            .frame(width: 43, height: 68)
            .background(isSelected ? AppTheme.accent : AppTheme.surface)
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
                        colors: [AppTheme.accent, Color(red: 0.95, green: 0.56, blue: 0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(.white.opacity(0.15))
                .frame(width: size * 0.72)
                .offset(x: size * 0.22, y: -size * 0.24)

            Image(systemName: "house.fill")
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundStyle(.white)

            Image(systemName: "fork.knife")
                .font(.system(size: size * 0.17, weight: .bold))
                .foregroundStyle(.white)
                .offset(y: size * 0.08)
        }
        .frame(width: size, height: size)
        .shadow(color: AppTheme.accent.opacity(0.22), radius: 18, y: 9)
    }
}
