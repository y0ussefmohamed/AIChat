//
//  ProfileView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

struct ProfileView: View {
    @State var presenter: ProfilePresenter

    var body: some View {
        List {
            Section {
                Circle()
                    .fill(presenter.currentUser?.profileColor ?? .accent)
                    .frame(width: 100, height: 100)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Profile color")
                    .accessibilityValue(presenter.currentUser?.profileColorHex ?? "Accent")
                    .accessibilityIdentifier(AccessibilityID.Profile.color)
            }
            .removeListRowFormatting()

            Section {
                if presenter.currentUserAvatars.isEmpty {
                    if presenter.isLoading {
                        ProgressView()
                            .removeListRowFormatting()
                            .frame(maxWidth: .infinity)
                    } else {
                        emptyAvatarsView
                            .removeListRowFormatting()
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                    }
                } else {
                    ForEach(presenter.currentUserAvatars, id: \.self) { avatar in
                        CustomListCellView(
                            avatarName: avatar.name,
                            avatarDescription: nil,
                            imageName: avatar.profileImageName
                        )
                        .styledButton(.pressable) {
                            presenter.onAvatarPressed(avatar: avatar)
                        }
                        .accessibilityIdentifier(AccessibilityID.Profile.avatar(avatar.avatarId))
                    }
                    .onDelete(perform: presenter.onDeleteAvatar)
                    .removeListRowFormatting()
                }
            } header: {
                HStack {
                    Text("My Avatars")
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.accent)
                        .tappableBackground()
                        .styledButton(action: presenter.onNewAvatarButtonPressed)
                        .accessibilityLabel("Create avatar")
                        .accessibilityIdentifier(AccessibilityID.Profile.createAvatar)
                }
                .padding(.horizontal, 8)
            }
        }
        .accessibilityIdentifier(AccessibilityID.Profile.list)
        .screenAppearAnalytics(viewName: "ProfileView")
        .navigationTitle("Profile")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                settingsButton
            }
        }
        .task {
            await presenter.loadData()
        }
    }

    private var settingsButton: some View {
        Image(systemName: "gear")
            .font(.headline)
            .styledButton(action: presenter.onSettingsButtonPressed)
            .accessibilityLabel("Settings")
            .accessibilityIdentifier(AccessibilityID.Profile.settings)
    }

    private var emptyAvatarsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(.secondary)

            Text("No Avatars Yet")
                .accessibilityIdentifier(AccessibilityID.Profile.empty)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Text("Create your first custom avatar to get started.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("Create Avatar")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Color.accentColor.opacity(0.15))
                .foregroundStyle(.accent)
                .clipShape(Capsule())
                .padding(.top, 8)
                .styledButton(.pressable, action: presenter.onNewAvatarButtonPressed)
                .accessibilityIdentifier(AccessibilityID.Profile.emptyCreate)
        }
    }
}

#Preview {
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: DevPreview.shared.container))
    
    return GlobalRouterView { router in
        coreBuilder.profileView(router: router)
    }
    .previewEnvironment()
}
