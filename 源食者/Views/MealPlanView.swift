import SwiftUI

struct MealPlanView: View {
    @EnvironmentObject private var store: FamilyStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate = Date.now.startOfDay
    @State private var orderContext: MealOrderContext?
    var isModal = false

    private var weekDates: [Date] {
        let today = Date.now.startOfDay
        let weekday = Calendar.current.component(.weekday, from: today)
        let mondayOffset = -((weekday + 5) % 7)
        let monday = today.dayOffset(mondayOffset)
        return (0..<7).map { monday.dayOffset($0) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 21) {
                header
                weekPicker

                ForEach(MealSlot.allCases) { slot in
                    MealSlotCard(
                        date: selectedDate,
                        slot: slot,
                        onOrder: {
                            orderContext = MealOrderContext(date: selectedDate, slot: slot)
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .appScreen()
        .toolbar(isModal ? .visible : .hidden, for: .navigationBar)
        .navigationTitle(isModal ? "点餐计划" : "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isModal {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(item: $orderContext) { context in
            MealRequestEditorView(date: context.date, slot: context.slot)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text("这周吃什么")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                Text("提前说出心愿，做饭的人更轻松")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Spacer()

            MemberMenuButton()
        }
    }

    private var weekPicker: some View {
        HStack(spacing: 6) {
            ForEach(weekDates, id: \.self) { date in
                DayChip(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate)
                ) {
                    selectedDate = date
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct MealSlotCard: View {
    @EnvironmentObject private var store: FamilyStore

    let date: Date
    let slot: MealSlot
    let onOrder: () -> Void

    private var mealRequests: [MealRequest] {
        store.requests(on: date, slot: slot)
    }

    private var myRequest: MealRequest? {
        store.request(on: date, slot: slot)
    }

    private var myRequestButtonTitle: String {
        guard let myRequest else { return "添加我的心愿" }
        return "修改：\(store.requestTitle(myRequest))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                MealSlotBadge(slot: slot)

                Spacer()

                Text(mealRequests.isEmpty ? "等待点餐" : "\(mealRequests.count) 人已点")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            if mealRequests.isEmpty {
                HStack(spacing: 13) {
                    Image(systemName: "fork.knife.circle")
                        .font(.system(size: 31))
                        .foregroundStyle(AppTheme.accent.opacity(0.55))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("还没有人点\(slot.title)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)
                        Text("做第一个说出想吃什么的人吧")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryInk)
                    }
                }
                .padding(.vertical, 5)
            } else {
                VStack(spacing: 11) {
                    ForEach(mealRequests) { request in
                        if let member = store.member(id: request.memberID) {
                            MemberRequestRow(
                                member: member,
                                title: store.requestTitle(request),
                                note: request.note
                            )
                            .padding(10)
                            .background(
                                member.id == store.activeMember?.id
                                    ? AppTheme.accentSoft.opacity(0.34)
                                    : AppTheme.background.opacity(0.55)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                        }
                    }
                }
            }

            Button(action: onOrder) {
                HStack {
                    Image(systemName: myRequest == nil ? "plus.circle.fill" : "pencil.circle.fill")
                    Text(myRequestButtonTitle)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .padding(.vertical, 2)
            }

            HStack(spacing: -5) {
                ForEach(mealRequests.prefix(5)) { request in
                    if let member = store.member(id: request.memberID) {
                        AvatarView(member: member, size: 25)
                            .overlay {
                                Circle().stroke(AppTheme.surface, lineWidth: 2)
                            }
                    }
                }
            }
            .opacity(mealRequests.isEmpty ? 0 : 1)
            .frame(height: mealRequests.isEmpty ? 0 : 25)
        }
        .cardSurface()
    }
}

struct MealRequestEditorView: View {
    @EnvironmentObject private var store: FamilyStore
    @Environment(\.dismiss) private var dismiss

    let date: Date
    let slot: MealSlot
    let preselectedRecipeID: UUID?

    @State private var usesRecipe = true
    @State private var selectedRecipeID: UUID?
    @State private var customDish = ""
    @State private var note = ""
    @State private var hasLoadedExisting = false

    init(date: Date, slot: MealSlot, preselectedRecipeID: UUID? = nil) {
        self.date = date
        self.slot = slot
        self.preselectedRecipeID = preselectedRecipeID
        _selectedRecipeID = State(initialValue: preselectedRecipeID)
        _usesRecipe = State(initialValue: true)
    }

    private var existingRequest: MealRequest? {
        store.request(on: date, slot: slot)
    }

    private var canSave: Bool {
        if usesRecipe {
            return selectedRecipeID != nil
        }
        return !customDish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                memberSection
                dishSection
                noteSection

                if existingRequest != nil {
                    Section {
                        Button("取消这个心愿", role: .destructive) {
                            store.removeMealRequest(on: date, slot: slot)
                            dismiss()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("\(date.isToday ? "今天" : date.shortChineseWeekday) · \(slot.title)")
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
            .onAppear(perform: loadExisting)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var memberSection: some View {
        Section {
            if let member = store.activeMember {
                HStack(spacing: 12) {
                    AvatarView(member: member, size: 42, isSelected: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(member.name)
                            .font(.headline)
                        Text("以这个成员的身份点餐")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryInk)
                    }
                }
            }
        } header: {
            Text("谁想吃")
        }
        .listRowBackground(AppTheme.surface)
    }

    private var dishSection: some View {
        Section {
            Picker("点餐方式", selection: $usesRecipe) {
                Text("从菜谱选").tag(true)
                Text("自由填写").tag(false)
            }
            .pickerStyle(.segmented)

            if usesRecipe {
                if store.publishedRecipes.isEmpty {
                    Text("菜谱簿还是空的，请先在“菜谱”页添加菜谱。")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryInk)
                } else {
                    Picker("选择菜谱", selection: $selectedRecipeID) {
                        ForEach(store.publishedRecipes) { recipe in
                            Text("\(recipe.title) · \(recipe.category.title)")
                                .tag(Optional(recipe.id))
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            } else {
                TextField("想吃什么？例如：楼下的小笼包", text: $customDish)
            }
        } header: {
            Text("这一餐想吃什么")
        }
        .listRowBackground(AppTheme.surface)
    }

    private var noteSection: some View {
        Section {
            TextField("口味、份量或其他提醒", text: $note, axis: .vertical)
                .lineLimit(2...4)
        } header: {
            Text("给做饭的人留言")
        } footer: {
            Text("例如：少辣、汤汁多一点、晚上七点吃。")
        }
        .listRowBackground(AppTheme.surface)
    }

    private func loadExisting() {
        guard !hasLoadedExisting else { return }
        hasLoadedExisting = true

        if let existingRequest {
            if let recipeID = existingRequest.recipeID {
                usesRecipe = true
                selectedRecipeID = recipeID
            } else {
                usesRecipe = false
                customDish = existingRequest.customDish ?? ""
            }
            note = existingRequest.note
        }
    }

    private func save() {
        store.upsertMealRequest(
            date: date,
            slot: slot,
            recipeID: usesRecipe ? selectedRecipeID : nil,
            customDish: usesRecipe ? "" : customDish,
            note: note
        )
        dismiss()
    }
}

struct MemberMenuButton: View {
    @EnvironmentObject private var store: FamilyStore

    var body: some View {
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
                AvatarView(member: member, size: 44, isSelected: true)
            }
        }
    }
}
