//
//  CategoryListView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 14/03/2026.
//

import SwiftUI

struct CategoryListViewDelegate {
    var category: CharacterOption?
    var categoryImageName: String = Constants.randomImage
    var navPathStack: Binding<[NavigationPathOption]> = .constant([])
}

struct CategoryListView: View {
    @State var viewModel: CategoryListViewModel
    var delegate: CategoryListViewDelegate

    var body: some View {
        List {
            CategoryCellView(
                title: delegate.category?.pluralRawValue.capitalized,
                imageName: delegate.categoryImageName,
                font: .largeTitle,
                cornerRadius: 0
            )
            .accessibilityIdentifier(AccessibilityID.Category.title)
            .removeListRowFormatting()

            if viewModel.isLoading {
                ForEach(0..<5, id: \.self) { _ in
                    CustomListCellView(
                        avatarName: "Loading Name",
                        avatarDescription: "This is a placeholder, to look like real data.",
                        imageName: Constants.randomImage
                    )
                    .redacted(reason: .placeholder)
                    .removeListRowFormatting()
                }
            } else {
                if !viewModel.avatars.isEmpty {
                    ForEach(viewModel.avatars, id: \.self) { avatar in
                        CustomListCellView(
                            avatarName: avatar.name,
                            avatarDescription: avatar.characterDescription,
                            imageName: avatar.profileImageName
                        )
                        .styledButton(.highlighted) {
                            viewModel.onRowTap(avatar.avatarId, navPathStack: &delegate.navPathStack.wrappedValue)
                        }
                        .accessibilityIdentifier(AccessibilityID.Category.avatar(avatar.avatarId))
                        .removeListRowFormatting()
                    }
                } else {
                    ContentUnavailableView(
                        "No \(delegate.category?.pluralRawValue.capitalized ?? "Avatars") Found",
                        systemImage: "person.fill.xmark",
                        description: Text("There are no avatars in this category yet. Check back later!")
                    )
                    .accessibilityIdentifier(AccessibilityID.Category.empty)
                    .listRowSeparator(.hidden)
                }

            }
        }
        .accessibilityIdentifier(AccessibilityID.Category.list)
        .task {
            await viewModel.loadCategoryAvatars(category: delegate.category)
        }
        .screenAppearAnalytics(viewName: "CategoryListView")
        .showCustomAlert(alert: $viewModel.alert)
        .ignoresSafeArea()
        .listStyle(.plain)
    }
}

#Preview("Has Data") {
    let container = DevPreview.shared.container
    container.register(AvatarManager.self, service: AvatarManager(services: MockAvatarServices(remote: MockAvatarService(delay: 2))))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return coreBuilder.categoryListView(
        delegate: CategoryListViewDelegate(
            category: .man,
            navPathStack: .constant([])
        )
    )
    .previewEnvironment()
}


#Preview("No Data") {
    let container = DevPreview.shared.container
    container.register(AvatarManager.self, service: AvatarManager(services: MockAvatarServices(remote: MockAvatarService(avatars: [], delay: 1))))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return coreBuilder.categoryListView(
        delegate: CategoryListViewDelegate(
            category: .woman,
            navPathStack: .constant([])
        )
    )
    .previewEnvironment()
}
