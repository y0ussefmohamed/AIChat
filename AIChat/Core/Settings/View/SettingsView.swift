//
//  SettingsView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI
import SwiftfulUtilities

struct SettingsView: View {
    @State var presenter: SettingsPresenter
    @State private var versionTextWidth: CGFloat = 0

    var body: some View {
        List {
            accountSection

            purchasesSection

            applicationSection

            aboutSection
                .offset(y: -5)
        }
        .accessibilityIdentifier(AccessibilityID.Settings.list)
        .navigationTitle("Settings")
        .screenAppearAnalytics(viewName: "SettingsView")
    }

    private var accountSection: some View {
        Section {
            if presenter.isAnonymousUser {
                Text("Save & Backup Account")
                    .styledButton(.plain, action: presenter.onCreateAccountPressed)
                    .accessibilityIdentifier(AccessibilityID.Settings.backup)
            } else {
                if !presenter.hasUserAccount {
                    Text("No User Account Exists")
                } else {
                    Text("Sign out")
                        .styledButton(.plain) {
                            presenter.onSignOutPressed()
                        }
                        .accessibilityIdentifier(AccessibilityID.Settings.signOut)
                }
            }

            Text("Delete Account")
                .foregroundStyle(.red)
                .styledButton(.plain) {
                    presenter.onDeleteAccountPressed()
                }
                .accessibilityIdentifier(AccessibilityID.Settings.deleteAccount)
        } header: {
            Text("Account")
        }
    }

    private var purchasesSection: some View {
        Section {
            HStack {
                Text("Account Status: \(presenter.premiumStatus)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .styledButton(.plain) {

                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.premium)

                if presenter.isPremium {
                    Text("Manage")
                        .badgeButtonModifier()
                        .styledButton(.pressable) {
                            presenter.onManagePurchasesPressed()
                        }
                        .accessibilityIdentifier(AccessibilityID.Settings.manage)
                }
            }

        } header: {
            Text("Purchases")
        }
    }

    private var applicationSection: some View {
        Section {
            Text("Enjoy AIChat?")
                .foregroundStyle(LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom))
                .styledButton(.plain) {
                    presenter.onRatingsRowPressed()
                }
                .accessibilityIdentifier(AccessibilityID.Settings.rating)

            HStack {
                Text("Version")
                    .accessibilityIdentifier(AccessibilityID.Settings.version)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(Utilities.appVersion ?? "")
                    .foregroundStyle(.secondary)
                    /// this reads the width of the text and sends it the to `@State variable` above
                    .background(
                        GeometryReader { geometry in
                            Color.black.opacity(0.001)
                                .preference(key: TextWidthPreferenceKey.self, value: geometry.size.width)
                        }
                    )
                    .onPreferenceChange(TextWidthPreferenceKey.self) { width in
                        versionTextWidth = width
                    }
            }

            HStack {
                Text("Build Number")
                    .accessibilityIdentifier(AccessibilityID.Settings.build)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(Utilities.buildNumber ?? "")
                    .frame(width: versionTextWidth, alignment: .center)
                    .foregroundStyle(.secondary)
            }

            Text("Contact Us")
                .foregroundStyle(.blue)
                .styledButton(.plain) {
                    presenter.onContactUsPressed()
                }
                .accessibilityIdentifier(AccessibilityID.Settings.contact)
        } header: {
            Text("Application")
        }
    }

    private var aboutSection: some View {
        Section {

        } header: {
            VStack(alignment: .leading) {
                Text("Developed by ") +
                Text("Youssef Mohamed")
                    .fontWeight(.medium)
                    .foregroundStyle(.accent)

                Text("For ") +
                Text(presenter.currentUser?.email ?? "Unknown 👀")
                    .fontWeight(.medium)
                    .foregroundStyle(.accent)
            }
            Text("Developed by ") +
            Text("Youssef Mohamed")
                .fontWeight(.medium)
                .foregroundStyle(.accent)
        }
        .font(.callout)
    }
}

private func makeSettingsPreviewContainer(auth: UserAuthInfo?, user: UserModel?) -> DependencyContainer {
    let container = DevPreview.shared.container
    container.register(LogManager.self, service: LogManager(services: [ConsoleService()]))
    container.register(AuthManager.self, service: AuthManager(service: MockAuthService(user: auth)))
    container.register(UserManager.self, service: UserManager(services: MockUserServicesContainer(user: user)))
    return container
}

#Preview("No Auth") {
    let container = makeSettingsPreviewContainer(auth: nil, user: nil)
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return GlobalRouterView { router in
        coreBuilder.settingsView(router: router)
    }
    .previewEnvironment()
}

#Preview("Anonymous") {
    let auth = UserAuthInfo.mock(isAnonymous: true)
    let container = makeSettingsPreviewContainer(auth: auth, user: UserModel(auth: auth, creationVersion: nil))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return GlobalRouterView { router in
        coreBuilder.settingsView(router: router)
    }
    .previewEnvironment()
}

#Preview("Not Anonymous") {
    let auth = UserAuthInfo.mock(isAnonymous: false)
    let container = makeSettingsPreviewContainer(auth: auth, user: UserModel(auth: auth, creationVersion: nil))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return GlobalRouterView { router in
        coreBuilder.settingsView(router: router)
    }
    .previewEnvironment()
}
