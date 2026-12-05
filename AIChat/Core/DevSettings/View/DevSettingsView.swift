//
//  DevSettingsView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/08/2026.
//

import SwiftUI
import SwiftfulUtilities

struct DevSettingsView: View {
    @State var presenter: DevSettingsPresenter

    var body: some View {
        List {
            Section {
                Toggle("CreateAccountTest", isOn: $presenter.createAccountTest)
                    .accessibilityIdentifier(AccessibilityID.DeveloperSettings.createAccount)
                    .onChange(of: presenter.createAccountTest) { _, newValue in
                        presenter.updateCreateAccountTest(to: newValue)
                    }

                Toggle("OnboardingCommunityTest", isOn: $presenter.onboardingCommunityTest)
                    .accessibilityIdentifier(AccessibilityID.DeveloperSettings.community)
                    .onChange(of: presenter.onboardingCommunityTest) { _, newValue in
                        presenter.updateOnboardingCommunityTest(to: newValue)
                    }

                Toggle("OnboardingAvatarTypeTest", isOn: $presenter.onboardingAvatarTypeTest)
                    .accessibilityIdentifier(AccessibilityID.DeveloperSettings.onboardingAvatarType)
                    .onChange(of: presenter.onboardingAvatarTypeTest) { _, newValue in
                        presenter.updateOnboardingAvatarTypeTest(to: newValue)
                    }

                Picker("CategoryRowTest", selection: $presenter.categoryRowTest) {
                    ForEach(CategoryRowTestOption.allCases, id: \.self) { option in
                        Text(option.rawValue.capitalized)
                            .accessibilityIdentifier(AccessibilityID.DeveloperSettings.categoryOption(option.rawValue))
                            .tag(option)
                    }
                }
                .accessibilityIdentifier(AccessibilityID.DeveloperSettings.categoryRow)
                .accessibilityValue(presenter.categoryRowTest.rawValue)
                .onChange(of: presenter.categoryRowTest) { _, newValue in
                    presenter.updateCategoryRowTest(to: newValue)
                }

                Toggle("CreateNewAvatarButtonTest", isOn: $presenter.createNewAvatarButtonTest)
                    .accessibilityIdentifier(AccessibilityID.DeveloperSettings.createNewAvatarButton)
                    .onChange(of: presenter.createNewAvatarButtonTest) { _, newValue in
                        presenter.updateCreateNewAvatarButtonTest(to: newValue)
                    }
            } header: {
                Text("AB Test Section")
            }
            .disabled(!presenter.canOverrideTests)

            Section {
                ForEach(presenter.authInfo, id: \.key) { item in
                    itemRow(item: item)
                }
            } header: {
                Text("Auth Info")
            }

            Section {
                ForEach(presenter.currentUserInfo, id: \.key) { item in
                    itemRow(item: item)
                }
            } header: {
                Text("Current User Info")
            }

            Section {
                ForEach(presenter.deviceInfo, id: \.key) { item in
                    itemRow(item: item)
                }
            } header: {
                Text("Device Info")
            }

            Section {
                Button("About Us") {
                    presenter.onShowAboutPressed()
                }
            } header: {
                Text("Show About")
            }
        }
        .accessibilityIdentifier(AccessibilityID.DeveloperSettings.list)
        .screenAppearAnalytics(viewName: "DevSettingsView")
        .navigationTitle("Dev Settings")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Image(systemName: "xmark")
                    .styledButton {
                        presenter.onCloseButtonPressed()
                    }
                    .accessibilityLabel("Close developer settings")
                    .accessibilityIdentifier(AccessibilityID.DeveloperSettings.close)
            }
        }
        .onFirstAppear {
            presenter.loadActiveTests()
        }
    }
}

private extension DevSettingsView {
    func itemRow(item: (key: String, value: Any)) -> some View {
        HStack {
            Text(item.key)

            Spacer()

            if let value = item.value as? String {
                if value.hasPrefix("#"),
                   let color = Color(hex: value) {
                    Circle()
                        .fill(color)
                        .frame(width: 24, height: 24)
                } else if let convertedValue = String.convertToString(item.value) {
                    Text(convertedValue)
                }
            }
        }
    }
}

#Preview {
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: DevPreview.shared.container))

    return GlobalRouterView { router in
        coreBuilder.devSettingsView(router: router)
    }
    .previewEnvironment()
}
