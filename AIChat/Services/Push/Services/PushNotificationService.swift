import Foundation
import UserNotifications
import SwiftfulUtilities

@MainActor
struct LocalPushNotificationService: PushNotificationService {
    func getNotificationStatus() async throws -> UNAuthorizationStatus {
        try await LocalNotifications.getNotificationStatus()
    }

    func requestAuthorization() async throws -> Bool {
        try await LocalNotifications.requestAuthorization()
    }

    func canRequestAuthorization() async -> Bool {
        await LocalNotifications.canRequestAuthorization()
    }

    func removeAllPendingNotifications() {
        LocalNotifications.removeAllPendingNotifications()
    }

    func scheduleNotification(request: PushNotificationRequest) async throws {
        try await LocalNotifications.scheduleNotification(
            content: AnyNotificationContent(id: request.id, title: request.title, body: request.body, sound: request.sound),
            trigger: .time(timeInterval: request.timeInterval, repeats: request.repeats)
        )
    }
}
