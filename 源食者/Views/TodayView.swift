import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: FamilyStore
    @Binding var selectedTab: Int

    @State private var orderContext: MealOrderContext?
    @State private var showMealPlan = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<11: return "早上好"
        case 11..<14: return "中午好"
        case 14..<18: return "下午好"
        default: return "晚上好"
        }
    }

    private var featuredSlot: MealSlot {
        store.nextMeal() ?? .dinner
    }

    private var featuredRequests: [MealRequest] {
        store.requests(on: .now, slot: featuredSlot)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                header
                dinnerCard
                wishList
                recentRecipes
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .appScreen()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $orderContext) { context in
            MealRequestEditorView(
                date: context.date,
                slot: context.slot,
                preselectedRecipeID: context.recipeID
            )
        }
        .sheet(isPresented: $showMealPlan) {
            NavigationStack {
                MealPlanView(isModal: true)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                KickerLabel(text: "TODAY'S TABLE")

                Text(greeting)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryInk)

                Text(store.activeMember?.name ?? "家人")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)

                Text("\(Date.now.monthDayText) · \(Date.now.shortChineseWeekday)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Spacer()

            Menu {
                Section("切换当前成员") {
                    ForEach(store.family?.members ?? []) { member in
                        Button {
                            store.setActiveMember(member)
                        } label: {
                            if member.id == store.activeMember?.id {
                                Label("\(member.emoji) \(member.name)", systemImage: "checkmark")
                            } else {
                                Text("\(member.emoji) \(member.name)")
                            }
                        }
                    }
                }
            } label: {
                if let member = store.activeMember {
                    AvatarView(
                        member: member,
                        size: 52,
                        isSelected: true
                    )
                }
            }
            .accessibilityLabel("切换当前成员")
        }
    }

    private var dinnerCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Label("\(featuredSlot.title)吃什么", systemImage: featuredSlot.systemImage)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white.opacity(0.84))

                Spacer()

                Text(store.family?.name ?? "")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.72))
            }

            if featuredRequests.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("餐桌还在等你")
                        .font(.system(size: 27, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("挑一道想吃的菜，让家人知道你的口味。")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.78))
                        .lineSpacing(3)
                }
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(
                        featuredRequests.count == 1
                            ? "\(featuredSlot.title)有 1 个心愿"
                            : "\(featuredSlot.title)有 \(featuredRequests.count) 个心愿"
                    )
                        .font(.system(size: 27, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    HStack(spacing: -6) {
                        ForEach(featuredRequests.prefix(4)) { request in
                            if let member = store.member(id: request.memberID) {
                                AvatarView(member: member, size: 31)
                                    .overlay {
                                        Circle().stroke(AppTheme.accent, lineWidth: 2)
                                    }
                            }
                        }

                        Text(featuredRequests.prefix(2).compactMap { store.recipe(id: $0.recipeID)?.title ?? $0.customDish }.joined(separator: " · "))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.84))
                            .lineLimit(1)
                            .padding(.leading, 15)
                    }
                }
            }

            HStack(spacing: 11) {
                Button {
                    orderContext = MealOrderContext(date: .now, slot: featuredSlot)
                } label: {
                    Label(
                        store.request(on: .now, slot: featuredSlot) == nil ? "我来点菜" : "改一下心愿",
                        systemImage: "hand.tap.fill"
                    )
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.white)
                    .clipShape(Capsule())
                }

                Button {
                    selectedTab = 1
                } label: {
                    Label("翻菜谱", systemImage: "book.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.white.opacity(0.16))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(21)
        .background(
            ZStack {
                LinearGradient(
                    colors: [AppTheme.night, AppTheme.accentDeep, AppTheme.red],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                StripePattern()
                    .stroke(.white.opacity(0.07), lineWidth: 15)
                    .rotationEffect(.degrees(-18))
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: AppTheme.green.opacity(0.18), radius: 20, y: 12)
    }

    @ViewBuilder
    private var wishList: some View {
        if !featuredRequests.isEmpty {
            VStack(alignment: .leading, spacing: 13) {
                SectionHeading(
                    title: "\(featuredSlot.title)心愿单",
                    subtitle: "看看家人今天想吃什么",
                    actionTitle: "全部"
                ) {
                    showMealPlan = true
                }

                VStack(spacing: 12) {
                    ForEach(featuredRequests) { request in
                        if let member = store.member(id: request.memberID) {
                            MemberRequestRow(
                                member: member,
                                title: store.requestTitle(request),
                                note: request.note
                            )
                        }
                    }
                }
                .cardSurface()
            }
        }
    }

    private var recentRecipes: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeading(
                title: "家里的拿手菜",
                subtitle: "\(store.publishedRecipes.count) 道已发布，\(store.favoriteRecipes.count) 道收藏",
                actionTitle: "查看全部"
            ) {
                selectedTab = 1
            }

            if store.publishedRecipes.isEmpty {
                EmptyStateView(
                    symbol: "book.closed",
                    title: "菜谱簿还是空的",
                    message: "把第一道家常菜记录下来，以后点餐就方便了。",
                    actionTitle: "添加菜谱"
                ) {
                    selectedTab = 1
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(store.publishedRecipes.prefix(6)) { recipe in
                            NavigationLink {
                                RecipeDetailView(recipeID: recipe.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 9) {
                                    RecipeVisual(
                                        recipe: recipe,
                                        cornerRadius: 17,
                                        symbolScale: 0.30
                                    )
                                    .frame(width: 152, height: 112)

                                    Text(recipe.title)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(AppTheme.ink)
                                        .lineLimit(1)

                                    Text("\(recipe.durationMinutes) 分钟 · \(recipe.category.title)")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryInk)
                                }
                                .frame(width: 152, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 4)
                }
            }
        }
    }
}

struct MealOrderContext: Identifiable {
    let id = UUID()
    let date: Date
    let slot: MealSlot
    var recipeID: UUID?

    init(date: Date, slot: MealSlot, recipeID: UUID? = nil) {
        self.date = date
        self.slot = slot
        self.recipeID = recipeID
    }
}
