//
//  AIError.swift
//  AIChat
//
//  Created by Youssef Mohamed on 15/04/2026.
//

import Foundation

enum AIError: Error, LocalizedError {
    case imageServiceBusy
    case noImageFound
    case invalidImageData

    var errorDescription: String? {
        switch self {
        case .imageServiceBusy:
            return "Image generation is busy. Try again later."
        case .noImageFound:
            return "Image generation is temporarily unavailable. Try again later."
        case .invalidImageData:
            return "The generated image could not be opened. Try generating it again."
        }
    }
}
