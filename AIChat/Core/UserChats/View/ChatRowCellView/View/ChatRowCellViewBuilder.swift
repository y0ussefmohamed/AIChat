//
//  ChatRowCellViewBuilder.swift
//  AIChat
//
//  Created by Youssef Mohamed on 10/03/2026.
//

import SwiftUI

/// Fetches the avatar and observes messages needed to display one chat row.
/// Each row owns its tasks, so SwiftUI cancels them when the row disappears.
struct ChatRowCellViewBuilder: View {
    @State var presenter: ChatRowCellPresenter

    var body: some View {
        ChatRowCellView(
            imageName: presenter.avatar?.profileImageName,
            headline: presenter.headline,
            subheadline: presenter.subheadline,
            isNewMessage: presenter.isNewMessage
        )
        .redacted(reason: presenter.isLoading ? .placeholder : [])
        .task {
            await presenter.loadAvatar()
        }
        .task {
            await presenter.streamLastMessage()
        }
    }
}

// MARK: - Preview

#Preview("3 Chat Row Cells") {
    VStack {
        ChatRowCellViewBuilder(
            presenter: ChatRowCellPresenter(
                interactor: PreviewChatRowCellInteractor(avatarDelay: 5, messageDelay: 0.25),
                chatId: Chat.mock.id,
                avatarId: Avatar.mock.avatarId
            )
        )
        ChatRowCellViewBuilder(
            presenter: ChatRowCellPresenter(
                interactor: PreviewChatRowCellInteractor(),
                chatId: Chat.mock.id,
                avatarId: Avatar.mock.avatarId
            )
        )
        ChatRowCellViewBuilder(
            presenter: ChatRowCellPresenter(
                interactor: PreviewChatRowCellInteractor(avatar: nil, message: nil),
                chatId: Chat.mock.id,
                avatarId: Avatar.mock.avatarId
            )
        )
    }
}

@MainActor
private struct PreviewChatRowCellInteractor: ChatRowCellInteractor {
    var currentUser: UserModel? { .mock }
    var avatar: Avatar? = .mock
    var message: ChatMessage? = .mock
    var avatarDelay: Double = 0
    var messageDelay: Double = 0

    func getAvatar(id: String) async throws -> Avatar {
        try await Task.sleep(for: .seconds(avatarDelay))
        guard let avatar else { throw URLError(.resourceUnavailable) }
        return avatar
    }

    func streamChatChanges(chatId: String) -> AsyncThrowingStream<[ChatMessage], Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    try await Task.sleep(for: .seconds(messageDelay))
                    continuation.yield(message.map { [$0] } ?? [])
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func trackEvent(event: any LoggableEvent) { }
}
