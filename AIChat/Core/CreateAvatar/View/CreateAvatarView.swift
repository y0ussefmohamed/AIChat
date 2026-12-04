//
//  CreateAvatarView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 12/03/2026.
//

import SwiftUI

struct CreateAvatarView: View {
    @State var presenter: CreateAvatarPresenter

    var body: some View {
        List {
            nameSection

            attributesSection

            imageSection

            saveButton
        }
        .accessibilityIdentifier(AccessibilityID.CreateAvatar.list)
        .onAppear {
            presenter.resetForm()
        }
        .screenAppearAnalytics(viewName: "CreateAvatarView")
        .navigationTitle("Create Avatar")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                backButton
            }
        }
    }

    private var backButton: some View {
        Image(systemName: "xmark")
            .foregroundStyle(.accent)
            .fontWeight(.semibold)
            .styledButton(.plain) {
                presenter.onBackButtonPressed()
            }
            .accessibilityLabel("Close avatar creation")
            .accessibilityIdentifier(AccessibilityID.CreateAvatar.close)
    }

    private var saveButton: some View {
        AsyncCallToActionButton(title: "Save", buttonColor: .accent, conditionToLoad: $presenter.isSavingAvatar) {
            if !presenter.avatarName.isEmpty && presenter.generatedImage != nil {
                presenter.onSaveButtonPressed()
            }
        }
        .accessibilityIdentifier(AccessibilityID.CreateAvatar.save)
        .opacity(presenter.avatarName.isEmpty || presenter.generatedImage == nil ? 0.6 : 1)
        .removeListRowFormatting()
    }

    private var nameSection: some View {
        Section {
            TextField("Enter Avatar Name", text: $presenter.avatarName)
                .accessibilityIdentifier(AccessibilityID.CreateAvatar.name)
        } header: {
            Text("Name Your Avatar*")
        }
    }

    private var attributesSection: some View {
        Section {
            Picker(selection: $presenter.characterOption) {
                ForEach(CharacterOption.allCases, id: \.self) { option in
                    Text(option.rawValue)
                        .accessibilityIdentifier(AccessibilityID.CreateAvatar.characterOption(option.rawValue))
                        .tag(option) /// to know what option is selected
                }
            } label: {
                Text("is \(presenter.characterOption.prefix.lowercased()) ...")
            }
            .accessibilityIdentifier(AccessibilityID.CreateAvatar.character)
            .accessibilityValue(presenter.characterOption.rawValue)

            Picker(selection: $presenter.characterAction) {
                ForEach(CharacterAction.allCases, id: \.self) { action in
                    Text(action.rawValue)
                        .accessibilityIdentifier(AccessibilityID.CreateAvatar.actionOption(action.rawValue))
                        .tag(action)
                }
            } label: {
                Text("that is ...")
            }
            .accessibilityIdentifier(AccessibilityID.CreateAvatar.action)
            .accessibilityValue(presenter.characterAction.rawValue)

            Picker(selection: $presenter.characterLocation) {
                ForEach(CharacterLocation.allCases, id: \.self) { location in
                    Text(location.rawValue)
                        .accessibilityIdentifier(AccessibilityID.CreateAvatar.locationOption(location.rawValue))
                        .tag(location) /// to know what option is selected
                }
            } label: {
                Text("in the ...")
            }
            .accessibilityIdentifier(AccessibilityID.CreateAvatar.location)
            .accessibilityValue(presenter.characterLocation.rawValue)

        } header: {
            Text("Attributes")
        }
    }

    private var imageSection: some View {
        Section {
            HStack(alignment: .top) {
                Group {
                    if presenter.isGeneratingImage != true {
                        Text("Generate Image")
                            .underline()
                            .foregroundStyle(.accent)
                            .styledButton(.plain) {
                                presenter.onGenerateImagePressed()
                            }
                            .accessibilityIdentifier(AccessibilityID.CreateAvatar.generate)
                    } else {
                        ProgressView()
                            .accessibilityIdentifier(AccessibilityID.CreateAvatar.generating)
                            .tint(.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Circle()
                    .fill(.gray.opacity(0.4))
                    .frame(width: 220, height: 220)
                    .overlay(
                        ZStack {
                            if let generatedImage = presenter.generatedImage {
                                Image(uiImage: generatedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .clipShape(Circle())
                                    .accessibilityLabel("Generated avatar image")
                                    .accessibilityIdentifier(AccessibilityID.CreateAvatar.generatedImage)
                            }
                        }
                    )
            }
            .padding(.horizontal, 10)
            .removeListRowFormatting()

            if let error = presenter.imageGenerationError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: DevPreview.shared.container))
    return GlobalRouterView { router in
        coreBuilder.createAvatarView(router: router)
    }
    .previewEnvironment()
}
