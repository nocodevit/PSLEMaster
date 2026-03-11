import SwiftUI

public struct PSLEMasterRootView: View {
    @State private var isOnboarded = false

    public init() {}

    public var body: some View {
        if isOnboarded {
            MainTabView()
        } else {
            OnboardingView {
                isOnboarded = true
            }
        }
    }
}
