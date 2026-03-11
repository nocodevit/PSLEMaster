import SwiftUI

public enum AppTab: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case learn = "Learn"
    case exam = "Exam"
    case achievements = "Achievements"

    public var id: String { rawValue }

    public var icon: String {
        switch self {
        case .dashboard: return "chart.bar.fill"
        case .learn: return "book.fill"
        case .exam: return "doc.text.fill"
        case .achievements: return "trophy.fill"
        }
    }
}

public struct MainTabView: View {
    @State private var selectedTab: AppTab = .dashboard
    private let device = DeviceType.current

    public init() {}

    public var body: some View {
        ZStack {
            switch device {
            case .pad:
                iPadLayout
            case .phone:
                iPhoneLayout
            }
            SupportFloatingButton()
        }
    }

    private var iPhoneLayout: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases) { tab in
                tabContent(for: tab)
                    .tabItem { Label(tab.rawValue, systemImage: tab.icon) }
                    .tag(tab)
            }
        }
    }

    private var iPadLayout: some View {
        NavigationSplitView {
            List(AppTab.allCases, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .tag(tab)
            }
            .navigationTitle("PSLE Master")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .listStyle(.sidebar)
        } detail: {
            tabContent(for: selectedTab)
        }
    }

    @ViewBuilder
    private func tabContent(for tab: AppTab) -> some View {
        switch tab {
        case .dashboard: DashboardView()
        case .learn: LearnView()
        case .exam: ExamView()
        case .achievements: AchievementView()
        }
    }
}
