import SwiftUI
import UIKit

struct FamilyView: View {
    @EnvironmentObject private var store: FamilyStore

    @State private var showAddMember = false
    @State private var showClearConfirmation = false
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                familyCard
                memberSection
                statsSection
                localDataSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .appScreen()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAddMember) {
            AddMemberView()
        }
        .confirmationDialog(
            "清空当前家庭数据？",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("清空并返回欢迎页", role: .destructive) {
                store.clearAllData()
            }
        } message: {
            Text("家庭码、菜谱、点餐记录和做菜视频都会从本机移除。")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text("我们的家庭")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                Text("\(store.family?.members.count ?? 0) 位家人，一起决定每天吃什么")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Spacer()

            AppLogo(size: 48)
        }
    }

    private var familyCard: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text(store.family?.name ?? "家庭")
                    .font(.system(size: 25, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("家人的专属餐桌")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.72))
            }

            VStack(spacing: 7) {
                Text("家庭码")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.67))

                Text(formattedCode)
                    .font(.system(size: 34, weight: .bold, design: .monospaced))
                    .tracking(4)
                    .foregroundStyle(.white)

                Text("家人用这个数字识别你们的小食堂")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.62))
            }

            HStack(spacing: 10) {
                Button {
                    UIPasteboard.general.string = store.family?.inviteCode
                    withAnimation(.easeInOut(duration: 0.2)) {
                        copied = true
                    }
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        withAnimation {
                            copied = false
                        }
                    }
                } label: {
                    Label(copied ? "已复制" : "复制家庭码", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.white)
                        .clipShape(Capsule())
                }

                ShareLink(
                    item: inviteMessage,
                    subject: Text("加入\(store.family?.name ?? "我们的家庭")"),
                    message: Text("打开源食者后输入家庭码，就能加入我们的餐桌。")
                ) {
                    Label("邀请家人", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.white.opacity(0.16))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(22)
        .background(
            ZStack {
                LinearGradient(
                    colors: [AppTheme.night, AppTheme.accentDeep, AppTheme.red],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                StripePattern()
                    .stroke(.white.opacity(0.08), lineWidth: 14)
                    .rotationEffect(.degrees(-18))
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.13), lineWidth: 1)
        }
        .shadow(color: AppTheme.accent.opacity(0.18), radius: 20, y: 12)
    }

    private var formattedCode: String {
        guard let code = store.family?.inviteCode else { return "000 000" }
        return "\(code.prefix(3)) \(code.suffix(3))"
    }

    private var inviteMessage: String {
        """
        来加入「\(store.family?.name ?? "我们的家庭")」的家庭菜谱吧！
        家庭码：\(store.family?.inviteCode ?? "")
        """
    }

    private var memberSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeading(
                title: "家庭成员",
                subtitle: "点头像即可切换当前点餐身份",
                actionTitle: "邀请加入"
            ) {
                showAddMember = true
            }

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 140), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(store.family?.members ?? []) { member in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            store.setActiveMember(member)
                        }
                    } label: {
                        HStack(spacing: 11) {
                            AvatarView(
                                member: member,
                                size: 43,
                                isSelected: member.id == store.activeMember?.id
                            )

                            VStack(alignment: .leading, spacing: 3) {
                                Text(member.name)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(AppTheme.ink)
                                    .lineLimit(1)

                                Text(
                                    member.id == store.activeMember?.id
                                        ? "当前身份"
                                        : member.role.title
                                )
                                .font(.caption2)
                                .foregroundStyle(
                                    member.id == store.activeMember?.id
                                        ? AppTheme.accent
                                        : AppTheme.secondaryInk
                                )
                            }

                            Spacer(minLength: 0)
                        }
                        .padding(11)
                        .background(
                            member.id == store.activeMember?.id
                                ? AppTheme.accentSoft.opacity(0.42)
                                : AppTheme.surface
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 17, style: .continuous)
                                .stroke(AppTheme.line, lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    showAddMember = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "person.badge.plus")
                            .font(.headline)
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 43, height: 43)
                            .background(AppTheme.accentSoft.opacity(0.46))
                            .clipShape(Circle())

                        Text("添加家人")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryInk)

                        Spacer(minLength: 0)
                    }
                    .padding(11)
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 17, style: .continuous)
                            .strokeBorder(
                                AppTheme.line,
                                style: StrokeStyle(lineWidth: 1, dash: [5, 5])
                            )
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var statsSection: some View {
        HStack(spacing: 12) {
            FamilyStat(
                symbol: "book.closed.fill",
                value: "\(store.publishedRecipes.count)",
                label: "道已发布菜谱"
            )
            FamilyStat(
                symbol: "play.rectangle.fill",
                value: "\(store.visibleVideos().count)",
                label: "段可见视频"
            )
            FamilyStat(
                symbol: "calendar.badge.checkmark",
                value: "\(store.requests.count)",
                label: "个点餐心愿"
            )
        }
    }

    private var localDataSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            SectionHeading(
                title: "关于当前版本",
                subtitle: "可立即在 iPhone 上体验完整菜谱与点餐流程"
            )

            VStack(alignment: .leading, spacing: 13) {
                Label {
                    Text("菜谱、点餐和视频都保存在这台设备上。公开、仅家庭、仅自己三种视频权限已在本地生效；真实跨设备共享需要接入 CloudKit 或服务端。")
                } icon: {
                    Image(systemName: "icloud.slash")
                        .foregroundStyle(AppTheme.gold)
                }
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryInk)
                .lineSpacing(3)

                Divider()

                Button(role: .destructive) {
                    showClearConfirmation = true
                } label: {
                    Label("清空本机家庭数据", systemImage: "trash")
                        .font(.subheadline.weight(.semibold))
                }
            }
            .cardSurface()
        }
    }
}

private struct FamilyStat: View {
    let symbol: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: symbol)
                .font(.caption)
                .foregroundStyle(AppTheme.accent)

            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.ink)

            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryInk)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(AppTheme.line, lineWidth: 1)
        }
    }
}

private struct AddMemberView: View {
    @EnvironmentObject private var store: FamilyStore
    @Environment(\.dismiss) private var dismiss

    @State private var code = ""
    @State private var name = ""
    @State private var emoji = "👩🏻"
    @State private var role: FamilyRole = .adult
    @State private var showCodeError = false

    private let emojis = ["👩🏻", "👨🏻", "🧑🏻", "🧒🏻", "👧🏻", "👵🏻", "👴🏻"]

    private var canJoin: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 10) {
                        AppLogo(size: 58)

                        Text("加入「\(store.family?.name ?? "家庭")」")
                            .font(.headline)
                            .foregroundStyle(AppTheme.ink)

                        Text("输入家人分享的 6 位家庭码")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryInk)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .listRowBackground(AppTheme.surface)

                Section("家庭码") {
                    TextField("000000", text: $code)
                        .keyboardType(.numberPad)
                        .font(.system(size: 25, weight: .bold, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .onChange(of: code) { _, value in
                            code = String(value.filter { $0.isNumber }.prefix(6))
                            showCodeError = false
                        }

                    if showCodeError {
                        Text("家庭码不正确，请向家人确认。")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .listRowBackground(AppTheme.surface)

                Section("你的信息") {
                    TextField("家人怎么称呼你", text: $name)

                    Picker("家庭角色", selection: $role) {
                        Text("家庭成员").tag(FamilyRole.adult)
                        Text("小朋友").tag(FamilyRole.child)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("头像")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryInk)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                            ForEach(emojis, id: \.self) { option in
                                Button(option) {
                                    emoji = option
                                }
                                .font(.system(size: 23))
                                .frame(height: 40)
                                .background(
                                    emoji == option
                                        ? AppTheme.accentSoft
                                        : AppTheme.background
                                )
                                .clipShape(Circle())
                            }
                        }
                    }
                }
                .listRowBackground(AppTheme.surface)

                Section {
                    Button {
                        join()
                    } label: {
                        Text("确认加入")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(!canJoin)

                    Text("本地体验版会在当前设备内添加该成员。接入云端同步后，同一家庭码会连接家人的真实设备。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryInk)
                        .lineSpacing(3)
                }
                .listRowBackground(AppTheme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("邀请家人")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private func join() {
        guard code == store.family?.inviteCode else {
            showCodeError = true
            return
        }
        store.addMember(name: name, emoji: emoji, role: role)
        dismiss()
    }
}
