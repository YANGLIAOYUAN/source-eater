import Foundation

struct FamilyGroup: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var inviteCode: String
    var createdAt: Date
    var members: [FamilyMember]
    var activeMemberID: UUID?

    var activeMember: FamilyMember? {
        guard let activeMemberID else { return members.first }
        return members.first { $0.id == activeMemberID } ?? members.first
    }
}

struct FamilyMember: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var emoji: String
    var role: FamilyRole
    var colorIndex: Int
    var joinedAt: Date
}

enum FamilyRole: String, Codable, CaseIterable, Hashable, Identifiable {
    case owner
    case adult
    case child

    var id: String { rawValue }

    var title: String {
        switch self {
        case .owner: "创建者"
        case .adult: "家庭成员"
        case .child: "小朋友"
        }
    }
}

struct Recipe: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var summary: String
    var category: RecipeCategory
    var durationMinutes: Int
    var servings: Int
    var difficulty: RecipeDifficulty
    var ingredients: [Ingredient]
    var steps: [CookingStep]
    var tags: [String]
    var imageData: Data?
    var authorID: UUID?
    var createdAt: Date
    var isFavorite: Bool
}

struct Ingredient: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var name: String
    var amount: String
}

struct CookingStep: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var instruction: String
    var durationMinutes: Int?
}

enum RecipeCategory: String, Codable, CaseIterable, Hashable, Identifiable {
    case homeCooking
    case vegetable
    case meat
    case soup
    case staple
    case breakfast
    case dessert
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .homeCooking: "家常菜"
        case .vegetable: "素菜"
        case .meat: "荤菜"
        case .soup: "汤羹"
        case .staple: "主食"
        case .breakfast: "早餐"
        case .dessert: "甜点"
        case .other: "其他"
        }
    }

    var systemImage: String {
        switch self {
        case .homeCooking: "house.fill"
        case .vegetable: "leaf.fill"
        case .meat: "flame.fill"
        case .soup: "drop.fill"
        case .staple: "takeoutbag.and.cup.and.straw.fill"
        case .breakfast: "sunrise.fill"
        case .dessert: "birthday.cake.fill"
        case .other: "fork.knife"
        }
    }
}

enum RecipeDifficulty: String, Codable, CaseIterable, Hashable, Identifiable {
    case easy
    case medium
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "简单"
        case .medium: "适中"
        case .hard: "进阶"
        }
    }

    var starCount: Int {
        switch self {
        case .easy: 1
        case .medium: 2
        case .hard: 3
        }
    }
}

enum MealSlot: String, Codable, CaseIterable, Hashable, Identifiable {
    case breakfast
    case lunch
    case dinner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: "早餐"
        case .lunch: "午餐"
        case .dinner: "晚餐"
        }
    }

    var systemImage: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.stars.fill"
        }
    }

    var suggestedHour: Int {
        switch self {
        case .breakfast: 8
        case .lunch: 12
        case .dinner: 18
        }
    }
}

struct MealRequest: Identifiable, Codable, Equatable {
    var id: UUID
    var date: Date
    var slot: MealSlot
    var memberID: UUID
    var recipeID: UUID?
    var customDish: String?
    var note: String
    var createdAt: Date
}

struct MealOrderTarget: Equatable {
    var date: Date
    var slot: MealSlot
}

struct FamilySnapshot: Codable {
    var family: FamilyGroup?
    var recipes: [Recipe]
    var mealRequests: [MealRequest]

    static let empty = FamilySnapshot(family: nil, recipes: [], mealRequests: [])
}

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func dayOffset(_ value: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: value, to: startOfDay) ?? self
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var shortChineseWeekday: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "E"
        return formatter.string(from: self)
    }

    var monthDayText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: self)
    }
}

extension FamilySnapshot {
    static func demo() -> FamilySnapshot {
        let owner = FamilyMember(
            id: UUID(),
            name: "我",
            emoji: "🧑🏻‍🍳",
            role: .owner,
            colorIndex: 0,
            joinedAt: .now
        )
        let mom = FamilyMember(
            id: UUID(),
            name: "妈妈",
            emoji: "👩🏻",
            role: .adult,
            colorIndex: 1,
            joinedAt: .now
        )
        let child = FamilyMember(
            id: UUID(),
            name: "小满",
            emoji: "🧒🏻",
            role: .child,
            colorIndex: 2,
            joinedAt: .now
        )
        let family = FamilyGroup(
            id: UUID(),
            name: "幸福小食堂",
            inviteCode: "528316",
            createdAt: .now,
            members: [owner, mom, child],
            activeMemberID: owner.id
        )

        let beef = Recipe(
            id: UUID(),
            title: "番茄炖牛腩",
            summary: "酸甜浓郁，牛腩软烂，汤汁拌饭也特别香。",
            category: .meat,
            durationMinutes: 75,
            servings: 3,
            difficulty: .medium,
            ingredients: [
                Ingredient(name: "牛腩", amount: "500 克"),
                Ingredient(name: "番茄", amount: "3 个"),
                Ingredient(name: "洋葱", amount: "半个"),
                Ingredient(name: "姜片", amount: "适量"),
                Ingredient(name: "生抽", amount: "2 勺")
            ],
            steps: [
                CookingStep(instruction: "牛腩切块，冷水下锅焯水，撇去浮沫后捞出。", durationMinutes: 8),
                CookingStep(instruction: "番茄切块，洋葱切丝。热锅少油，把洋葱和姜片炒香。"),
                CookingStep(instruction: "加入一半番茄炒出汤汁，再放入牛腩和生抽翻炒。"),
                CookingStep(instruction: "加热水没过食材，小火炖 50 分钟，最后加入另一半番茄。", durationMinutes: 50),
                CookingStep(instruction: "尝味后按需加盐，大火收至汤汁浓郁。", durationMinutes: 5)
            ],
            tags: ["下饭", "周末慢炖"],
            imageData: nil,
            authorID: owner.id,
            createdAt: .now,
            isFavorite: true
        )
        let potato = Recipe(
            id: UUID(),
            title: "青椒土豆丝",
            summary: "脆爽快手，十分钟就能端上桌的家常味。",
            category: .vegetable,
            durationMinutes: 15,
            servings: 2,
            difficulty: .easy,
            ingredients: [
                Ingredient(name: "土豆", amount: "2 个"),
                Ingredient(name: "青椒", amount: "1 个"),
                Ingredient(name: "蒜", amount: "2 瓣"),
                Ingredient(name: "米醋", amount: "1 勺")
            ],
            steps: [
                CookingStep(instruction: "土豆切细丝，用清水冲洗两遍后沥干。"),
                CookingStep(instruction: "热锅下油，爆香蒜末，放入土豆丝大火翻炒。"),
                CookingStep(instruction: "加入青椒丝、盐和米醋，快速炒匀即可。", durationMinutes: 3)
            ],
            tags: ["快手", "清爽"],
            imageData: nil,
            authorID: mom.id,
            createdAt: .now,
            isFavorite: false
        )
        let wings = Recipe(
            id: UUID(),
            title: "蜜汁蒜香鸡翅",
            summary: "外皮微焦、里面多汁，小朋友会喜欢的甜咸口味。",
            category: .meat,
            durationMinutes: 35,
            servings: 3,
            difficulty: .easy,
            ingredients: [
                Ingredient(name: "鸡翅中", amount: "10 个"),
                Ingredient(name: "蒜末", amount: "1 勺"),
                Ingredient(name: "蜂蜜", amount: "1 勺"),
                Ingredient(name: "生抽", amount: "2 勺")
            ],
            steps: [
                CookingStep(instruction: "鸡翅两面划刀，加入蒜末、生抽腌制 20 分钟。", durationMinutes: 20),
                CookingStep(instruction: "平底锅少油，中小火把鸡翅煎至两面金黄。"),
                CookingStep(instruction: "加入蜂蜜和少量清水，翻匀收汁。", durationMinutes: 5)
            ],
            tags: ["小朋友喜欢", "空气炸锅可做"],
            imageData: nil,
            authorID: child.id,
            createdAt: .now,
            isFavorite: true
        )
        let soup = Recipe(
            id: UUID(),
            title: "菌菇豆腐汤",
            summary: "清甜暖胃，忙碌工作日也能轻松完成。",
            category: .soup,
            durationMinutes: 20,
            servings: 3,
            difficulty: .easy,
            ingredients: [
                Ingredient(name: "嫩豆腐", amount: "1 盒"),
                Ingredient(name: "混合菌菇", amount: "200 克"),
                Ingredient(name: "葱花", amount: "适量")
            ],
            steps: [
                CookingStep(instruction: "菌菇洗净撕小朵，豆腐切块。"),
                CookingStep(instruction: "锅中加清水煮开，放入菌菇煮 8 分钟。", durationMinutes: 8),
                CookingStep(instruction: "加入豆腐再煮 3 分钟，以盐和白胡椒调味。", durationMinutes: 3)
            ],
            tags: ["清淡", "暖胃"],
            imageData: nil,
            authorID: owner.id,
            createdAt: .now,
            isFavorite: false
        )
        let noodles = Recipe(
            id: UUID(),
            title: "葱油拌面",
            summary: "葱香焦脆，深夜或周末早餐都很合适。",
            category: .staple,
            durationMinutes: 18,
            servings: 2,
            difficulty: .easy,
            ingredients: [
                Ingredient(name: "细面", amount: "200 克"),
                Ingredient(name: "小葱", amount: "1 把"),
                Ingredient(name: "生抽", amount: "2 勺"),
                Ingredient(name: "老抽", amount: "半勺")
            ],
            steps: [
                CookingStep(instruction: "小葱切段，冷油下锅小火炸至焦黄。"),
                CookingStep(instruction: "加入生抽、老抽和少许糖，小火煮开。"),
                CookingStep(instruction: "面条煮熟沥干，淋上葱油汁拌匀。")
            ],
            tags: ["面食", "一人食"],
            imageData: nil,
            authorID: mom.id,
            createdAt: .now,
            isFavorite: false
        )

        let today = Date.now.startOfDay
        let requests = [
            MealRequest(
                id: UUID(),
                date: today,
                slot: .dinner,
                memberID: owner.id,
                recipeID: beef.id,
                customDish: nil,
                note: "汤汁多一点",
                createdAt: .now
            ),
            MealRequest(
                id: UUID(),
                date: today,
                slot: .dinner,
                memberID: mom.id,
                recipeID: soup.id,
                customDish: nil,
                note: "清淡一点",
                createdAt: .now
            ),
            MealRequest(
                id: UUID(),
                date: today,
                slot: .dinner,
                memberID: child.id,
                recipeID: wings.id,
                customDish: nil,
                note: "想吃甜甜的鸡翅",
                createdAt: .now
            )
        ]

        return FamilySnapshot(
            family: family,
            recipes: [beef, potato, wings, soup, noodles],
            mealRequests: requests
        )
    }
}
