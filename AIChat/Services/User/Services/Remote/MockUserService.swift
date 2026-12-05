//
//  MockUserService.swift
//  AIChat
//
//  Created by Youssef Mohamed on 15/04/2026.
//

import Foundation

@MainActor
final class MockUserService: RemoteUserService {
    private var currentUser: UserModel?
    private var continuation: AsyncThrowingStream<UserModel, Error>.Continuation?

    init(user: UserModel?) {
        self.currentUser = user
    }

    func streamUser(userId: String) -> AsyncThrowingStream<UserModel, Error> {
        AsyncThrowingStream { continuation in
            self.continuation = continuation
            if let currentUser {
                continuation.yield(currentUser)
            }
        }
    }

    func saveUser(_ user: UserModel) async throws {
        currentUser = user
        continuation?.yield(user)
    }

    func markOnboardingAsCompleted(userId: String, profileColorHex: String, defaultCharacter: String?) async throws {
        guard let currentUser else { return }
        let updatedUser = UserModel(
            userId: currentUser.userId,
            email: currentUser.email,
            isAnonymous: currentUser.isAnonymous,
            creationDate: currentUser.creationDate,
            creationVersion: currentUser.creationVersion,
            lastSignInDate: currentUser.lastSignInDate,
            didCompleteOnboarding: true,
            profileColorHex: profileColorHex,
            defaultCharacterOption: defaultCharacter ?? currentUser.defaultCharacterOption
        )
        
        self.currentUser = updatedUser
        continuation?.yield(updatedUser)
    }

    func deleteUser(userId: String) async throws {
        currentUser = nil
    }
}
