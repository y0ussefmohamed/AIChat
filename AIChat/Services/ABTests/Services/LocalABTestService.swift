//
//  LocalABTestService.swift
//  AIChat
//
//  Created by Youssef Mohamed on 29/09/2026.
//

import Foundation

class LocalABTestService: EditableABTestService {
    @UserDefault(key: ActiveABTests.CodingKeys.createAccountTest.rawValue, startingValue: Bool.random())
    private var createAccountTest: Bool

    @UserDefault(key: ActiveABTests.CodingKeys.onboardingCommunityTest.rawValue, startingValue: Bool.random())
    private var onboardingCommunityTest: Bool

    @EnumUserDefault(key: ActiveABTests.CodingKeys.categoryRowTest.rawValue, startingValue: CategoryRowTestOption.allCases.randomElement()!)
    private var categoryRowTest: CategoryRowTestOption

    @UserDefault(key: ActiveABTests.CodingKeys.createNewAvatarButtonTest.rawValue, startingValue: Bool.random())
    private var createNewAvatarButtonTest: Bool

    var activeTests: ActiveABTests {
        ActiveABTests(
            createAccountTest: createAccountTest,
            onboardingCommunityTest: onboardingCommunityTest,
            categoryRowTest: categoryRowTest,
            createNewAvatarButtonTest: createNewAvatarButtonTest
        )
    }

    func saveUpdatedConfig(updatedTests: ActiveABTests) throws {
        createAccountTest = updatedTests.createAccountTest
        onboardingCommunityTest = updatedTests.onboardingCommunityTest
        categoryRowTest = updatedTests.categoryRowTest
        createNewAvatarButtonTest = updatedTests.createNewAvatarButtonTest
    }

    func fetchUpdatedConfig() async throws -> ActiveABTests {
        activeTests
    }
}
