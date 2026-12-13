import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: FamilyStore

    var body: some View {
        Group {
            if store.family == nil {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.28), value: store.family?.id)
        .alert(
            store.alertTitle,
            isPresented: Binding(
                get: { store.alertMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        store.dismissAlert()
                    }
                }
            )
        ) {
            Button("知道了") {
                store.dismissAlert()
            }
        } message: {
            Text(store.alertMessage ?? "请检查后再试一次。")
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showPublishChooser = false
    @State private var showRecipeEditor = false
    @State private var showVideoEditor = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case 0:
                    NavigationStack {
                        TodayView(selectedTab: $selectedTab)
                    }
                case 1:
                    NavigationStack {
                        RecipesView()
                    }
                case 2:
                    NavigationStack {
                        VideoSquareView()
                    }
                default:
                    NavigationStack {
                        FamilyView()
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: 72)
            }

            Color.clear
                .frame(height: selectedTab == 2 ? 82 : 94)

            MainTabBar(selectedTab: $selectedTab) {
                showPublishChooser = true
            }
        }
        .sheet(isPresented: $showPublishChooser) {
            PublishChooserView { destination in
                showPublishChooser = false
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(260))
                    switch destination {
                    case .video:
                        showVideoEditor = true
                    case .recipe:
                        showRecipeEditor = true
                    }
                }
            }
            .presentationDetents([.height(390)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(30)
        }
        .sheet(isPresented: $showRecipeEditor) {
            RecipeEditorView()
        }
        .sheet(isPresented: $showVideoEditor) {
            VideoEditorView()
        }
    }
}

private struct MainTabBar: View {
    @Binding var selectedTab: Int
    let onPublish: () -> Void

    private let items: [MainTabItem] = [
        MainTabItem(id: 0, title: "今日", symbol: "sun.max.fill"),
        MainTabItem(id: 1, title: "菜谱", symbol: "book.closed.fill")
    ]

    private let trailingItems: [MainTabItem] = [
        MainTabItem(id: 2, title: "广场", symbol: "play.rectangle.fill"),
        MainTabItem(id: 3, title: "家庭", symbol: "person.2.fill")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                tabButton(tag: item.id, title: item.title, symbol: item.symbol)
            }

            Button(action: onPublish) {
                VStack(spacing: 4) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.accent, AppTheme.orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 54, height: 43)
                            .shadow(color: AppTheme.accent.opacity(0.28), radius: 10, y: 6)

                        Image(systemName: "plus")
                            .font(.system(size: 22, weight: .black))
                            .foregroundStyle(.white)
                    }

                    Text("发布")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(AppTheme.ink)
                }
                .offset(y: -7)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("发布菜谱或做菜视频")

            ForEach(trailingItems) { item in
                tabButton(tag: item.id, title: item.title, symbol: item.symbol)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(.ultraThinMaterial)
        .background(AppTheme.surface.opacity(0.88))
        .overlay(alignment: .top) {
            VStack(spacing: 0) {
                AppStripeBar(height: 3)
                Divider().overlay(AppTheme.strongLine)
            }
        }
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 24,
                topTrailingRadius: 24
            )
        )
        .ignoresSafeArea(edges: .bottom)
    }

    private func tabButton(tag: Int, title: String, symbol: String) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.28)) {
                selectedTab = tag
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: selectedTab == tag ? .black : .medium))
                    .frame(height: 24)

                Text(title)
                    .font(.system(size: 10, weight: selectedTab == tag ? .bold : .medium))
            }
            .foregroundStyle(selectedTab == tag ? AppTheme.accent : AppTheme.secondaryInk)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedTab == tag ? .isSelected : [])
    }
}

private struct MainTabItem: Identifiable {
    let id: Int
    let title: String
    let symbol: String
}

private enum PublishDestination {
    case video
    case recipe
}

private struct PublishChooserView: View {
    @Environment(\.dismiss) private var dismiss

    let onSelect: (PublishDestination) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    KickerLabel(text: "CREATE")
                    Text("今天想分享什么？")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                        .frame(width: 34, height: 34)
                        .background(AppTheme.background)
                        .clipShape(Circle())
                }
            }

            HStack(spacing: 12) {
                PublishChoiceCard(
                    title: "做菜视频",
                    subtitle: "拍摄过程、成品或小技巧",
                    symbol: "video.fill",
                    colors: [AppTheme.ink, AppTheme.red]
                ) {
                    onSelect(.video)
                }

                PublishChoiceCard(
                    title: "新菜谱",
                    subtitle: "先存草稿，做法完整后再发布",
                    symbol: "text.book.closed.fill",
                    colors: [AppTheme.herbs, AppTheme.orange]
                ) {
                    onSelect(.recipe)
                }
            }
        }
        .padding(22)
        .background(AppTheme.background)
    }
}

private struct PublishChoiceCard: View {
    let title: String
    let subtitle: String
    let symbol: String
    let colors: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(colors.first ?? AppTheme.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Spacer(minLength: 10)

                Text(title)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 174, alignment: .leading)
            .padding(16)
            .background(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(alignment: .topTrailing) {
                StripePattern()
                    .stroke(.white.opacity(0.11), lineWidth: 6)
                    .rotationEffect(.degrees(-18))
                    .frame(width: 150, height: 190)
                    .clipped()
            }
        }
        .buttonStyle(.plain)
    }
}
