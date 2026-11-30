//
//  PushNotificationRequest.swift
//  AIChat
//
//  Created by Youssef Mohamed on 30/11/2026.
//

import Foundation

struct PushNotificationRequest {
    let id: String
    let title: String
    let body: String
    let sound: Bool
    let timeInterval: TimeInterval
    let repeats: Bool
}
