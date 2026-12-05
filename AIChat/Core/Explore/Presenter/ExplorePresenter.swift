//
//  ExplorePresenter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 13/10/2026.
//

import Foundation

@MainActor
@Observable
class ExplorePresenter {
    private let interactor: ExploreInteractor
    private let router: ExploreRouter

    let categories: [CharacterOption] = CharacterOption.allCases
    
    /// changes inside the Presenter
    private(set) var featuredAvatars: [Avatar] = []
    private(set) var popularAvatars: [Avatar] = []
    private(set) var featuredDidLoad: Bool = false
    private(set) var popularDidLoad: Bool = false
    private(set) var showNotificationButton: Bool = true

    var categoryRowTest: CategoryRowTestOption {
        interactor.activeTests.categoryRowTest
    }

    var createNewAvatarButtonTest: Bool {
        interactor.activeTests.createNewAvatarButtonTest
    }

    init(interactor: ExploreInteractor, router: ExploreRouter) {
        self.interactor = interactor
        self.router = router
    }

    func createNewAvatar() {
        interactor.trackEvent(event: ExploreViewEvent.createNewAvatarPressed)
        router.showCreateAvatarView { [weak self] in
            self?.loadFeaturedAvatars()
            self?.loadPopularAvatars()
        }
    }

    func loadData() {
        loadFeaturedAvatars()
        loadPopularAvatars()
        showCreateAccountIfNeeded()
    }

    func handleNotifications() async {
        await handleShowNotificationButton()

        let userAllowedNotifications = await interactor.isAuthorized()
        if userAllowedNotifications {
            try? await interactor.schedulePushNotificationsForTheNextWeek()
        }
    }

    func onNotificationButtonPressed() {
        router.showPushNotificationModal { [weak self] in
            self?.onEnableNotificationsPressed()
        }
    }

    func onEnableNotificationsPressed() {
        Task {
            do {
                let userDidAllowNotifications = try await interactor.requestAuthorization()
                if userDidAllowNotifications {
                    try await interactor.schedulePushNotificationsForTheNextWeek()
                }
                await handleShowNotificationButton()
            } catch {
                router.showAlert(alert: AnyAppAlert(error: error))
            }
        }
    }

    func handleDeepLink(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else {
            return
        }

        for queryItem in queryItems {
            if queryItem.name == "category",
               let value = queryItem.value,
               let category = CharacterOption(rawValue: value) {

                let imageName = popularAvatars.first {
                    $0.characterOption == category
                }?.profileImageName ?? Constants.randomImage

                router.showCategoryListView(delegate: CategoryListViewDelegate(category: category, categoryImageName: imageName))
                return
            }
        }
    }

    private func handleShowNotificationButton() async {
        /// returns false if user allowed or disallowed the notifications
        showNotificationButton = await interactor.canRequestAuthorization()
    }

    private func loadFeaturedAvatars() {
        featuredDidLoad = false
        interactor.trackEvent(event: ExploreViewEvent.loadFeaturedStart)

        Task {
            do {
                featuredAvatars = try await interactor.getFeaturedAvatars()
                featuredDidLoad = true
                interactor.trackEvent(event: ExploreViewEvent.loadFeaturedSuccess(count: featuredAvatars.count))
            } catch {
                interactor.trackEvent(event: ExploreViewEvent.loadFeaturedFail(error: error))
                router.showAlert(alert: AnyAppAlert(error: error))
            }
        }
    }

    private func loadPopularAvatars() {
        popularDidLoad = false
        interactor.trackEvent(event: ExploreViewEvent.loadPopularStart)

        Task {
            do {
                popularAvatars = try await interactor.getPopularAvatars()
                popularDidLoad = true
                interactor.trackEvent(event: ExploreViewEvent.loadPopularSuccess(count: popularAvatars.count))
            } catch {
                interactor.trackEvent(event: ExploreViewEvent.loadPopularFail(error: error))
                router.showAlert(alert: AnyAppAlert(error: error))
            }
        }
    }

    func onAvatarPressed(_ avatarId: String) {
        interactor.trackEvent(event: ExploreViewEvent.avatarPressed(avatarId: avatarId))
        router.showChatView(avatarId: avatarId)
    }

    func onCategoryPressed(_ category: CharacterOption, _ imageName: String) {
        interactor.trackEvent(event: ExploreViewEvent.categoryPressed(category: category))
        router.showCategoryListView(delegate: CategoryListViewDelegate(category: category, categoryImageName: imageName))
    }

    func onDevSettingsPressed() {
        interactor.trackEvent(event: ExploreViewEvent.devSettingsPressed)
        router.showDevSettings()
    }

    /// Shows the account sheet for anonymous users in the create-account experiment.
    private func showCreateAccountIfNeeded() {
        guard interactor.auth?.isAnonymous == true &&
                interactor.activeTests.createAccountTest == true else { return }

        Task {
            try? await Task.sleep(for: .seconds(1))
            router.showCreateAccountView()
        }
    }
}

extension ExplorePresenter {
    enum ExploreViewEvent: LoggableEvent {
        case loadFeaturedStart, loadFeaturedSuccess(count: Int), loadFeaturedFail(error: Error)
        case loadPopularStart, loadPopularSuccess(count: Int), loadPopularFail(error: Error)
        case avatarPressed(avatarId: String)
        case categoryPressed(category: CharacterOption)
        case devSettingsPressed
        case createNewAvatarPressed

        var eventName: String {
            switch self {
            case .loadFeaturedStart:
                return "ExploreView_LoadFeatured_Start"
            case .loadFeaturedSuccess:
                return "ExploreView_LoadFeatured_Success"
            case .loadFeaturedFail:
                return "ExploreView_LoadFeatured_Fail"
            case .loadPopularStart:
                return "ExploreView_LoadPopular_Start"
            case .loadPopularSuccess:
                return "ExploreView_LoadPopular_Success"
            case .loadPopularFail:
                return "ExploreView_LoadPopular_Fail"
            case .avatarPressed:
                return "ExploreView_Avatar_Pressed"
            case .categoryPressed:
                return "ExploreView_Category_Pressed"
            case .devSettingsPressed:
                return "ExploreView_DevSettings_Pressed"
            case .createNewAvatarPressed:
                return "ExploreView_CreateNewAvatar_Pressed"
            }
        }

        var parameters: [String: Any]? {
            switch self {
            case .loadFeaturedSuccess(count: let count):
                return count.asEventParameter(key: "featured_count")
            case .loadPopularSuccess(count: let count):
                return count.asEventParameter(key: "popular_count")
            case .loadFeaturedFail(error: let error),
                 .loadPopularFail(error: let error):
                return error.asEventParameter
            case .avatarPressed(avatarId: let avatarId):
                return avatarId.asEventParameter(key: "avatar_id")
            case .categoryPressed(category: let category):
                return category.asEventParameter
            default:
                return nil
            }
        }

        var type: LogType {
            switch self {
            case .loadFeaturedFail, .loadPopularFail:
                return .severe
            default:
                return .analytic
            }
        }
    }
}
