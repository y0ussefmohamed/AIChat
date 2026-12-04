//
//  AboutView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import SwiftUI
import SwiftfulUtilities

struct AboutView: View {
    @State var presenter: AboutPresenter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var didAppear = false
    @State private var isBreathing = false
    @State private var iconTapCount = 0

    var body: some View {
        ZStack(alignment: .top) {
            ambientBackground

            ScrollView {
                VStack(spacing: 24) {
                    heroSection
                        .visualEffect { content, proxy in
                            let minY = proxy.frame(in: .scrollView).minY
                            let progress = max(0, min(1, -minY / 180))
                            return content
                                .scaleEffect(1 - (progress * 0.06))
                                .opacity(1 - (progress * 0.28))
                        }

                    bentoSection

                    creatorCard
                        .entranceAnimation(didAppear: didAppear, delay: 0.28)

                    actionsCard
                        .entranceAnimation(didAppear: didAppear, delay: 0.34)

                    legalRow
                        .entranceAnimation(didAppear: didAppear, delay: 0.40)

                    footerSection
                        .entranceAnimation(didAppear: didAppear, delay: 0.45)
                }
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 36)
            }
            .scrollIndicators(.hidden)
        }
        .background(Color(.systemBackground))
        .sensoryFeedback(.impact(flexibility: .soft), trigger: iconTapCount)
        .screenAppearAnalytics(viewName: "AboutView")
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                backButton
            }
        }
        .onAppear {
            didAppear = true
            if !reduceMotion {
                isBreathing = true
            }
        }
    }
}

// MARK: - Ambient Background & Hero

private extension AboutView {
    var ambientBackground: some View {
        RadialGradient(
            colors: [
                Color.accentColor.opacity(isBreathing ? 0.15 : 0.08),
                Color.accentColor.opacity(0.03),
                Color.clear
            ],
            center: .top,
            startRadius: 10,
            endRadius: 340
        )
        .frame(height: 380)
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true), value: isBreathing)
        .allowsHitTesting(false)
    }

    var heroSection: some View {
        VStack(spacing: 18) {
            interactiveAppMark
                .opacity(didAppear ? 1 : 0)
                .scaleEffect(didAppear ? 1 : 0.86)
                .animation(.spring(response: 0.65, dampingFraction: 0.78), value: didAppear)

            VStack(spacing: 8) {
                Text("AIChat")
                    .font(.system(size: 28, weight: .bold))
                    .tracking(-0.5)

                versionPill
            }
            .entranceAnimation(didAppear: didAppear, delay: 0.06)

            VStack(spacing: 2) {
                Text("Conversations crafted")
                    .foregroundStyle(.primary)
                Text("with real character.")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentColor, Color.accentColor.opacity(0.68)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .font(.title3.weight(.semibold))
            .tracking(-0.3)
            .multilineTextAlignment(.center)
            .entranceAnimation(didAppear: didAppear, delay: 0.12)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    var interactiveAppMark: some View {
        ZStack {
            // Tap shockwave ripple (re-fires cleanly on every tap)
            if iconTapCount > 0 {
                TapRippleRing()
                    .id(iconTapCount)
            }

            // Rotating specular orbit ring
            Circle()
                .strokeBorder(
                    AngularGradient(
                        colors: [
                            Color.accentColor.opacity(0.0),
                            Color.accentColor.opacity(0.32),
                            Color.primary.opacity(0.06),
                            Color.accentColor.opacity(0.0)
                        ],
                        center: .center
                    ),
                    lineWidth: 1
                )
                .frame(width: 116, height: 116)
                .rotationEffect(.degrees(isBreathing ? 45 : -25))
                .animation(.easeInOut(duration: 4.6).repeatForever(autoreverses: true), value: isBreathing)

            // Layered squircle app jewel
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.accentColor,
                                Color.accentColor.opacity(0.76)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Subtle drifting specular sheen
                LinearGradient(
                    colors: [
                        .white.opacity(0.0),
                        .white.opacity(0.22),
                        .white.opacity(0.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .offset(x: isBreathing ? 26 : -26)
                .animation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true), value: isBreathing)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(.white)
                    .scaleEffect(isBreathing ? 1.04 : 0.98)
                    .animation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true), value: isBreathing)
            }
            .frame(width: 82, height: 82)
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.28), lineWidth: 1)
            )
            .shadow(color: Color.accentColor.opacity(isBreathing ? 0.34 : 0.20), radius: 18, y: 10)
            .animation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true), value: isBreathing)
        }
        .contentShape(Circle())
        .styledButton(.pressable) {
            triggerIconPulse()
        }
        .accessibilityLabel("AIChat emblem")
    }

    var versionPill: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.accentColor)
                .frame(width: 6, height: 6)

            Text("v\(Utilities.appVersion ?? "1.0") · Build \(Utilities.buildNumber ?? "1")")
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
        )
    }

    func triggerIconPulse() {
        iconTapCount += 1
    }
}

private struct TapRippleRing: View {
    @State private var expand = false

    var body: some View {
        Circle()
            .strokeBorder(Color.accentColor.opacity(expand ? 0 : 0.5), lineWidth: 1.5)
            .frame(width: 84, height: 84)
            .scaleEffect(expand ? 1.7 : 1.0)
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) {
                    expand = true
                }
            }
    }
}

// MARK: - Asymmetric Bento Grid

private extension AboutView {
    var bentoSection: some View {
        VStack(spacing: 12) {
            personaEngineTile
                .entranceAnimation(didAppear: didAppear, delay: 0.16)

            HStack(spacing: 12) {
                compactBentoTile(
                    systemImage: "swift",
                    accentIcon: true,
                    title: "Native SwiftUI",
                    subtitle: "Fluid, responsive 60fps iOS craft"
                )
                .entranceAnimation(didAppear: didAppear, delay: 0.21)

                compactBentoTile(
                    systemImage: "lock.shield",
                    accentIcon: false,
                    title: "Synced & Private",
                    subtitle: "Seamless cloud-backed history"
                )
                .entranceAnimation(didAppear: didAppear, delay: 0.25)
            }
        }
    }

    var personaEngineTile: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("AI PERSONAS")
                    .font(.caption2.weight(.semibold))
                    .tracking(1.5)
                    .foregroundStyle(.accent)

                Text("Built around personality")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text("Design custom avatars with distinct traits, styles, and AI-generated portraits.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)

            // Animated overlapping persona cluster
            HStack(spacing: -10) {
                personaOrb(systemName: "sparkles", highlighted: false, yOffset: isBreathing ? -3 : 3, duration: 2.4)
                personaOrb(systemName: "wand.and.stars", highlighted: true, yOffset: isBreathing ? 3 : -3, duration: 2.8)
                    .zIndex(1)
                personaOrb(systemName: "person.fill", highlighted: false, yOffset: isBreathing ? -2 : 4, duration: 2.6)
            }
        }
        .padding(18)
        .surfaceCard()
    }

    func personaOrb(systemName: String, highlighted: Bool, yOffset: CGFloat, duration: Double) -> some View {
        ZStack {
            Circle()
                .fill(highlighted ? Color.accentColor : Color(.tertiarySystemBackground))
                .frame(width: highlighted ? 40 : 34, height: highlighted ? 40 : 34)
                .overlay(
                    Circle()
                        .strokeBorder(Color(.secondarySystemBackground), lineWidth: 2.5)
                )
                .shadow(color: highlighted ? Color.accentColor.opacity(0.25) : .clear, radius: 8, y: 4)

            Image(systemName: systemName)
                .font(.system(size: highlighted ? 14 : 12, weight: .semibold))
                .foregroundStyle(highlighted ? .white : .secondary)
        }
        .offset(y: yOffset)
        .animation(.easeInOut(duration: duration).repeatForever(autoreverses: true), value: isBreathing)
        .accessibilityHidden(true)
    }

    func compactBentoTile(systemImage: String, accentIcon: Bool, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(accentIcon ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.05))
                    .frame(width: 34, height: 34)

                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(accentIcon ? Color.accentColor : Color.primary)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .surfaceCard()
    }
}

// MARK: - Creator, Actions, Legal & Footer

private extension AboutView {
    var creatorCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(.tertiarySystemBackground))
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.accentColor.opacity(0.55), Color.primary.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.2
                            )
                    )

                Text("YM")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("CRAFTED BY")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(.secondary)

                Text("Youssef Mohamed")
                    .font(.subheadline.weight(.semibold))

                Text("iOS Engineer · SwiftUI")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 5) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 10, weight: .semibold))
                Text("Contact")
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(.accent)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(Color.accentColor.opacity(0.12), in: Capsule())
            .styledButton(.pressable) {
                // Contact action
            }
        }
        .padding(18)
        .surfaceCard()
    }

    var actionsCard: some View {
        VStack(spacing: 0) {
            actionRow(
                systemImage: "star",
                title: "Rate AIChat",
                subtitle: "Leave a review on the App Store"
            ) {
                // Rating action
            }

            rowDivider

            actionRow(
                systemImage: "square.and.arrow.up",
                title: "Share AIChat",
                subtitle: "Invite friends to try the app"
            ) {
                // Share action
            }

            rowDivider

            actionRow(
                systemImage: "envelope",
                title: "Send Feedback",
                subtitle: "Report a bug or suggest a feature"
            ) {
                // Feedback action
            }
        }
        .surfaceCard()
    }

    var legalRow: some View {
        HStack(spacing: 12) {
            legalPill(title: "Terms of Service", systemImage: "doc.text") {
                // Terms action
            }

            legalPill(title: "Privacy Policy", systemImage: "hand.raised") {
                // Privacy action
            }
        }
    }

    func legalPill(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(1)

            Spacer(minLength: 2)

            Image(systemName: "arrow.up.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity)
        .surfaceCard(cornerRadius: 14)
        .styledButton(.pressable, action: action)
    }

    var footerSection: some View {
        VStack(spacing: 4) {
            Text("Designed & engineered natively in SwiftUI")
                .font(.caption2)
                .foregroundStyle(.tertiary)

            Text("© 2026 Youssef Mohamed")
                .font(.caption2.monospaced())
                .foregroundStyle(.quaternary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }
}

// MARK: - Subviews & Modifiers

private extension AboutView {
    var backButton: some View {
        Image(systemName: "chevron.left")
            .foregroundStyle(.accent)
            .fontWeight(.semibold)
            .styledButton(.plain) {
                presenter.onDismissPressed()
            }
            .accessibilityLabel("Back")
    }

    var rowDivider: some View {
        Divider()
            .padding(.leading, 60)
    }

    func actionRow(
        systemImage: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
                    .frame(width: 32, height: 32)

                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .tappableBackground()
        .styledButton(.plain, action: action)
    }
}

private extension View {
    func surfaceCard(cornerRadius: CGFloat = 20) -> some View {
        self
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 0.5)
            )
    }

    func entranceAnimation(didAppear: Bool, delay: Double) -> some View {
        self
            .opacity(didAppear ? 1 : 0)
            .offset(y: didAppear ? 0 : 14)
            .animation(.spring(response: 0.62, dampingFraction: 0.84).delay(delay), value: didAppear)
    }
}

#Preview("Light") {
    let coreBuilder = DevPreview.shared.coreBuilder
    return GlobalRouterView { router in
        coreBuilder.aboutView(router: router)
    }
    .previewEnvironment()
}

#Preview("Dark") {
    let coreBuilder = DevPreview.shared.coreBuilder
    return GlobalRouterView { router in
        coreBuilder.aboutView(router: router)
    }
    .previewEnvironment()
    .preferredColorScheme(.dark)
}
