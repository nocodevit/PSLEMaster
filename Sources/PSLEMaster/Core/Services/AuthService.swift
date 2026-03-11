import Foundation

public protocol AuthServiceProtocol: Sendable {
    func signUp(email: String, password: String, name: String) async throws -> UserProfile
    func signIn(email: String, password: String) async throws -> UserProfile
    func signInWithApple(idToken: String) async throws -> UserProfile
    func signOut() async throws
    func currentUser() async -> UserProfile?
    func deleteAccount() async throws
}

public final class MockAuthService: AuthServiceProtocol, @unchecked Sendable {
    private var currentProfile: UserProfile?

    public init() {}

    public func signUp(email: String, password: String, name: String) async throws -> UserProfile {
        let profile = UserProfile(name: name, email: email)
        currentProfile = profile
        return profile
    }

    public func signIn(email: String, password: String) async throws -> UserProfile {
        let profile = UserProfile(name: "Test User", email: email)
        currentProfile = profile
        return profile
    }

    public func signInWithApple(idToken: String) async throws -> UserProfile {
        let profile = UserProfile(name: "Apple User", email: "apple@example.com")
        currentProfile = profile
        return profile
    }

    public func signOut() async throws {
        currentProfile = nil
    }

    public func currentUser() async -> UserProfile? {
        currentProfile
    }

    public func deleteAccount() async throws {
        currentProfile = nil
    }
}
