import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: FamilyStore

    var body: some View {
        Group {
            if store.family == nil {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.28), value: store.family?.id)
        .alert(
            "数据保存失败",
            isPresented: Binding(
                get: { store.saveFailureMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        store.dismissSaveFailure()
                    }
                }
            )
        ) {
            Button("知道了") {
                store.dismissSaveFailure()
            }
        } message: {
            Text(store.saveFailureMessage ?? "请检查本机存储空间。")
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                TodayView(selectedTab: $selectedTab)
            }
            .tabItem {
                Label("今日", systemImage: "sun.max.fill")
            }
            .tag(0)

            NavigationStack {
                RecipesView()
            }
            .tabItem {
                Label("菜谱", systemImage: "book.closed.fill")
            }
            .tag(1)

            NavigationStack {
                MealPlanView()
            }
            .tabItem {
                Label("点餐", systemImage: "calendar.badge.clock")
            }
            .tag(2)

            NavigationStack {
                FamilyView()
            }
            .tabItem {
                Label("家庭", systemImage: "person.3.fill")
            }
            .tag(3)
        }
    }
}
