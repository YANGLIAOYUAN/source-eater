import XCTest
@testable import SourceEaterCore

final class FamilyStoreTests: XCTestCase {
    @MainActor
    func testCreateFamilyGeneratesValidInviteCodeAndPersists() async throws {
        let (store, url) = try makeStore()

        store.createFamily(name: "测试家庭", nickname: "小源", emoji: "🧑🏻‍🍳")

        let family = try XCTUnwrap(store.family)
        XCTAssertEqual(family.name, "测试家庭")
        XCTAssertEqual(family.members.count, 1)
        XCTAssertEqual(family.activeMember?.name, "小源")
        XCTAssertEqual(family.inviteCode.count, 6)
        XCTAssertTrue(family.inviteCode.allSatisfy { $0.isNumber })

        let reloaded = FamilyStore(persistenceURL: url)
        XCTAssertEqual(reloaded.family?.inviteCode, family.inviteCode)
        XCTAssertEqual(reloaded.activeMember?.name, "小源")
    }

    @MainActor
    func testAddMemberAndSwitchIdentityPersists() async throws {
        let (store, url) = try makeStore()
        store.createFamily(name: "测试家庭", nickname: "我", emoji: "🧑🏻")

        store.addMember(name: "妈妈", emoji: "👩🏻", role: .adult)

        XCTAssertEqual(store.family?.members.count, 2)
        XCTAssertEqual(store.activeMember?.name, "妈妈")

        let reloaded = FamilyStore(persistenceURL: url)
        XCTAssertEqual(reloaded.family?.members.count, 2)
        XCTAssertEqual(reloaded.activeMember?.name, "妈妈")

        let owner = try XCTUnwrap(reloaded.family?.members.first)
        reloaded.setActiveMember(owner)
        XCTAssertEqual(reloaded.activeMember?.name, "我")
    }

    @MainActor
    func testMultipleMembersCanOrderTheSameMeal() async throws {
        let (store, _) = try makeStore()
        store.createFamily(name: "测试家庭", nickname: "我", emoji: "🧑🏻")
        let recipe = makeRecipe(title: "番茄鸡蛋")
        store.saveRecipe(recipe)
        let date = Date.now.startOfDay

        store.upsertMealRequest(
            date: date,
            slot: .dinner,
            recipeID: recipe.id,
            customDish: "",
            note: "少油"
        )
        store.addMember(name: "小满", emoji: "🧒🏻", role: .child)
        store.upsertMealRequest(
            date: date,
            slot: .dinner,
            recipeID: nil,
            customDish: "小笼包",
            note: "不要葱"
        )

        let requests = store.requests(on: date, slot: .dinner)
        XCTAssertEqual(requests.count, 2)
        XCTAssertEqual(requests.map { store.requestTitle($0) }, ["番茄鸡蛋", "小笼包"])
    }

    @MainActor
    func testUpdatingMealRequestDoesNotCreateDuplicate() async throws {
        let (store, _) = try makeStore()
        store.createFamily(name: "测试家庭", nickname: "我", emoji: "🧑🏻")
        let recipe = makeRecipe(title: "菌菇豆腐汤")
        store.saveRecipe(recipe)
        let date = Date.now.startOfDay

        store.upsertMealRequest(
            date: date,
            slot: .lunch,
            recipeID: recipe.id,
            customDish: "",
            note: "第一版"
        )
        store.upsertMealRequest(
            date: date,
            slot: .lunch,
            recipeID: nil,
            customDish: "牛肉面",
            note: "第二版"
        )

        let requests = store.requests(on: date, slot: .lunch)
        XCTAssertEqual(requests.count, 1)
        XCTAssertEqual(requests.first?.customDish, "牛肉面")
        XCTAssertEqual(requests.first?.note, "第二版")
        XCTAssertNil(requests.first?.recipeID)
    }

    @MainActor
    func testDeletingRecipePreservesReferencedMealName() async throws {
        let (store, _) = try makeStore()
        store.createFamily(name: "测试家庭", nickname: "我", emoji: "🧑🏻")
        let recipe = makeRecipe(title: "红烧排骨")
        store.saveRecipe(recipe)
        let date = Date.now.startOfDay

        store.upsertMealRequest(
            date: date,
            slot: .dinner,
            recipeID: recipe.id,
            customDish: "",
            note: ""
        )
        store.deleteRecipe(recipe)

        XCTAssertTrue(store.recipes.isEmpty)
        let request = try XCTUnwrap(store.request(on: date, slot: .dinner))
        XCTAssertNil(request.recipeID)
        XCTAssertEqual(store.requestTitle(request), "红烧排骨")
    }

    @MainActor
    func testRemoveMealRequestOnlyRemovesActiveMemberForSelectedMeal() async throws {
        let (store, _) = try makeStore()
        store.createFamily(name: "测试家庭", nickname: "我", emoji: "🧑🏻")
        let date = Date.now.startOfDay

        store.upsertMealRequest(
            date: date,
            slot: .breakfast,
            recipeID: nil,
            customDish: "豆浆油条",
            note: ""
        )
        store.upsertMealRequest(
            date: date,
            slot: .lunch,
            recipeID: nil,
            customDish: "炒饭",
            note: ""
        )

        store.removeMealRequest(on: date, slot: .breakfast)

        XCTAssertNil(store.request(on: date, slot: .breakfast))
        XCTAssertNotNil(store.request(on: date, slot: .lunch))
    }

    @MainActor
    func testNextOrderTargetUsesTomorrowBreakfastAfterDinner() async throws {
        let (store, _) = try makeStore()
        let calendar = Calendar.current
        let day = Date.now.startOfDay

        let morning = try XCTUnwrap(
            calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day)
        )
        let afternoon = try XCTUnwrap(
            calendar.date(bySettingHour: 13, minute: 0, second: 0, of: day)
        )
        let lateNight = try XCTUnwrap(
            calendar.date(bySettingHour: 20, minute: 0, second: 0, of: day)
        )

        XCTAssertEqual(store.nextOrderTarget(after: morning).slot, .breakfast)
        XCTAssertEqual(store.nextOrderTarget(after: afternoon).slot, .dinner)

        let lateTarget = store.nextOrderTarget(after: lateNight)
        XCTAssertEqual(lateTarget.slot, .breakfast)
        XCTAssertEqual(lateTarget.date, day.dayOffset(1))
    }

    @MainActor
    func testClearAllDataReturnsStoreToEmptyState() async throws {
        let (store, _) = try makeStore()
        store.loadDemo()
        XCTAssertNotNil(store.family)
        XCTAssertFalse(store.recipes.isEmpty)

        store.clearAllData()

        XCTAssertNil(store.family)
        XCTAssertTrue(store.recipes.isEmpty)
        XCTAssertTrue(store.requests.isEmpty)
    }

    @MainActor
    func testPersistenceFailureIsReported() async {
        let invalidURL = URL(fileURLWithPath: "/dev/null/family.json")
        let store = FamilyStore(persistenceURL: invalidURL)

        store.createFamily(name: "测试家庭", nickname: "我", emoji: "🧑🏻")

        XCTAssertNotNil(store.saveFailureMessage)
        store.dismissSaveFailure()
        XCTAssertNil(store.saveFailureMessage)
    }

    @MainActor
    func testCorruptPersistenceFileIsBackedUpAndReported() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("SourceEaterCorruptTests", isDirectory: true)
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        let url = directory.appendingPathComponent("family.json")
        try Data("not valid json".utf8).write(to: url)

        let store = FamilyStore(persistenceURL: url)

        XCTAssertNil(store.family)
        XCTAssertNotNil(store.saveFailureMessage)
        let backups = try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        ).filter { $0.lastPathComponent.hasPrefix("family.corrupt-") }
        XCTAssertEqual(backups.count, 1)
    }

    @MainActor
    private func makeStore() throws -> (FamilyStore, URL) {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("SourceEaterTests", isDirectory: true)
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        let url = directory.appendingPathComponent("family.json")
        return (FamilyStore(persistenceURL: url), url)
    }

    private func makeRecipe(title: String) -> Recipe {
        Recipe(
            id: UUID(),
            title: title,
            summary: "测试菜谱",
            category: .homeCooking,
            durationMinutes: 20,
            servings: 2,
            difficulty: .easy,
            ingredients: [Ingredient(name: "食材", amount: "适量")],
            steps: [CookingStep(instruction: "完成", durationMinutes: nil)],
            tags: ["测试"],
            imageData: nil,
            authorID: nil,
            createdAt: .now,
            isFavorite: false
        )
    }
}
