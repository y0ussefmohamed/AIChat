//
//  GroqAITextService.swift
//  AIChat
//
//  Created by Youssef Mohamed on 20/04/2026.
//

import Foundation

struct GroqAITextService: AITextService {
    private let apiKey: String = Secrets.groqAPIKey
    private let endpoint = URL(string: "https://api.groq.com/openai/v1/chat/completions")!

    func generateText(input: String) async throws -> String {
        do {
            return try await requestReply(input: input, model: .qwen)
        } catch let error as GroqChatError where error.shouldUseFallback {
            return try await requestReply(input: input, model: .gptOSS)
        }
    }

    private func requestReply(input: String, model: Model) async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var payload: [String: Any] = [
            "model": model.rawValue,
            "messages": [
                [
                    "role": "system",
                    "content": """
                    Write the next reply as the avatar described in the conversation. Stay in character.
                    Reply naturally and briefly in the language of the latest message unless the user asks for another language.
                    Return only the avatar's reply.
                    """
                ],
                ["role": "user", "content": input]
            ],
            "temperature": 0.7,
            "max_completion_tokens": 1024
        ]

        if model == .qwen {
            payload["reasoning_effort"] = "none"
            payload["top_p"] = 0.8
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let response = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard response.statusCode == 200 else {
            let failure = try? JSONDecoder().decode(GroqErrorResponse.self, from: data)
            throw GroqChatError.requestFailed(status: response.statusCode, code: failure?.error.code)
        }

        let jsonResponse = try JSONDecoder().decode(GroqResponse.self, from: data)

        guard let content = jsonResponse.choices.first?.message.content,
              !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GroqChatError.emptyReply
        }

        return content
    }

    private enum Model: String {
        case qwen = "qwen/qwen3.8-27b"
        case gptOSS = "openai/gpt-oss-120b"
    }
}

private struct GroqErrorResponse: Decodable {
    let error: Detail

    struct Detail: Decodable {
        let code: String?
    }
}

private enum GroqChatError: LocalizedError {
    case requestFailed(status: Int, code: String?)
    case emptyReply

    var shouldUseFallback: Bool {
        guard case let .requestFailed(status, code) = self else { return false }

        switch code {
        case "model_decommissioned", "model_not_found", "model_permission_blocked_org", "model_permission_blocked_project":
            return true
        default:
            return [404, 429, 503].contains(status)
        }
    }

    var errorDescription: String? {
        switch self {
        case .requestFailed(401, _), .requestFailed(403, _):
            return "AIChat couldn’t access the chat service."
        case .requestFailed(429, _):
            return "The chat service is busy. Try again later."
        case .requestFailed:
            return "The chat service couldn’t generate a reply. Try again later."
        case .emptyReply:
            return "The avatar didn’t send a reply. Try again."
        }
    }
}

// MARK: - Response Models
struct GroqResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: Message
}

struct Message: Codable {
    let content: String
}
