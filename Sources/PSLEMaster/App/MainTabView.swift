import SwiftUI

public struct MainTabView: View {
    @State private var selectedTab = 0

    public init() {}

    public var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem {
                        Label("Dashboard", systemImage: "chart.bar.fill")
                    }
                    .tag(0)

                LearnView()
                    .tabItem {
                        Label("Learn", systemImage: "book.fill")
                    }
                    .tag(1)

                ExamView()
                    .tabItem {
                        Label("Exam", systemImage: "doc.text.fill")
                    }
                    .tag(2)

                AchievementView()
                    .tabItem {
                        Label("Achievements", systemImage: "trophy.fill")
                    }
                    .tag(3)
            }

            SupportFloatingButton()
        }
    }
}
