//
//  PushNotificationService 2.swift
//  AIChat
//
//  Created by Youssef Mohamed on 30/11/2026.
//

import Foundation
import UserNotifications

@MainActor
protocol PushNotificationService {
    func getNotificationStatus() async throws -> UNAuthorizationStatus
    func requestAuthorization() async throws -> Bool
    func canRequestAuthorization() async -> Bool
    func removeAllPendingNotifications()
    func scheduleNotification(request: PushNotificationRequest) async throws
}
