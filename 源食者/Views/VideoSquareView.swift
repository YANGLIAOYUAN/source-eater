import AVKit
import PhotosUI
import SwiftUI

enum VideoFeedScope: String, CaseIterable, Identifiable {
    case discover
    case family
    case mine

    var id: String { rawValue }

    var title: String {
        switch self {
        case .discover: "发现"
        case .family: "家庭"
        case .mine: "我的"
        }
    }
}

struct VideoSquareView: View {
    @EnvironmentObject private var store: FamilyStore

    @State private var scope: VideoFeedScope = .discover
    @State private var showEditor = false

    private var videos: [CookingVideo] {
        switch scope {
        case .discover:
            store.publicVideos()
        case .family:
            store.familyVisibleVideos()
        case .mine:
            store.myVideos()
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                LazyVStack(spacing: 18) {
                    header
                    scopePicker

                    if videos.isEmpty {
                        emptyState
                    } else {
                        ForEach(videos) { video in
                            VideoFeedCard(
                                video: video,
                                height: max(470, min(610, proxy.size.height * 0.72))
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .background(AppTheme.night.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showEditor) {
            VideoEditorView()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                KickerLabel(text: "SOURCE TV", color: AppTheme.orange)
                Text("看见家的手艺")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("过程、烟火气和刚刚出锅的那一刻")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.62))
            }

            Spacer()

            Button {
                showEditor = true
            } label: {
                Image(systemName: "video.badge.plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(AppTheme.red)
                    .clipShape(Circle())
                    .overlay(alignment: .bottomTrailing) {
                        Circle()
                            .fill(AppTheme.orange)
                            .frame(width: 13, height: 13)
                            .overlay {
                                Circle().stroke(AppTheme.night, lineWidth: 2)
                            }
                    }
            }
            .accessibilityLabel("发布做菜视频")
        }
    }

    private var scopePicker: some View {
        HStack(spacing: 8) {
            ForEach(VideoFeedScope.allCases) { item in
                Button {
                    withAnimation(.snappy(duration: 0.25)) {
                        scope = item
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(item.title)
                        Text("\(count(for: item))")
                            .font(.caption2.weight(.black))
                            .foregroundStyle(scope == item ? AppTheme.ink : Color.white.opacity(0.55))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                scope == item
                                    ? AnyShapeStyle(AppTheme.surface)
                                    : AnyShapeStyle(Color.white.opacity(0.10))
                            )
                            .clipShape(Capsule())
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(scope == item ? AppTheme.ink : Color.white.opacity(0.72))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(scope == item ? AppTheme.surface : Color.white.opacity(0.06))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: scope == .mine ? "lock.rectangle.stack" : "play.rectangle")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppTheme.orange)
                .frame(width: 74, height: 74)
                .background(.white.opacity(0.08))
                .clipShape(Circle())

            Text(emptyTitle)
                .font(.headline.weight(.black))
                .foregroundStyle(.white)

            Text(emptyMessage)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.60))
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            Button("发布第一条做菜视频") {
                showEditor = true
            }
            .font(.subheadline.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(AppTheme.red)
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }

    private var emptyTitle: String {
        switch scope {
        case .discover: "发现页还很安静"
        case .family: "家里还没有家庭可见的视频"
        case .mine: "你的空间还是空的"
        }
    }

    private var emptyMessage: String {
        switch scope {
        case .discover: "发布一段公开做菜视频，让更多人看见家的味道。"
        case .family: "发布时选择“仅家庭”，只有家人能一起看。"
        case .mine: "私密视频只保存在这里，只有你自己能查看。"
        }
    }

    private func count(for item: VideoFeedScope) -> Int {
        switch item {
        case .discover: store.publicVideos().count
        case .family: store.familyVisibleVideos().count
        case .mine: store.myVideos().count
        }
    }
}

private struct VideoFeedCard: View {
    @EnvironmentObject private var store: FamilyStore

    let video: CookingVideo
    let height: CGFloat

    @State private var player: AVPlayer?
    @State private var showDeleteConfirmation = false

    private var member: FamilyMember? {
        store.member(id: video.memberID)
    }

    private var linkedRecipe: Recipe? {
        store.recipe(id: video.recipeID)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            media

            LinearGradient(
                colors: [.clear, .black.opacity(0.12), .black.opacity(0.90)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    if let member {
                        AvatarView(member: member, size: 39, isSelected: true)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text(member?.name ?? "家人")
                            .font(.subheadline.weight(.black))
                        Text(video.createdAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.62))
                    }

                    Spacer()

                    VisibilityBadge(visibility: video.visibility)
                }

                Spacer()

                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 7) {
                        if let linkedRecipe {
                            KitchenStamp(text: linkedRecipe.category.title)
                        }

                        Text(video.title)
                            .font(.system(size: 25, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        if !video.caption.isEmpty {
                            Text(video.caption)
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.78))
                                .lineSpacing(3)
                                .lineLimit(3)
                        }

                        if let linkedRecipe {
                            NavigationLink {
                                RecipeDetailView(recipeID: linkedRecipe.id)
                            } label: {
                                Label("查看关联菜谱 · \(linkedRecipe.title)", systemImage: "book.pages.fill")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(.white.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Spacer(minLength: 0)

                    if video.memberID == store.activeMember?.id {
                        Menu {
                            Button(role: .destructive) {
                                showDeleteConfirmation = true
                            } label: {
                                Label("删除视频", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 42)
                                .background(.black.opacity(0.35))
                                .clipShape(Circle())
                        }
                    }
                }
            }
            .padding(18)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(.white.opacity(0.11), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.32), radius: 24, y: 14)
        .onAppear {
            if let url = store.videoURL(for: video) {
                player = AVPlayer(url: url)
            }
        }
        .onDisappear {
            player?.pause()
        }
        .confirmationDialog(
            "删除这段做菜视频？",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("删除视频", role: .destructive) {
                store.deleteVideo(video)
            }
        } message: {
            Text("视频文件会从本机移除，此操作无法撤销。")
        }
    }

    @ViewBuilder
    private var media: some View {
        if let player {
            VideoPlayer(player: player)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
        } else {
            ZStack {
                LinearGradient(
                    colors: linkedRecipe.map { AppTheme.categoryGradient($0.category) }
                        ?? [AppTheme.ink, AppTheme.accentDeep, AppTheme.orange],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                StripePattern()
                    .stroke(.white.opacity(0.09), lineWidth: 18)
                    .rotationEffect(.degrees(-18))

                Image(systemName: linkedRecipe?.category.systemImage ?? "fork.knife")
                    .font(.system(size: 82, weight: .thin))
                    .foregroundStyle(.white.opacity(0.24))

                if let duration = video.durationSeconds {
                    VStack {
                        HStack {
                            Spacer()
                            Label("\(duration) 秒", systemImage: "play.fill")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.black.opacity(0.34))
                                .clipShape(Capsule())
                        }
                        Spacer()
                    }
                    .padding(16)
                }
            }
        }
    }
}

struct VideoEditorView: View {
    @EnvironmentObject private var store: FamilyStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var caption = ""
    @State private var visibility: ContentVisibility = .publicFeed
    @State private var linkedRecipeID: UUID?
    @State private var selectedVideo: PhotosPickerItem?
    @State private var videoData: Data?
    @State private var previewPlayer: AVPlayer?
    @State private var isLoadingVideo = false
    @State private var validationMessage: String?

    private var canPublish: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        videoData != nil &&
        !isLoadingVideo
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    videoSection
                    copySection
                    audienceSection
                    recipeSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 118)
            }
            .scrollIndicators(.hidden)
            .background(AppTheme.background)
            .navigationTitle("发布做菜视频")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                publishBar
            }
            .onChange(of: selectedVideo) { _, item in
                loadVideo(item)
            }
            .alert(
                "还差一步",
                isPresented: Binding(
                    get: { validationMessage != nil },
                    set: { if !$0 { validationMessage = nil } }
                )
            ) {
                Button("知道了") {
                    validationMessage = nil
                }
            } message: {
                Text(validationMessage ?? "")
            }
        }
    }

    private var videoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("视频内容")
                    .font(.headline.weight(.black))
                Spacer()
                Text("必选")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AppTheme.red)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(AppTheme.accentSoft)
                    .clipShape(Capsule())
            }

            ZStack {
                if let previewPlayer {
                    VideoPlayer(player: previewPlayer)
                } else {
                    LinearGradient(
                        colors: [AppTheme.ink, AppTheme.accentDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    StripePattern()
                        .stroke(.white.opacity(0.10), lineWidth: 16)
                        .rotationEffect(.degrees(-18))

                    VStack(spacing: 12) {
                        Image(systemName: "video.badge.plus")
                            .font(.system(size: 42, weight: .medium))
                        Text("从相册选择一段做菜视频")
                            .font(.subheadline.weight(.bold))
                        Text("支持相册中的视频文件")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.62))
                    }
                    .foregroundStyle(.white)
                }

                if isLoadingVideo {
                    Color.black.opacity(0.42)
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.2)
                }
            }
            .frame(height: 330)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(alignment: .bottomTrailing) {
                PhotosPicker(
                    selection: $selectedVideo,
                    matching: .videos,
                    photoLibrary: .shared()
                ) {
                    Label(videoData == nil ? "选择视频" : "更换视频", systemImage: "photo.on.rectangle.angled")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(AppTheme.red)
                        .clipShape(Capsule())
                }
                .padding(14)
            }
        }
    }

    private var copySection: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("说点什么")
                .font(.headline.weight(.black))

            EditorFieldSurface {
                TextField("给视频起个标题", text: $title)
                    .font(.headline)

                Divider()

                TextField("补充做法、口味或当时的故事", text: $caption, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
    }

    private var audienceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("谁可以看到")
                    .font(.headline.weight(.black))
                Text("发布后仍可在“我的”中管理自己的视频")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            ForEach(ContentVisibility.allCases) { option in
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        visibility = option
                    }
                } label: {
                    HStack(spacing: 13) {
                        Image(systemName: option.systemImage)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(visibility == option ? Color.white : optionColor(option))
                            .frame(width: 42, height: 42)
                            .background(visibility == option ? optionColor(option) : optionColor(option).opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.shortTitle)
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(AppTheme.ink)
                            Text(option.explanation)
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryInk)
                        }

                        Spacer()

                        Image(systemName: visibility == option ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(visibility == option ? optionColor(option) : AppTheme.line)
                    }
                    .padding(12)
                    .background(
                        visibility == option
                            ? optionColor(option).opacity(0.08)
                            : AppTheme.surface
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(
                                visibility == option ? optionColor(option).opacity(0.42) : AppTheme.line,
                                lineWidth: 1
                            )
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var recipeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("关联一道菜谱")
                .font(.headline.weight(.black))

            Menu {
                Button("不关联") {
                    linkedRecipeID = nil
                }

                ForEach(store.publishedRecipes) { recipe in
                    Button(recipe.title) {
                        linkedRecipeID = recipe.id
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "book.pages.fill")
                        .foregroundStyle(AppTheme.herbs)

                    Text(store.recipe(id: linkedRecipeID)?.title ?? "选择菜谱（可选）")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.ink)

                    Spacer()

                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.secondaryInk)
                }
                .padding(15)
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .stroke(AppTheme.line, lineWidth: 1)
                }
            }
        }
    }

    private var publishBar: some View {
        VStack(spacing: 8) {
            if visibility == .privateOnly {
                Label("将发布到“我的”，只有你能查看", systemImage: "lock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Button {
                publish()
            } label: {
                HStack(spacing: 9) {
                    if isLoadingVideo {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "paperplane.fill")
                    }

                    Text(visibility == .privateOnly ? "仅自己可见发布" : "发布 · \(visibility.title)")
                }
                .font(.headline.weight(.black))
            }
            .buttonStyle(
                FilledCapsuleButtonStyle(
                    color: AppTheme.red,
                    highlight: AppTheme.orange
                )
            )
            .disabled(!canPublish)
            .opacity(canPublish ? 1 : 0.46)
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }

    private func optionColor(_ option: ContentVisibility) -> Color {
        switch option {
        case .publicFeed: AppTheme.orange
        case .family: AppTheme.herbs
        case .privateOnly: AppTheme.ink
        }
    }

    private func loadVideo(_ item: PhotosPickerItem?) {
        guard let item else { return }
        isLoadingVideo = true
        validationMessage = nil

        Task { @MainActor in
            defer { isLoadingVideo = false }
            guard let data = try? await item.loadTransferable(type: Data.self),
                  !data.isEmpty else {
                validationMessage = "无法读取这段视频，请换一个视频文件再试。"
                return
            }

            videoData = data

            let previewURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("source-eater-preview-\(UUID().uuidString).mov")
            do {
                try data.write(to: previewURL, options: .atomic)
                previewPlayer = AVPlayer(url: previewURL)
            } catch {
                previewPlayer = nil
            }
        }
    }

    private func publish() {
        guard let member = store.activeMember else {
            validationMessage = "请先选择当前家庭成员。"
            return
        }
        guard let videoData else {
            validationMessage = "做菜视频是必选项，请先从相册选择视频。"
            return
        }
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            validationMessage = "请给视频填写标题。"
            return
        }

        let video = CookingVideo(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            caption: caption.trimmingCharacters(in: .whitespacesAndNewlines),
            memberID: member.id,
            visibility: visibility,
            recipeID: linkedRecipeID,
            createdAt: .now,
            videoFileName: nil,
            durationSeconds: nil
        )

        if store.publishVideo(video, videoData: videoData) {
            dismiss()
        } else {
            validationMessage = store.alertMessage ?? "视频发布失败，请稍后重试。"
        }
    }
}

private struct EditorFieldSurface<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            content
        }
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppTheme.line, lineWidth: 1)
        }
    }
}
