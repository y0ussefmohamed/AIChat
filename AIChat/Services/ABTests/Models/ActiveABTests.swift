//
//  ActiveABTests.swift
//  AIChat
//
//  Created by Youssef Mohamed on 29/09/2026.
//

import Foundation

/// Model Holds ABTests Statuses whether is the test active or not
struct ActiveABTests: Codable {
    private(set) var createAccountTest: Bool
    private(set) var onboardingCommunityTest: Bool
    private(set) var categoryRowTest: CategoryRowTestOption
    private(set) var createNewAvatarButtonTest: Bool
    private(set) var onboardingAvatarTypeTest: Bool

    init(createAccountTest: Bool, onboardingCommunityTest: Bool, categoryRowTest: CategoryRowTestOption, createNewAvatarButtonTest: Bool, onboardingAvatarTypeTest: Bool) {
        self.createAccountTest = createAccountTest
        self.onboardingCommunityTest = onboardingCommunityTest
        self.categoryRowTest = categoryRowTest
        self.createNewAvatarButtonTest = createNewAvatarButtonTest
        self.onboardingAvatarTypeTest = onboardingAvatarTypeTest
    }

    enum CodingKeys: String, CodingKey {
        case createAccountTest = "_2026299_CreateAccountABTest"
        case onboardingCommunityTest = "_2026299_OnboardingCommunityABTest"
        case categoryRowTest = "_20260110_CategoryRowABTest"
        case createNewAvatarButtonTest = "_20260512_CreateNewAvatarButtonABTest"
        case onboardingAvatarTypeTest = "_20260512_OnboardingAvatarTypeABTest"
    }

    var asEventParameter: [String: Any] {
        [
            "is_create_account_test_active": createAccountTest,
            "is_onboarding_community_test_active": onboardingCommunityTest,
            "category_row_test": categoryRowTest.rawValue,
            "is_create_new_avatar_button_test_active": createNewAvatarButtonTest,
            "is_onboarding_avatar_type_test_active": onboardingAvatarTypeTest
        ]
    }

    var asEventParamaters: [String: Any] {
        let dict: [String: Any?] = [
            "test\(CodingKeys.createAccountTest.rawValue)": createAccountTest,
            "test\(CodingKeys.onboardingCommunityTest.rawValue)": onboardingCommunityTest,
            "test\(CodingKeys.categoryRowTest.rawValue)": categoryRowTest.rawValue,
            "test\(CodingKeys.createNewAvatarButtonTest.rawValue)": createNewAvatarButtonTest,
            "test\(CodingKeys.onboardingAvatarTypeTest.rawValue)": onboardingAvatarTypeTest
        ]

        return dict.compactMapValues { $0 }
    }

    mutating func update(createAccountTest newValue: Bool) {
        createAccountTest = newValue
    }

    mutating func update(onboardingCommunityTest newValue: Bool) {
        onboardingCommunityTest = newValue
    }

    mutating func update(categoryRowTest newValue: CategoryRowTestOption) {
        categoryRowTest = newValue
    }

    mutating func update(createNewAvatarButtonTest newValue: Bool) {
        createNewAvatarButtonTest = newValue
    }

    mutating func update(onboardingAvatarTypeTest newValue: Bool) {
        onboardingAvatarTypeTest = newValue
    }
}
