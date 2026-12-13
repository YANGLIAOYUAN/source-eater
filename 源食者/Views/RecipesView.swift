import SwiftUI

struct RecipesView: View {
    @EnvironmentObject private var store: FamilyStore

    @State private var searchText = ""
    @State private var selectedCategory: RecipeCategory?
    @State private var libraryFilter: RecipeLibraryFilter = .all
    @State private var showEditor = false

    private var filteredRecipes: [Recipe] {
        store.recipes.filter { recipe in
            let matchesCategory = selectedCategory == nil || recipe.category == selectedCategory
            let matchesLibrary: Bool
            switch libraryFilter {
            case .all:
                matchesLibrary = true
            case .favorites:
                matchesLibrary = recipe.isPublished && recipe.isFavorite
            case .drafts:
                matchesLibrary = !recipe.isPublished
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty ||
                recipe.title.localizedCaseInsensitiveContains(query) ||
                recipe.tags.contains { $0.localizedCaseInsensitiveContains(query) } ||
                recipe.ingredients.contains { $0.name.localizedCaseInsensitiveContains(query) }
            return matchesCategory && matchesLibrary && matchesSearch
        }
    }

    private let columns = [
        GridItem(.adaptive(minimum: 150), spacing: 14)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                searchField
                libraryFilterPicker
                categoryPicker

                if filteredRecipes.isEmpty {
                    EmptyStateView(
                        symbol: searchText.isEmpty ? "book.closed" : "magnifyingglass",
                        title: searchText.isEmpty ? "还没有这类菜谱" : "没有找到这道菜",
                        message: searchText.isEmpty
                            ? "把家里的拿手菜和做法记录在这里。"
                            : "试试菜名、食材或标签，也可以新建菜谱。",
                        actionTitle: "新建菜谱"
                    ) {
                        showEditor = true
                    }
                    .padding(.top, 8)
                } else {
                    LazyVGrid(columns: columns, spacing: 18) {
                        ForEach(filteredRecipes) { recipe in
                            NavigationLink {
                                RecipeDetailView(recipeID: recipe.id)
                            } label: {
                                RecipeGridCard(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .appScreen()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showEditor) {
            RecipeEditorView()
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                KickerLabel(text: "RECIPE LAB")
                Text("家里的拿手菜")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                Text("\(store.publishedRecipes.count) 道已发布 · \(store.draftRecipes.count) 道草稿")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Spacer()

            Button {
                showEditor = true
            } label: {
                Image(systemName: "plus")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(
                        LinearGradient(
                            colors: [AppTheme.accent, AppTheme.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .shadow(color: AppTheme.accent.opacity(0.23), radius: 10, y: 5)
            }
            .accessibilityLabel("新建菜谱")
        }
    }

    private var libraryFilterPicker: some View {
        HStack(spacing: 8) {
            ForEach(RecipeLibraryFilter.allCases) { filter in
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        libraryFilter = filter
                    }
                } label: {
                    Text(filter.title)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(libraryFilter == filter ? Color.white : AppTheme.secondaryInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(libraryFilter == filter ? AppTheme.ink : AppTheme.surface)
                        .clipShape(Capsule())
                        .overlay {
                            if libraryFilter != filter {
                                Capsule().stroke(AppTheme.line, lineWidth: 1)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                CategoryChip(
                    title: "全部",
                    icon: "square.grid.2x2.fill",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }

                ForEach(RecipeCategory.allCases) { category in
                    CategoryChip(
                        title: category.title,
                        icon: category.systemImage,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryInk)

            TextField("搜索菜名、食材或标签", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryInk.opacity(0.65))
                }
                .buttonStyle(.plain)
            }
        }
        .font(.subheadline)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(AppTheme.line, lineWidth: 1)
        }
    }
}

private struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : AppTheme.secondaryInk)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(
                    isSelected
                        ? AnyShapeStyle(
                            LinearGradient(
                                colors: [AppTheme.accent, AppTheme.orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        : AnyShapeStyle(AppTheme.surface)
                )
                .clipShape(Capsule())
                .overlay {
                    if !isSelected {
                        Capsule().stroke(AppTheme.line, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

private struct RecipeGridCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                RecipeVisual(recipe: recipe, cornerRadius: 19)
                    .frame(height: 150)

                if recipe.isFavorite, recipe.isPublished {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 29, height: 29)
                        .background(.white.opacity(0.92))
                        .clipShape(Circle())
                        .padding(9)
                }

                if !recipe.isPublished {
                    DraftBadge()
                        .padding(9)
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(recipe.category.title)
                    .font(.caption2.weight(.black))
                    .tracking(0.8)
                    .foregroundStyle(AppTheme.red)

                Text(recipe.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)

                HStack(spacing: 5) {
                    Image(systemName: "clock")
                    Text("\(recipe.durationMinutes) 分钟")
                    Text("·")
                    Text("\(recipe.servings) 人份")
                }
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryInk)
                .lineLimit(1)
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 23, style: .continuous)
                .stroke(AppTheme.line, lineWidth: 1)
        }
        .shadow(color: AppTheme.ink.opacity(0.07), radius: 16, y: 9)
    }
}

private enum RecipeLibraryFilter: String, CaseIterable, Identifiable {
    case all
    case favorites
    case drafts

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "全部"
        case .favorites: "家人收藏"
        case .drafts: "草稿"
        }
    }
}
