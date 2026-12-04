//
//  OnboardingCommunityView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 29/09/2026.
//

import SwiftUI

struct OnboardingCommunityView: View {
    @State var presenter: OnboardingCommunityPresenter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var didAppear = false
    @State private var isBreathing = false
    @State private var visibleStep = 0
    @State private var showTyping = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)

            animatedStage
                .opacity(didAppear ? 1 : 0)
                .scaleEffect(didAppear ? 1 : 0.94)
                .animation(.spring(response: 0.7, dampingFraction: 0.85), value: didAppear)

            Spacer(minLength: 24)

            editorialCopy

            Spacer(minLength: 24)

            pillarsRow

            Spacer(minLength: 20)
        }
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 24)
        .background(Color(.systemBackground))
        .screenAppearAnalytics(viewName: "OnboardingCommunityView")
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .bottom) {
            ctaButton
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .opacity(didAppear ? 1 : 0)
                .offset(y: didAppear ? 0 : 18)
                .animation(.spring(response: 0.65, dampingFraction: 0.85).delay(0.32), value: didAppear)
        }
        .onAppear {
            didAppear = true
            if !reduceMotion {
                isBreathing = true
            }
        }
        .task {
            await runConversationLoop()
        }
    }
}

// MARK: - Animated Hero Stage

private extension OnboardingCommunityView {
    var animatedStage: some View {
        ZStack {
            // Soft breathing ambient glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.accentColor.opacity(isBreathing ? 0.22 : 0.12),
                            Color.accentColor.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: 12,
                        endRadius: 155
                    )
                )
                .frame(width: 310, height: 310)
                .scaleEffect(isBreathing ? 1.07 : 0.96)
                .animation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true), value: isBreathing)

            // Subtle rotating hairline orbit ring
            Circle()
                .strokeBorder(
                    AngularGradient(
                        colors: [
                            Color.accentColor.opacity(0.0),
                            Color.accentColor.opacity(0.28),
                            Color.primary.opacity(0.06),
                            Color.accentColor.opacity(0.0)
                        ],
                        center: .center
                    ),
                    lineWidth: 1
                )
                .frame(width: 244, height: 244)
                .rotationEffect(.degrees(isBreathing ? 35 : -20))
                .animation(.easeInOut(duration: 4.5).repeatForever(autoreverses: true), value: isBreathing)

            // Floating minimal avatar nodes
            floatingNode(systemName: "sparkles", accent: true)
                .offset(x: -116, y: isBreathing ? -88 : -76)
                .animation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true), value: isBreathing)

            floatingNode(systemName: "person.2.fill", accent: false)
                .offset(x: 118, y: isBreathing ? -66 : -78)
                .animation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true), value: isBreathing)

            floatingNode(systemName: "wand.and.stars", accent: false)
                .offset(x: 106, y: isBreathing ? 92 : 80)
                .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: isBreathing)

            // Live animated conversation stack
            VStack(spacing: 10) {
                if visibleStep >= 1 {
                    messageBubble(
                        text: "Hey! Ready to explore?",
                        isUser: false
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.92)),
                        removal: .opacity
                    ))
                }

                if visibleStep >= 2 {
                    messageBubble(
                        text: "Let's create an AI character.",
                        isUser: true
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.92)),
                        removal: .opacity
                    ))
                }

                if showTyping {
                    AnimatedTypingBubble()
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                } else if visibleStep >= 3 {
                    messageBubble(
                        text: "Done — say hello to Nova.",
                        isUser: false,
                        showSparkle: true
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.92)),
                        removal: .opacity
                    ))
                }
            }
            .frame(maxWidth: 268, minHeight: 152, alignment: .center)
            .animation(.spring(response: 0.52, dampingFraction: 0.8), value: visibleStep)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: showTyping)
        }
        .frame(height: 270)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("AI characters gathered around a conversation")
        .accessibilityAddTraits(.isImage)
        .accessibilityIdentifier(AccessibilityID.Onboarding.communityIllustration)
    }

    func floatingNode(systemName: String, accent: Bool) -> some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 42, height: 42)
                .overlay(
                    Circle()
                        .strokeBorder(
                            accent ? Color.accentColor.opacity(0.3) : Color.primary.opacity(0.08),
                            lineWidth: 0.75
                        )
                )
                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)

            Image(systemName: systemName)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(accent ? Color.accentColor : Color.secondary)
        }
        .accessibilityHidden(true)
    }

    func messageBubble(text: String, isUser: Bool, showSparkle: Bool = false) -> some View {
        HStack(spacing: 8) {
            if isUser {
                Spacer(minLength: 28)
            } else {
                Circle()
                    .fill(Color.accentColor.opacity(0.14))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Image(systemName: showSparkle ? "sparkles" : "bubble.left.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.accent)
                    )
            }

            Text(text)
                .font(.footnote.weight(.medium))
                .foregroundStyle(isUser ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background {
                    if isUser {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.accentColor, Color.accentColor.opacity(0.84)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color.accentColor.opacity(0.24), radius: 10, y: 4)
                    } else {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.75)
                            )
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
                    }
                }

            if !isUser {
                Spacer(minLength: 20)
            }
        }
    }

}

private struct AnimatedTypingBubble: View {
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.accentColor.opacity(0.14))
                .frame(width: 24, height: 24)
                .overlay(
                    Image(systemName: "sparkles")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.accent)
                )

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Color.secondary.opacity(0.6))
                        .frame(width: 6, height: 6)
                        .offset(y: isAnimating ? -3 : 2)
                        .animation(
                            .easeInOut(duration: 0.45)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.14),
                            value: isAnimating
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.75)
                    )
            )

            Spacer()
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Editorial Copy & Actions

private extension OnboardingCommunityView {
    var editorialCopy: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("COMMUNITY")
                .accessibilityIdentifier(AccessibilityID.Onboarding.community)
                .font(.caption2.weight(.semibold))
                .tracking(2)
                .foregroundStyle(.accent)
                .opacity(didAppear ? 1 : 0)
                .offset(y: didAppear ? 0 : 10)
                .animation(.spring(response: 0.6, dampingFraction: 0.85).delay(0.08), value: didAppear)

            VStack(alignment: .leading, spacing: 0) {
                Text("Where characters")
                Text("come alive.")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .font(.system(size: 34, weight: .bold, design: .default))
            .tracking(-0.6)
            .fixedSize(horizontal: false, vertical: true)
            .opacity(didAppear ? 1 : 0)
            .offset(y: didAppear ? 0 : 14)
            .animation(.spring(response: 0.65, dampingFraction: 0.85).delay(0.14), value: didAppear)

            Text("Explore distinct AI personalities, spark real conversations, and craft avatars that are entirely yours.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(didAppear ? 1 : 0)
                .offset(y: didAppear ? 0 : 14)
                .animation(.spring(response: 0.65, dampingFraction: 0.85).delay(0.22), value: didAppear)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var pillarsRow: some View {
        HStack(spacing: 10) {
            pillarChip(title: "Discover", systemImage: "sparkles", delay: 0.28)
            pillarChip(title: "Chat", systemImage: "bubble.left", delay: 0.35)
            pillarChip(title: "Create", systemImage: "plus.circle", delay: 0.42)
            Spacer(minLength: 0)
        }
    }

    func pillarChip(title: String, systemImage: String, delay: Double) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.accent)

            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.secondarySystemBackground), in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 0.5)
        )
        .opacity(didAppear ? 1 : 0)
        .scaleEffect(didAppear ? 1 : 0.9)
        .offset(y: didAppear ? 0 : 8)
        .animation(.spring(response: 0.55, dampingFraction: 0.8).delay(delay), value: didAppear)
    }

    var ctaButton: some View {
        Button {
            presenter.onContinueButtonPressed()
        } label: {
            Text("Continue")
                .callToActionButton()
        }
        .accessibilityIdentifier(AccessibilityID.Onboarding.communityContinue)
    }

    func runConversationLoop() async {
        if reduceMotion {
            visibleStep = 3
            return
        }

        while !Task.isCancelled {
            visibleStep = 0
            showTyping = false

            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            visibleStep = 1

            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else { return }
            visibleStep = 2

            try? await Task.sleep(for: .milliseconds(550))
            guard !Task.isCancelled else { return }
            showTyping = true

            try? await Task.sleep(for: .milliseconds(1150))
            guard !Task.isCancelled else { return }
            showTyping = false
            visibleStep = 3

            try? await Task.sleep(for: .seconds(3.2))
        }
    }
}

#Preview("Light") {
    let container = DevPreview.shared.container
    let logManager = LogManager(services: [ConsoleService()])
    container.register(LogManager.self, service: logManager)
    let builder = OnboardingBuilder(interactor: OnboardingInteractor(container: container))

    return GlobalRouterView { router in
        builder.onboardingCommunityView(router: router)
    }
    .previewEnvironment()
    .environment(logManager)
}

#Preview("Dark") {
    let container = DevPreview.shared.container
    let logManager = LogManager(services: [ConsoleService()])
    container.register(LogManager.self, service: logManager)
    let builder = OnboardingBuilder(interactor: OnboardingInteractor(container: container))

    return GlobalRouterView { router in
        builder.onboardingCommunityView(router: router)
    }
    .previewEnvironment()
    .environment(logManager)
    .preferredColorScheme(.dark)
}
