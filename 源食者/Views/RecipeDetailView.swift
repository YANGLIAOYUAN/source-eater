import SwiftUI

struct RecipeDetailView: View {
    @EnvironmentObject private var store: FamilyStore
    @Environment(\.dismiss) private var dismiss

    let recipeID: UUID

    @State private var showEditor = false
    @State private var showOrderSheet = false
    @State private var showDeleteConfirmation = false

    private var recipe: Recipe? {
        store.recipe(id: recipeID)
    }

    var body: some View {
        Group {
            if let recipe {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        hero(recipe)
                        if !recipe.isPublished {
                            draftBanner
                        }
                        intro(recipe)
                        ingredients(recipe)
                        steps(recipe)
                        primaryAction(recipe)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 34)
                }
                .appScreen()
                .toolbar(.visible, for: .navigationBar)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            store.toggleFavorite(recipe)
                        } label: {
                            Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                                .foregroundStyle(recipe.isFavorite ? AppTheme.accent : AppTheme.ink)
                        }
                        .disabled(!recipe.isPublished)
                        .opacity(recipe.isPublished ? 1 : 0.35)

                        Menu {
                            Button {
                                showEditor = true
                            } label: {
                                Label("编辑菜谱", systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                showDeleteConfirmation = true
                            } label: {
                                Label("删除菜谱", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
                .sheet(isPresented: $showEditor) {
                    RecipeEditorView(recipe: recipe)
                }
                .sheet(isPresented: $showOrderSheet) {
                    MealRequestEditorView(
                        date: orderTarget.date,
                        slot: orderTarget.slot,
                        preselectedRecipeID: recipe.id
                    )
                }
                .confirmationDialog(
                    "删除“\(recipe.title)”？",
                    isPresented: $showDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("删除菜谱", role: .destructive) {
                        store.deleteRecipe(recipe)
                        dismiss()
                    }
                } message: {
                    Text("已有的点餐记录会保留菜名。此操作无法撤销。")
                }
            } else {
                ContentUnavailableView(
                    "菜谱已删除",
                    systemImage: "book.closed",
                    description: Text("返回菜谱簿查看其他菜谱。")
                )
            }
        }
    }

    private var orderTarget: MealOrderTarget {
        store.nextOrderTarget()
    }

    private func hero(_ recipe: Recipe) -> some View {
        ZStack(alignment: .bottomLeading) {
            RecipeVisual(recipe: recipe, cornerRadius: 28, symbolScale: 0.28)
                .frame(height: 270)

            LinearGradient(
                colors: [.clear, .black.opacity(0.52)],
                startPoint: .center,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(recipe.category.title)
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.90))
                        .foregroundStyle(AppTheme.ink)
                        .clipShape(Capsule())

                    Spacer()

                    Text("难度 \(recipe.difficulty.title)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.84))
                }

                Text(recipe.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(recipe.summary)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.84))
                    .lineLimit(3)
            }
            .padding(20)
        }
        .shadow(color: AppTheme.ink.opacity(0.12), radius: 18, y: 10)
    }

    private func intro(_ recipe: Recipe) -> some View {
        HStack(spacing: 0) {
            RecipeMetric(
                icon: "clock.fill",
                value: "\(recipe.durationMinutes)",
                unit: "分钟"
            )

            Divider().frame(height: 34)

            RecipeMetric(
                icon: "person.2.fill",
                value: "\(recipe.servings)",
                unit: "人份"
            )

            Divider().frame(height: 34)

            RecipeMetric(
                icon: "chart.bar.fill",
                value: recipe.difficulty.title,
                unit: "难度"
            )
        }
        .padding(.vertical, 15)
        .cardSurface(padding: 2)
    }

    private var draftBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "square.and.pencil")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(AppTheme.orange)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("这是一份草稿")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AppTheme.ink)
                Text("补全做法步骤并发布后，家人才可在点餐时选择。")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(AppTheme.orangeSoft.opacity(0.62))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.orange.opacity(0.24), lineWidth: 1)
        }
    }

    private func ingredients(_ recipe: Recipe) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            SectionHeading(
                title: "食材清单",
                subtitle: "\(recipe.ingredients.count) 种食材 · \(recipe.servings) 人份"
            )

            VStack(spacing: 12) {
                if recipe.ingredients.isEmpty {
                    Text("还没有填写食材，继续编辑草稿即可补充。")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryInk)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(recipe.ingredients) { ingredient in
                        HStack {
                            Circle()
                                .fill(AppTheme.green)
                                .frame(width: 6, height: 6)

                            Text(ingredient.name)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.ink)

                            Spacer()

                            Text(ingredient.amount)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryInk)
                        }
                    }
                }
            }
            .cardSurface()
        }
    }

    private func steps(_ recipe: Recipe) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            SectionHeading(
                title: "做法",
                subtitle: "跟着步骤，一起做出家的味道"
            )

            VStack(spacing: 20) {
                if recipe.steps.isEmpty {
                    Text("做法还没有填写。发布前必须至少补充一个步骤。")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryInk)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(Array(recipe.steps.enumerated()), id: \.element.id) { index, step in
                        HStack(alignment: .top, spacing: 13) {
                            Text("\(index + 1)")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(index == 0 ? AppTheme.accent : AppTheme.green)
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 6) {
                                Text(step.instruction)
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.ink)
                                    .lineSpacing(4)

                                if let duration = step.durationMinutes, duration > 0 {
                                    Label("约 \(duration) 分钟", systemImage: "hourglass")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryInk)
                                }
                            }

                            Spacer(minLength: 0)
                        }
                    }
                }
            }
            .cardSurface()
        }
    }

    @ViewBuilder
    private func primaryAction(_ recipe: Recipe) -> some View {
        Button {
            if recipe.isPublished {
                showOrderSheet = true
            } else {
                showEditor = true
            }
        } label: {
            Label(
                recipe.isPublished ? "想吃这道菜" : "继续编辑并发布",
                systemImage: recipe.isPublished ? "hand.tap.fill" : "pencil.and.outline"
            )
        }
        .buttonStyle(
            FilledCapsuleButtonStyle(
                color: recipe.isPublished ? AppTheme.red : AppTheme.ink,
                highlight: recipe.isPublished ? AppTheme.orange : AppTheme.herbs
            )
        )
        .padding(.top, 4)
    }
}

private struct RecipeMetric: View {
    let icon: String
    let value: String
    let unit: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(AppTheme.accent)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                Text(unit)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryInk)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
