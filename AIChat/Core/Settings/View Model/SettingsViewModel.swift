//
//  SettingsViewModel.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI
import SwiftfulUtilities

@MainActor
protocol SettingsRouter {
    func showCreateAccountView()
    func showRatingModal(onYesPressed: @escaping () -> Void)
    func showAlert(alert: AnyAppAlert)
    func dismissScreen()
}
extension CoreRouter: SettingsRouter { }

@MainActor
@Observable
class SettingsViewModel {
    private let interactor: SettingsInteractor
    private let router: SettingsRouter

    private(set) var isPremium = true

    var currentUser: UserModel? { interactor.currentUser }
    var isAnonymousUser: Bool { interactor.auth?.isAnonymous ?? false }
    var hasUserAccount: Bool { interactor.auth != nil }
    var premiumStatus: String { isPremium ? "Premium" : "Free" }

    init(interactor: SettingsInteractor, router: SettingsRouter) {
        self.interactor = interactor
        self.router = router
    }

    func onSignOutPressed() {
        interactor.trackEvent(event: SettingsViewEvent.signOutStart)
        Task {
            do {
                try interactor.signOut()
                interactor.trackEvent(event: SettingsViewEvent.signOutSuccess)
                await dismissScreen()
            } catch {
                interactor.trackEvent(event: SettingsViewEvent.signOutFail(error: error))
                router.showAlert(alert: AnyAppAlert(error: error))
            }
        }
    }

    func onRatingsRowPressed() {
        router.showRatingModal { [weak self] in
            self?.onRatingButtonPressed()
        }
    }

    func onRatingButtonPressed() {
        interactor.trackEvent(event: SettingsViewEvent.ratingPressed)
        AppStoreRatingsHelper.requestRatingsReview()
    }

    func onCreateAccountPressed() {
        interactor.trackEvent(event: SettingsViewEvent.createAccountPressed)
        router.showCreateAccountView()
    }

    func onManagePurchasesPressed() {
        interactor.trackEvent(event: SettingsViewEvent.managePurchasesPressed)
    }

    func onContactUsPressed() {
        interactor.trackEvent(event: SettingsViewEvent.contactUsPressed)

        let email = "youssef.mo.ib@gmail.com"
        let emailString = "mailto:\(email)"

        guard let url = URL(string: emailString), UIApplication.shared.canOpenURL(url) else { return }

        UIApplication.shared.open(url)
    }

    func onDeleteAccountPressed() {
        interactor.trackEvent(event: SettingsViewEvent.deleteAccountPressed)
        router.showAlert(
            alert: AnyAppAlert(
                title: "Delete Account?",
                subtitle: "Are you sure you want to delete your account?",
                buttons: { [weak self] in
                    AnyView(
                        Group {
                            Button("Delete", role: .destructive) {
                                self?.onDeleteAccountConfirmed()
                            }
                            Button("Cancel", role: .cancel) {}
                        }
                    )
                }
            )
        )
    }

    func onDeleteAccountConfirmed() {
        interactor.trackEvent(event: SettingsViewEvent.deleteAccountStart)
        Task {
            do {
                let uid = try interactor.getAuthId()

                try await interactor.deleteUserAccount(userId: uid)
                interactor.deleteUserProfile()

                interactor.trackEvent(event: SettingsViewEvent.deleteAccountSuccess)
                await dismissScreen()
            } catch {
                interactor.trackEvent(event: SettingsViewEvent.deleteAccountFail(error: error))
                router.showAlert(alert: AnyAppAlert(error: error))
            }
        }
    }

    private func dismissScreen() async {
        router.dismissScreen()
        try? await Task.sleep(for: .seconds(0.25))
        interactor.updateAppState(showTabBar: false)
    }
}

extension SettingsViewModel {
    enum SettingsViewEvent: LoggableEvent {
        case signOutStart, signOutSuccess, signOutFail(error: Error)
        case createAccountPressed
        case deleteAccountPressed
        case deleteAccountStart, deleteAccountSuccess, deleteAccountFail(error: Error)
        case managePurchasesPressed
        case contactUsPressed
        case ratingPressed

        var eventName: String {
            switch self {
            case .signOutStart:
                return "SettingsView_SignOut_Start"
            case .signOutSuccess:
                return "SettingsView_SignOut_Success"
            case .signOutFail:
                return "SettingsView_SignOut_Fail"
            case .createAccountPressed:
                return "SettingsView_CreateAccount_Pressed"
            case .deleteAccountPressed:
                return "SettingsView_DeleteAccount_Pressed"
            case .deleteAccountStart:
                return "SettingsView_DeleteAccount_Start"
            case .deleteAccountSuccess:
                return "SettingsView_DeleteAccount_Success"
            case .deleteAccountFail:
                return "SettingsView_DeleteAccount_Fail"
            case .managePurchasesPressed:
                return "SettingsView_ManagePurchases_Pressed"
            case .contactUsPressed:
                return "SettingsView_ContactUs_Pressed"
            case .ratingPressed:
                return "SettingsView_Rating_Pressed"
            }
        }

        var parameters: [String: Any]? {
            switch self {
            case .signOutFail(error: let error),
                 .deleteAccountFail(error: let error):
                return error.asEventParameter
            default:
                return nil
            }
        }

        var type: LogType {
            switch self {
            case .deleteAccountFail, .signOutFail:
                return .severe
            default:
                return .analytic
            }
        }
    }
}
