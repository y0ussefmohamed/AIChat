//
//  AboutRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol AboutRouter {
    func dismissScreen()
}
extension CoreRouter: AboutRouter { }
