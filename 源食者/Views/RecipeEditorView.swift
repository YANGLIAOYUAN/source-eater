import PhotosUI
import SwiftUI
import UIKit

struct RecipeEditorView: View {
    @EnvironmentObject private var store: FamilyStore
    @Environment(\.dismiss) private var dismiss

    @State private var draft: RecipeDraft
    @State private var tagsText: String
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isLoadingPhoto = false

    init(recipe: Recipe? = nil) {
        _draft = State(initialValue: RecipeDraft(recipe: recipe))
        _tagsText = State(initialValue: recipe?.tags.joined(separator: "，") ?? "")
    }

    private var canSave: Bool {
        !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !draft.ingredients.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }.isEmpty &&
        !draft.steps.filter {
            !$0.instruction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                coverSection
                basicSection
                ingredientsSection
                stepsSection
                tagsSection
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(draft.isEditing ? "编辑菜谱" : "新建菜谱")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .onChange(of: selectedPhoto) { _, item in
                loadPhoto(item)
            }
        }
    }

    private var coverSection: some View {
        Section {
            VStack(spacing: 13) {
                ZStack {
                    if let data = draft.imageData,
                       let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        LinearGradient(
                            colors: AppTheme.categoryGradient(draft.category),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        VStack(spacing: 8) {
                            Image(systemName: draft.category.systemImage)
                                .font(.system(size: 38, weight: .medium))
                            Text("给这道菜拍张照片")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(.white.opacity(0.86))
                    }

                    if isLoadingPhoto {
                        Color.black.opacity(0.35)
                        ProgressView()
                            .tint(.white)
                    }
                }
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                HStack(spacing: 12) {
                    PhotosPicker(
                        selection: $selectedPhoto,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label(
                            draft.imageData == nil ? "从相册选择" : "更换照片",
                            systemImage: "photo.on.rectangle"
                        )
                        .font(.subheadline.weight(.semibold))
                    }

                    if draft.imageData != nil {
                        Button(role: .destructive) {
                            draft.imageData = nil
                            selectedPhoto = nil
                        } label: {
                            Label("移除", systemImage: "trash")
                                .font(.subheadline)
                        }
                    }
                }
            }
            .padding(.vertical, 5)
        }
        .listRowBackground(AppTheme.surface)
    }

    private var basicSection: some View {
        Section("基本信息") {
            TextField("菜名，例如：番茄炖牛腩", text: $draft.title)

            TextField("一句话介绍这道菜", text: $draft.summary, axis: .vertical)
                .lineLimit(2...4)

            Picker("分类", selection: $draft.category) {
                ForEach(RecipeCategory.allCases) { category in
                    Label(category.title, systemImage: category.systemImage)
                        .tag(category)
                }
            }

            Picker("难度", selection: $draft.difficulty) {
                ForEach(RecipeDifficulty.allCases) { difficulty in
                    Text(difficulty.title).tag(difficulty)
                }
            }

            Stepper("用时：\(draft.durationMinutes) 分钟", value: $draft.durationMinutes, in: 5...240, step: 5)
            Stepper("份量：\(draft.servings) 人份", value: $draft.servings, in: 1...12)
        }
        .listRowBackground(AppTheme.surface)
    }

    private var ingredientsSection: some View {
        Section {
            ForEach($draft.ingredients) { $ingredient in
                HStack(spacing: 10) {
                    TextField("食材", text: $ingredient.name)

                    Divider().frame(height: 20)

                    TextField("用量", text: $ingredient.amount)
                        .frame(maxWidth: 95)
                        .foregroundStyle(AppTheme.secondaryInk)
                }
            }
            .onDelete { offsets in
                draft.ingredients.remove(atOffsets: offsets)
            }

            Button {
                draft.ingredients.append(Ingredient(name: "", amount: ""))
            } label: {
                Label("添加食材", systemImage: "plus.circle.fill")
            }
        } header: {
            Text("食材")
        } footer: {
            Text("例如：牛腩 · 500 克；盐 · 适量。左滑可删除。")
        }
        .listRowBackground(AppTheme.surface)
    }

    private var stepsSection: some View {
        Section {
            ForEach(draft.steps.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("步骤 \(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.accent)

                        Spacer()

                        Button(role: .destructive) {
                            draft.steps.remove(at: index)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        .buttonStyle(.plain)
                    }

                    TextEditor(
                        text: Binding(
                            get: { draft.steps[index].instruction },
                            set: { draft.steps[index].instruction = $0 }
                        )
                    )
                        .frame(minHeight: 58)
                        .scrollContentBackground(.hidden)
                        .padding(7)
                        .background(AppTheme.background.opacity(0.58))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    HStack {
                        Text("这一步大约需要")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryInk)

                        Stepper(
                            value: Binding(
                                get: { draft.steps[index].durationMinutes ?? 0 },
                                set: { draft.steps[index].durationMinutes = $0 == 0 ? nil : $0 }
                            ),
                            in: 0...180,
                            step: 5
                        ) {
                            Text(draft.steps[index].durationMinutes.map { "\($0) 分钟" } ?? "不设置")
                                .font(.caption.weight(.medium))
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            Button {
                draft.steps.append(CookingStep(instruction: "", durationMinutes: nil))
            } label: {
                Label("添加步骤", systemImage: "plus.circle.fill")
            }
        } header: {
            Text("做法步骤")
        }
        .listRowBackground(AppTheme.surface)
    }

    private var tagsSection: some View {
        Section {
            TextField("例如：下饭，快手，小朋友喜欢", text: $tagsText, axis: .vertical)
        } header: {
            Text("标签")
        } footer: {
            Text("用逗号分隔多个标签，方便以后搜索。")
        }
        .listRowBackground(AppTheme.surface)
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        isLoadingPhoto = true

        Task { @MainActor in
            defer { isLoadingPhoto = false }
            guard let data = try? await item.loadTransferable(type: Data.self) else { return }
            draft.imageData = normalizedPhotoData(data)
        }
    }

    private func normalizedPhotoData(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let maxDimension: CGFloat = 1_600
        let longestSide = max(image.size.width, image.size.height)
        let scale = min(1, maxDimension / max(longestSide, 1))
        let targetSize = CGSize(
            width: max(1, image.size.width * scale),
            height: max(1, image.size.height * scale)
        )
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: 0.78)
    }

    private func save() {
        let ingredients = draft.ingredients.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        let steps = draft.steps.filter {
            !$0.instruction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        let tags = tagsText
            .split(whereSeparator: { $0 == "," || $0 == "，" || $0 == "、" })
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let recipe = Recipe(
            id: draft.id,
            title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
            summary: draft.summary.trimmingCharacters(in: .whitespacesAndNewlines),
            category: draft.category,
            durationMinutes: draft.durationMinutes,
            servings: draft.servings,
            difficulty: draft.difficulty,
            ingredients: ingredients,
            steps: steps,
            tags: tags,
            imageData: draft.imageData,
            authorID: draft.authorID ?? store.activeMember?.id,
            createdAt: draft.createdAt,
            isFavorite: draft.isFavorite
        )
        store.saveRecipe(recipe)
        dismiss()
    }
}

private struct RecipeDraft {
    var id: UUID
    var title: String
    var summary: String
    var category: RecipeCategory
    var durationMinutes: Int
    var servings: Int
    var difficulty: RecipeDifficulty
    var ingredients: [Ingredient]
    var steps: [CookingStep]
    var imageData: Data?
    var authorID: UUID?
    var createdAt: Date
    var isFavorite: Bool
    var isEditing: Bool

    init(recipe: Recipe?) {
        id = recipe?.id ?? UUID()
        title = recipe?.title ?? ""
        summary = recipe?.summary ?? ""
        category = recipe?.category ?? .homeCooking
        durationMinutes = recipe?.durationMinutes ?? 30
        servings = recipe?.servings ?? 3
        difficulty = recipe?.difficulty ?? .easy
        ingredients = recipe?.ingredients ?? [Ingredient(name: "", amount: "")]
        steps = recipe?.steps ?? [CookingStep(instruction: "", durationMinutes: nil)]
        imageData = recipe?.imageData
        authorID = recipe?.authorID
        createdAt = recipe?.createdAt ?? .now
        isFavorite = recipe?.isFavorite ?? false
        isEditing = recipe != nil
    }
}
