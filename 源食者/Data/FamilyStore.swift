import Foundation
import SwiftUI

@MainActor
final class FamilyStore: ObservableObject {
    @Published private(set) var snapshot: FamilySnapshot
    @Published private(set) var saveFailureMessage: String?
    @Published private(set) var validationMessage: String?

    private let persistenceURL: URL
    private let videoDirectoryURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(persistenceURL: URL? = nil, videoDirectoryURL: URL? = nil) {
        let url = persistenceURL ?? Self.defaultPersistenceURL
        self.persistenceURL = url
        self.videoDirectoryURL = videoDirectoryURL
            ?? url.deletingLastPathComponent().appendingPathComponent("Videos", isDirectory: true)

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder

        if FileManager.default.fileExists(atPath: url.path) {
            do {
                let data = try Data(contentsOf: url)
                snapshot = try decoder.decode(FamilySnapshot.self, from: data)
            } catch {
                snapshot = .empty
                saveFailureMessage = "本地家庭数据无法读取，已保留损坏文件并创建新的空数据。"
                let backupURL = url.deletingLastPathComponent()
                    .appendingPathComponent("family.corrupt-\(UUID().uuidString).json")
                try? FileManager.default.copyItem(at: url, to: backupURL)
            }
        } else {
            snapshot = .empty
        }
    }

    var family: FamilyGroup? { snapshot.family }
    var recipes: [Recipe] { snapshot.recipes }
    var publishedRecipes: [Recipe] { recipes.filter(\.isPublished) }
    var draftRecipes: [Recipe] { recipes.filter { !$0.isPublished } }
    var requests: [MealRequest] { snapshot.mealRequests }
    var videos: [CookingVideo] { snapshot.videos }
    var activeMember: FamilyMember? { snapshot.family?.activeMember }

    var favoriteRecipes: [Recipe] {
        publishedRecipes.filter { $0.isFavorite }
    }

    var alertMessage: String? {
        saveFailureMessage ?? validationMessage
    }

    var alertTitle: String {
        saveFailureMessage == nil ? "还差一步" : "数据保存失败"
    }

    func member(id: UUID?) -> FamilyMember? {
        guard let id else { return nil }
        return snapshot.family?.members.first { $0.id == id }
    }

    func recipe(id: UUID?) -> Recipe? {
        guard let id else { return nil }
        return recipes.first { $0.id == id }
    }

    func request(
        on date: Date,
        slot: MealSlot,
        memberID: UUID? = nil
    ) -> MealRequest? {
        let targetMemberID = memberID ?? activeMember?.id
        return requests.first {
            $0.memberID == targetMemberID &&
            $0.slot == slot &&
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    func requests(on date: Date, slot: MealSlot) -> [MealRequest] {
        requests
            .filter {
                $0.slot == slot &&
                Calendar.current.isDate($0.date, inSameDayAs: date)
            }
            .sorted { lhs, rhs in
                let lhsIndex = family?.members.firstIndex { $0.id == lhs.memberID } ?? 0
                let rhsIndex = family?.members.firstIndex { $0.id == rhs.memberID } ?? 0
                return lhsIndex < rhsIndex
            }
    }

    func requestTitle(_ request: MealRequest) -> String {
        if let recipe = recipe(id: request.recipeID) {
            return recipe.title
        }
        if let customDish = request.customDish, !customDish.isEmpty {
            return customDish
        }
        return "还没想好"
    }

    func createFamily(name: String, nickname: String, emoji: String) {
        let owner = FamilyMember(
            id: UUID(),
            name: nickname.trimmingCharacters(in: .whitespacesAndNewlines),
            emoji: emoji,
            role: .owner,
            colorIndex: 0,
            joinedAt: .now
        )
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        snapshot = FamilySnapshot(
            family: FamilyGroup(
                id: UUID(),
                name: cleanName.isEmpty ? "我们的小家" : cleanName,
                inviteCode: Self.makeInviteCode(),
                createdAt: .now,
                members: [owner],
                activeMemberID: owner.id
            ),
            recipes: [],
            mealRequests: [],
            videos: []
        )
        persist()
    }

    func loadDemo() {
        snapshot = .demo()
        persist()
    }

    func joinFamily(code: String, nickname: String, emoji: String) {
        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let member = FamilyMember(
            id: UUID(),
            name: nickname.trimmingCharacters(in: .whitespacesAndNewlines),
            emoji: emoji,
            role: .adult,
            colorIndex: 1,
            joinedAt: .now
        )
        let family = FamilyGroup(
            id: UUID(),
            name: "共享小食堂",
            inviteCode: trimmedCode,
            createdAt: .now,
            members: [member],
            activeMemberID: member.id
        )
        snapshot = FamilySnapshot(family: family, recipes: [], mealRequests: [], videos: [])
        persist()
    }

    func addMember(name: String, emoji: String, role: FamilyRole = .adult) {
        guard var family = snapshot.family else { return }
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }

        let member = FamilyMember(
            id: UUID(),
            name: cleanName,
            emoji: emoji,
            role: role,
            colorIndex: family.members.count,
            joinedAt: .now
        )
        family.members.append(member)
        family.activeMemberID = member.id
        snapshot.family = family
        persist()
    }

    func setActiveMember(_ member: FamilyMember) {
        guard var family = snapshot.family,
              family.members.contains(where: { $0.id == member.id }) else { return }
        family.activeMemberID = member.id
        snapshot.family = family
        persist()
    }

    @discardableResult
    func saveRecipe(_ recipe: Recipe) -> Bool {
        let cleanTitle = recipe.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            validationMessage = "请先填写菜名，再保存菜谱。"
            return false
        }
        guard !recipe.isPublished || recipe.hasCookingSteps else {
            validationMessage = "发布到家庭菜谱前，请至少写清楚一个做法步骤。也可以先存为草稿。"
            return false
        }

        if let index = snapshot.recipes.firstIndex(where: { $0.id == recipe.id }) {
            snapshot.recipes[index] = recipe
        } else {
            snapshot.recipes.insert(recipe, at: 0)
        }
        persist()
        return saveFailureMessage == nil
    }

    func toggleFavorite(_ recipe: Recipe) {
        guard let index = snapshot.recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        snapshot.recipes[index].isFavorite.toggle()
        persist()
    }

    func deleteRecipe(_ recipe: Recipe) {
        for index in snapshot.mealRequests.indices where snapshot.mealRequests[index].recipeID == recipe.id {
            snapshot.mealRequests[index].recipeID = nil
            snapshot.mealRequests[index].customDish = recipe.title
        }
        snapshot.recipes.removeAll { $0.id == recipe.id }
        persist()
    }

    func visibleVideos(for memberID: UUID? = nil) -> [CookingVideo] {
        let viewerID = memberID ?? activeMember?.id
        return videos
            .filter { video in
                switch video.visibility {
                case .publicFeed:
                    return true
                case .family:
                    return family?.members.contains { $0.id == viewerID } == true
                case .privateOnly:
                    return video.memberID == viewerID
                }
            }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func publicVideos() -> [CookingVideo] {
        visibleVideos().filter { $0.visibility == .publicFeed }
    }

    func familyVisibleVideos() -> [CookingVideo] {
        visibleVideos().filter { $0.visibility == .family }
    }

    func myVideos() -> [CookingVideo] {
        guard let memberID = activeMember?.id else { return [] }
        return visibleVideos()
            .filter { $0.memberID == memberID }
    }

    @discardableResult
    func publishVideo(_ video: CookingVideo, videoData: Data?) -> Bool {
        guard !video.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            validationMessage = "请给这段做菜视频起一个标题。"
            return false
        }

        var savedVideo = video
        if let videoData {
            let fileName = "\(video.id.uuidString).mov"
            let destination = videoDirectoryURL.appendingPathComponent(fileName)
            do {
                try FileManager.default.createDirectory(
                    at: videoDirectoryURL,
                    withIntermediateDirectories: true
                )
                try videoData.write(to: destination, options: .atomic)
                savedVideo.videoFileName = fileName
            } catch {
                print("源食者视频保存失败：\(error.localizedDescription)")
                saveFailureMessage = "视频没有成功保存到本机，请检查存储空间后重试。"
                return false
            }
        }

        snapshot.videos.insert(savedVideo, at: 0)
        persist()
        return saveFailureMessage == nil
    }

    func videoURL(for video: CookingVideo) -> URL? {
        guard let fileName = video.videoFileName, !fileName.isEmpty else { return nil }
        let url = videoDirectoryURL.appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func deleteVideo(_ video: CookingVideo) {
        if let url = videoURL(for: video) {
            try? FileManager.default.removeItem(at: url)
        }
        snapshot.videos.removeAll { $0.id == video.id }
        persist()
    }

    func upsertMealRequest(
        date: Date,
        slot: MealSlot,
        recipeID: UUID?,
        customDish: String,
        note: String
    ) {
        guard let member = activeMember else { return }
        let trimmedDish = customDish.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if let index = snapshot.mealRequests.firstIndex(where: {
            $0.memberID == member.id &&
            $0.slot == slot &&
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }) {
            snapshot.mealRequests[index].date = date.startOfDay
            snapshot.mealRequests[index].recipeID = recipeID
            snapshot.mealRequests[index].customDish = recipeID == nil ? trimmedDish : nil
            snapshot.mealRequests[index].note = trimmedNote
        } else {
            snapshot.mealRequests.append(
                MealRequest(
                    id: UUID(),
                    date: date.startOfDay,
                    slot: slot,
                    memberID: member.id,
                    recipeID: recipeID,
                    customDish: recipeID == nil ? trimmedDish : nil,
                    note: trimmedNote,
                    createdAt: .now
                )
            )
        }
        persist()
    }

    func removeMealRequest(on date: Date, slot: MealSlot) {
        guard let member = activeMember else { return }
        snapshot.mealRequests.removeAll {
            $0.memberID == member.id &&
            $0.slot == slot &&
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
        persist()
    }

    func clearAllData() {
        snapshot = .empty
        try? FileManager.default.removeItem(at: videoDirectoryURL)
        persist()
    }

    func dismissSaveFailure() {
        saveFailureMessage = nil
    }

    func dismissValidationMessage() {
        validationMessage = nil
    }

    func dismissAlert() {
        saveFailureMessage = nil
        validationMessage = nil
    }

    func nextMeal(on date: Date = .now) -> MealSlot? {
        let hour = Calendar.current.component(.hour, from: date)
        return MealSlot.allCases.first { $0.suggestedHour > hour } ?? .dinner
    }

    func nextOrderTarget(after date: Date = .now) -> MealOrderTarget {
        let hour = Calendar.current.component(.hour, from: date)
        if hour >= 19 {
            return MealOrderTarget(date: date.dayOffset(1), slot: .breakfast)
        }
        let slot = MealSlot.allCases.first { $0.suggestedHour > hour } ?? .dinner
        return MealOrderTarget(date: date.startOfDay, slot: slot)
    }

    private func persist() {
        do {
            let directory = persistenceURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
            let data = try encoder.encode(snapshot)
            try data.write(to: persistenceURL, options: .atomic)
            saveFailureMessage = nil
            validationMessage = nil
        } catch {
            print("源食者数据保存失败：\(error.localizedDescription)")
            saveFailureMessage = "数据没有成功保存到本机，请检查存储空间后重试。"
        }
    }

    private static var defaultPersistenceURL: URL {
        let support = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory
        return support
            .appendingPathComponent("SourceEater", isDirectory: true)
            .appendingPathComponent("family.json")
    }

    private static func makeInviteCode() -> String {
        String(format: "%06d", Int.random(in: 100_000...999_999))
    }
}
