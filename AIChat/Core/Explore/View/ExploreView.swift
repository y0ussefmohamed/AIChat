//
//  ExploreView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import Foundation
import SwiftUI

struct ExploreView: View {
    @State var presenter: ExplorePresenter

    var body: some View {
        List {
            if presenter.categoryRowTest == .top {
                categoryRow
            }

            if presenter.featuredDidLoad {
                featuredSection
            } else {
                featuredLoadingView
            }

            if presenter.createNewAvatarButtonTest {
                createAvatarButton
            }

            if presenter.categoryRowTest == .original {
                categoryRow
            }

            if presenter.popularDidLoad {
                popularSection
            } else {
                popularLoadingView
            }
        }
        .accessibilityIdentifier(AccessibilityID.Explore.list)
        .screenAppearAnalytics(viewName: "ExploreView")
        .navigationTitle("Explore")
        .toolbar(content: {
            ToolbarItem(placement: .topBarLeading) {
                #if DEBUG
                devSettingsButton
                #endif
            }

            ToolbarItem(placement: .topBarTrailing) {
                if !presenter.popularDidLoad || !presenter.featuredDidLoad {
                    ProgressView()
                } else {
                    if presenter.showNotificationButton {
                        pushNotificationButton
                    }
                }
            }
        })
        .task {
            await presenter.handleNotifications()
        }
        .onFirstAppear {
            presenter.loadData()
        }
        .onOpenURL { url in
            presenter.handleDeepLink(url: url)
        }
    }
}

extension ExploreView {
    private var featuredLoadingView: some View {
        Section {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.25))
                    .frame(height: 200)

                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.35))
                        .frame(width: 140, height: 16)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.35))
                        .frame(width: 220, height: 12)
                }
                .padding(16)
            }
            .padding(.horizontal)
            .shimmering()
            .removeListRowFormatting()
        } header: {
            Text("Featured")
        }
    }

    private var createAvatarButton: some View {
        Text("Create New Avatar +")
            .callToActionButton(buttonColor: .accent)
            .styledButton(.pressable) {
                presenter.createNewAvatar()
            }
            .removeListRowFormatting()
    }

    private var categoriesLoadingView: some View {
        Section {
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(0..<5, id: \.self) { _ in
                        ZStack(alignment: .bottomLeading) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.25))
                                .frame(width: 140, height: 150)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray.opacity(0.35))
                                .frame(width: 80, height: 12)
                                .padding(12)
                        }
                        .shimmering()
                    }
                }
                .frame(height: 150)
            }
            .scrollIndicators(.never)
            .removeListRowFormatting()
        } header: {
            Text("Categories")
        }
    }

    private var popularLoadingView: some View {
        Section {
            ForEach(0..<5, id: \.self) { _ in
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: 60, height: 60)

                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.25))
                            .frame(width: 140, height: 14)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.25))
                            .frame(height: 12)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.25))
                            .frame(maxWidth: 200)
                            .frame(height: 12)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .shimmering()
                .removeListRowFormatting()
            }
        } header: {
            Text("Popular")
        }
    }

    private var featuredSection: some View {
        Section {
            CarouselView(items: presenter.featuredAvatars) { avatar in
                HeroCellView(
                    imageName: avatar.profileImageName,
                    title: avatar.name,
                    subtitle: avatar.characterDescription,
                )
                .styledButton {
                    presenter.onAvatarPressed(avatar.avatarId)
                }
                .accessibilityIdentifier(AccessibilityID.Explore.featured(avatar.avatarId))
            }
            .accessibilityIdentifier(AccessibilityID.Explore.carousel)
            .removeListRowFormatting()
        } header: {
            Text("Featured")
                .accessibilityIdentifier(AccessibilityID.Explore.featuredTitle)
        }
    }

    private func retryButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("Try Again")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.accentColor, in: Capsule())
        }
        .padding(.bottom, 8)
    }

    private var categoriesSection: some View {
        Section {
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(presenter.categories, id: \.self) { category in
                        let imageName = presenter.popularAvatars.last(
                            where: {
                                $0.characterOption == category
                            })?.profileImageName

                        if let imageName {
                            CategoryCellView(
                                title: category.pluralRawValue.capitalized,
                                imageName: imageName
                            )
                            .styledButton(.pressable) {
                                presenter.onCategoryPressed(category, imageName)
                            }
                            .accessibilityIdentifier(AccessibilityID.Explore.category(category.rawValue))
                        }
                    }
                }
                .frame(height: 150)
            }
            .scrollIndicators(.never)
            .accessibilityIdentifier(AccessibilityID.Explore.categories)
            /// Page like scrolling
            .scrollTargetLayout()
            .scrollTargetBehavior(.viewAligned)
            .removeListRowFormatting()
        } header: {
            Text("Categories")
                .accessibilityIdentifier(AccessibilityID.Explore.categoriesTitle)
        }
    }

    private var popularSection: some View {
        Section {
            ForEach(presenter.popularAvatars, id: \.self) { avatar in
                CustomListCellView(
                    avatarName: avatar.name,
                    avatarDescription: avatar.characterDescription,
                    imageName: avatar.profileImageName
                )
                .styledButton(.highlighted) {
                    presenter.onAvatarPressed(avatar.avatarId)
                }
                .accessibilityIdentifier(AccessibilityID.Explore.popular(avatar.avatarId))
                .removeListRowFormatting()
            }

        } header: {
            Text("Popular")
                .accessibilityIdentifier(AccessibilityID.Explore.popularTitle)
        }
    }

    @ViewBuilder
    private var categoryRow: some View {
        if presenter.popularDidLoad {
            categoriesSection
        } else {
            categoriesLoadingView
        }
    }

    private var pushNotificationButton: some View {
        Image(systemName: "bell.fill")
            .font(.headline)
            .styledButton(action: presenter.onNotificationButtonPressed)
            .accessibilityLabel("Notification settings")
            .accessibilityIdentifier(AccessibilityID.Explore.notifications)
    }

    private var devSettingsButton: some View {
        Text("DEV")
            .foregroundStyle(.blue)
            .styledButton(.plain) {
                presenter.onDevSettingsPressed()
            }
            .accessibilityIdentifier(AccessibilityID.Explore.developerSettings)
    }

}

#Preview("Has Data") {
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: DevPreview.shared.container))

    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewEnvironment()
}

#Preview("Has Data w/ Create Acc Test") {
    let container = DevPreview.shared.container
    container.register(AuthManager.self, service: AuthManager(
        service: MockAuthService(user: .mock(isAnonymous: true)),
        logManager: DevPreview.shared.logManager
    ))
    container.register(ABTestManager.self, service: ABTestManager(service: MockABTestService(createAccountTest: true)))

    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))
    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewContainerEnvironment()
    .previewEnvironment()
}

#Preview("CategoryRowTest: Original") {
    let container = DevPreview.shared.container
    container.register(
        ABTestManager.self,
        service: ABTestManager(
            service: MockABTestService(categoryRowTest: .original)
        )
    )

    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))
    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewEnvironment()
}

#Preview("CategoryRowTest: Top") {
    let container = DevPreview.shared.container
    container.register(ABTestManager.self, service: ABTestManager(service: MockABTestService(categoryRowTest: .top)))

    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))
    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewEnvironment()
}

#Preview("CategoryRowTest: Hidden") {
    let container = DevPreview.shared.container
    container.register(ABTestManager.self, service: ABTestManager(service: MockABTestService(categoryRowTest: .hidden)))

    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))
    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewEnvironment()
}

#Preview("No Data") {
    let container = DevPreview.shared.container
    container.register(AvatarManager.self, service: AvatarManager(services: MockAvatarServices(remote: MockAvatarService(avatars: [], delay: 3))))

    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))
    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewEnvironment()
}

#Preview("Slow Loading") {
    let container = DevPreview.shared.container
    container.register(AvatarManager.self, service: AvatarManager(services: MockAvatarServices(remote: MockAvatarService(delay: 4))))

    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))
    return GlobalRouterView { router in
        coreBuilder.exploreView(router: router)
    }
    .previewEnvironment()
}
