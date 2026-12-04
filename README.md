# AIChat

A production-style iOS SwiftUI application where users create custom AI avatars and have real-time AI-powered conversations with them.

Built with **Swift 6**, **SwiftUI (`@Observable`)**, **SwiftData**, **Firebase**, **Mixpanel (EU)**, and **Groq / Prexzy AI**.

> **Branch:** `MVVM` — **MVVM + Protocol-Oriented Interactor Facade**

### Architecture Evolution Branches

This repository tracks the architectural evolution of the same app across three branches:

| Branch | Architecture | Highlights |
|---|---|---|
| **`MVVM`** *(current)* | **MVVM + Interactor Facade** | `@Observable` ViewModels, `CoreInteractor` protocol facade (ISP), native SwiftUI `NavigationStack` / `.sheet` routing via `NavigationPathOption` & `NavigationOnboardingPathOption` |
| `VIPER` | **VIPER + Custom Routing** | 4-folder screen modules (`Interactor`, `Router`, `Presenter`, `View`), `CoreBuilder`, `CoreRouter`, custom `JoeRouting` SPM package |
| `RIBs` | **Lazy RIBs + Lazy DI** | Isolated `RootRIB`, `CoreRIB`, and `OnboardingRIB` trees, `Builder` protocol (DIP), `GlobalRouter` (ISP), lazy RIB factories, lazy `DependencyContainer` |

---

## Features

- **Custom AI Avatar Creation**: Choose character traits, action, and setting, generate custom avatar artwork via `PrexzyAIImageService`, and persist avatars to Firestore + Firebase Storage.
- **Real-Time AI Chat**: Stream live conversations via `FirebaseChatService` with AI text replies powered by `GroqAITextService`, typing indicators, seen status, chat reporting, and chat deletion.
- **Explore & Discovery**: Featured carousel, category browsing (`CategoryListView`), popular avatars, and SwiftData-backed recent avatars (`SwiftDataLocalAvatarPersistence`).
- **A/B-Tested Onboarding**: Welcome flow with Sign-In sheet, Intro, A/B-tested Community screen (`OnboardingCommunityView`), Profile Color picker, and Setup Completed flow.
- **Authentication & Account Linking**: Anonymous sign-in on launch with seamless upgrades via Sign in with Apple and Email/Password (`LinkProviderView`), plus account deletion and sign-out cleanup.
- **Analytics, Crash Reporting & Push**: Multi-sink `LogManager` dispatching to Mixpanel (EU Data Residency), Firebase Analytics, Crashlytics, and Console; local push notifications (`PushManager`); and an in-app `DevSettingsView` for live A/B test overrides.

---

## Architecture (`MVVM`)

Every screen is organized into a 3-folder module (`Interactor/`, `View Model/`, `View/`). `Dependencies` registers all 9 managers into `DependencyContainer` and injects it through SwiftUI's `@Environment`. Views handle navigation directly with native SwiftUI (`NavigationStack`, `NavigationPathOption`, `NavigationOnboardingPathOption`, `.sheet`, `.fullScreenCover`, `ModalSupportView`, `showCustomAlert`), while `@Observable` ViewModels talk exclusively to small per-screen `*Interactor` protocols fulfilled by `CoreInteractor`.

Representative screens (`Explore`, `Chat`, `Profile`, `Settings`, `Welcome`) are shown below to keep the diagram readable; all other screens (`AppView`, `CategoryList`, `UserChats`, `CreateAvatar`, `DevSettings`, `LinkProvider`, `OnboardingIntro`, `OnboardingCommunity`, `OnboardingColor`, `OnboardingCompleted`) follow the exact same pattern.

```mermaid
flowchart LR
    %% Dependency Injection via SwiftUI Environment
    Deps["Dependencies\n(DependencyContainer\nvia @Environment)"]

    %% Views (Representative Sample)
    V1{"ExploreView"}
    V2{"ChatView"}
    V3{"ProfileView"}
    V4{"SettingsView"}
    V5{"WelcomeView"}

    Deps --> V1
    Deps --> V2
    Deps --> V3
    Deps --> V4
    Deps --> V5

    %% Native SwiftUI Navigation
    Nav["SwiftUI Native Routing\nNavigationStack / NavigationPathOption\nNavigationOnboardingPathOption\n.sheet / .fullScreenCover / showCustomAlert"]
    V1 -.-> Nav
    V5 -.-> Nav

    %% UI Components
    subgraph UIComponents["UI Components"]
        direction TB
        C1["HeroCellView / CarouselView / CategoryCellView"]
        C2["ChatBubbleView / RecentsCellView / CustomListCellView"]
        C3["CustomModalView / ProfileModalView / ModalSupportView / AnyAppAlert"]
        C4["AsyncCallToActionButton / ImageLoaderView / TypingIndicatorView"]
    end

    V5 --- UIComponents

    %% ViewModels
    VM1["ExploreViewModel"]
    VM2["ChatViewModel"]
    VM3["ProfileViewModel"]
    VM4["SettingsViewModel"]
    VM5["WelcomeViewModel"]

    V1 <--> VM1
    V2 <--> VM2
    V3 <--> VM3
    V4 <--> VM4
    V5 <--> VM5

    %% Screen Interactor Protocols (ISP)
    I1{{"ExploreInteractor"}}
    I2{{"ChatInteractor"}}
    I3{{"ProfileInteractor"}}
    I4{{"SettingsInteractor"}}
    I5{{"WelcomeInteractor"}}

    VM1 --> I1
    VM2 --> I2
    VM3 --> I3
    VM4 --> I4
    VM5 --> I5

    %% CoreInteractor Facade
    CI[("CoreInteractor")]

    I1 --> CI
    I2 --> CI
    I3 --> CI
    I4 --> CI
    I5 --> CI

    %% Managers
    M_Auth("AuthManager")
    M_User("UserManager")
    M_Avatar("AvatarManager")
    M_Chat("ChatManager")
    M_AI("AIManager")
    M_Log("LogManager")
    M_AB("ABTestManager")
    M_Push("PushManager")
    M_State("AppState")

    CI --> M_Auth
    CI --> M_User
    CI --> M_Avatar
    CI --> M_Chat
    CI --> M_AI
    CI --> M_Log
    CI --> M_AB
    CI --> M_Push
    CI --> M_State

    %% Services
    S_Auth[/"FirebaseAuthServices\nMockAuthService"/]
    S_UserR[/"FirebaseUserService\nMockUserService"/]
    S_UserL[/"FileManagerUserPersistence\nMockUserPersistence"/]
    S_AvR[/"FirebaseAvatarService\nMockAvatarService"/]
    S_AvL[/"SwiftDataLocalAvatarPersistence\nMockLocalAvatarPersistence"/]
    S_ImgUp[/"FirebaseImageUploadService"/]
    S_Chat[/"FirebaseChatService\nMockChatService"/]
    S_AIText[/"GroqAITextService\nMockAITextService"/]
    S_AIImg[/"PrexzyAIImageService\nMockAIImageService"/]
    S_Log[/"MixpanelService (EU)\nFirebaseAnalyticsService\nFirebaseCrashlyticsService\nConsoleService"/]
    S_AB[/"FirebaseABTestService\nLocalABTestService\nMockABTestService"/]
    S_Push[/"LocalPushNotificationService"/]
    S_State[/"UserDefaults (@UserDefault)"/]

    M_Auth --> S_Auth
    M_User --> S_UserR
    M_User --> S_UserL
    M_Avatar --> S_AvR
    M_Avatar --> S_AvL
    S_AvR --> S_ImgUp
    M_Chat --> S_Chat
    M_AI --> S_AIText
    M_AI --> S_AIImg
    M_Log --> S_Log
    M_AB --> S_AB
    M_Push --> S_Push
    M_State --> S_State

    %% Models
    Mod_Auth{"UserAuthInfo"}
    Mod_User{"UserModel"}
    Mod_Av{"Avatar / AvatarEntity"}
    Mod_Chat{"Chat / ChatMessage / ChatReport"}
    Mod_Log{"LoggableEvent"}
    Mod_AB{"ActiveABTests"}
    Mod_Push{"PushNotificationRequest"}

    S_Auth --> Mod_Auth
    S_UserR --> Mod_User
    S_UserL --> Mod_User
    S_AvR --> Mod_Av
    S_AvL --> Mod_Av
    S_Chat --> Mod_Chat
    S_Log --> Mod_Log
    S_AB --> Mod_AB
    S_Push --> Mod_Push

    %% Styles (matching diagram color palette)
    classDef deps fill:#EF4444,stroke:#B91C1C,color:#FFFFFF
    classDef view fill:#3B82F6,stroke:#1D4ED8,color:#FFFFFF
    classDef nav fill:#E9D5FF,stroke:#9333EA,color:#581C87
    classDef viewModel fill:#22C55E,stroke:#15803D,color:#FFFFFF
    classDef screenInteractor fill:#FACC15,stroke:#CA8A04,color:#422006
    classDef coreInteractor fill:#FEF08A,stroke:#CA8A04,color:#713F12
    classDef manager fill:#FB923C,stroke:#EA580C,color:#431407
    classDef service fill:#FED7AA,stroke:#EA580C,color:#7C2D12
    classDef model fill:#F3E8FF,stroke:#A855F7,color:#581C87
    classDef uiComp fill:#DBEAFE,stroke:#3B82F6,color:#1E3A8A

    class Deps deps
    class V1,V2,V3,V4,V5 view
    class Nav nav
    class VM1,VM2,VM3,VM4,VM5 viewModel
    class I1,I2,I3,I4,I5 screenInteractor
    class CI coreInteractor
    class M_Auth,M_User,M_Avatar,M_Chat,M_AI,M_Log,M_AB,M_Push,M_State manager
    class S_Auth,S_UserR,S_UserL,S_AvR,S_AvL,S_ImgUp,S_Chat,S_AIText,S_AIImg,S_Log,S_AB,S_Push,S_State service
    class Mod_Auth,Mod_User,Mod_Av,Mod_Chat,Mod_Log,Mod_AB,Mod_Push model
    class C1,C2,C3,C4 uiComp
```

### Key Architectural Principles

- **MVVM with `@Observable` ViewModels**: Views bind directly to `@State var viewModel: <Screen>ViewModel` for UI state, navigation path arrays, sheets, alerts, and user actions.
- **Protocol-Oriented Interactor Facade (ISP)**: Instead of injecting managers directly into ViewModels, each screen defines a focused `*Interactor` protocol exposing only the methods it needs. `CoreInteractor` resolves all 9 managers from `DependencyContainer` and conforms to every screen protocol via empty extensions.
- **Native SwiftUI Navigation**: Navigation paths are driven by `NavigationPathOption` (TabBar flows) and `NavigationOnboardingPathOption` (Onboarding flow) inside `NavigationStack`, paired with SwiftUI `.sheet`, `.fullScreenCover`, and custom `showCustomAlert` / `showModal` modifiers.
- **Per-Screen 3-Folder Module Layout**: Every screen under `AIChat/Core/<Feature>/` separates `Interactor/`, `View Model/`, and `View/`.

---

## Managers & Services Reference

| Manager | Production / Dev Service(s) | Mock Service(s) | Domain Model(s) |
|---|---|---|---|
| `AuthManager` | `FirebaseAuthServices` | `MockAuthService` | `UserAuthInfo` |
| `UserManager` | `FirebaseUserService`, `FileManagerUserPersistence` | `MockUserService`, `MockUserPersistence` | `UserModel` |
| `AvatarManager` | `FirebaseAvatarService`, `SwiftDataLocalAvatarPersistence`, `FirebaseImageUploadService` | `MockAvatarService`, `MockLocalAvatarPersistence` | `Avatar`, `AvatarEntity`, `CharacterOption` |
| `ChatManager` | `FirebaseChatService` | `MockChatService` | `Chat`, `ChatMessage`, `ChatReport` |
| `AIManager` | `GroqAITextService`, `PrexzyAIImageService` | `MockAITextService`, `MockAIImageService` | `String`, `UIImage` |
| `LogManager` | `MixpanelService` (EU), `FirebaseAnalyticsService`, `FirebaseCrashlyticsService`, `ConsoleService` | `ConsoleService` | `LoggableEvent`, `LogType` |
| `ABTestManager` | `FirebaseABTestService` (Prod), `LocalABTestService` (Dev) | `MockABTestService` | `ActiveABTests`, `CategoryRowTestOption` |
| `PushManager` | `LocalPushNotificationService` | `LocalPushNotificationService` | `PushNotificationRequest` |
| `AppState` | `@UserDefault` (`showTabBar`) | In-memory `AppState(showTabBar:)` | `Bool` |

---

## Tech Stack & Dependencies

- **Language & UI**: Swift 6.0 (`MainActor` default actor isolation), SwiftUI, Observation (`@Observable`), iOS 17.6+
- **Persistence**: SwiftData (`AvatarEntity`), `FileManager` (`FileManagerUserPersistence`), `UserDefaults`
- **Swift Packages (SPM)**:
  - **[firebase-ios-sdk](https://github.com/firebase/firebase-ios-sdk)** — Auth, Firestore, Storage, Analytics, Crashlytics, Remote Config
  - **[mixpanel-swift](https://github.com/mixpanel/mixpanel-swift)** — Product analytics (EU residency: `https://api-eu.mixpanel.com`)
  - **[SDWebImageSwiftUI](https://github.com/SDWebImage/SDWebImageSwiftUI)** — Async image loading & caching
  - **[SwiftfulFirestore](https://github.com/SwiftfulThinking/SwiftfulFirestore)** & **[SwiftfulUtilities](https://github.com/SwiftfulThinking/SwiftfulUtilities)**
  - **[SignInAppleAsync](https://github.com/SwiftfulThinking/SignInAppleAsync)** — Async/await Sign in with Apple
  - **[generative-ai-swift](https://github.com/google/generative-ai-swift)**

---

## Build Schemes

| Scheme | Compiler Flag | Backend / Services | Best Used For |
|---|---|---|---|
| **`AIChat - Mock`** | `MOCK` | All Mock services + `ConsoleService` (offline) | Instant local runs, UI prototyping, SwiftUI previews, UI testing — **zero API keys required** |
| **`AIChat - Development`** | `DEV` | Dev Firebase (`GoogleService-Info-Dev.plist`), Mixpanel (logging on), Groq/Prexzy AI, `LocalABTestService` | Day-to-day development & live A/B overrides in `DevSettingsView` |
| **`AIChat - Production`** | *(release)* | Prod Firebase (`GoogleService-Info-Prod.plist`), Mixpanel (EU), Firebase Remote Config | Release & TestFlight builds |

---

## Project Structure

```text
AIChat/
├── App/
│   ├── AIChatApp.swift              # App entry injecting DependencyContainer & LogManager into SwiftUI Environment
│   ├── Dependencies.swift           # BuildConfiguration, DependencyContainer, DevPreview
│   └── UITesting/                   # Deterministic UI test fixtures & mock service overrides
├── Core/
│   ├── Root/
│   │   └── CoreInteractor.swift     # Protocol-oriented facade resolving all 9 managers
│   ├── Routing/
│   │   ├── AppTap.swift             # TabBar tab identifiers
│   │   ├── NavigationPathOption.swift
│   │   └── NavigationOnboardingPathOption.swift
│   ├── AppView/                     # Root view switching TabBar vs Welcome via AppViewBuilder
│   ├── TabBar/                      # TabBarView hosting Explore, Chats, and Profile tabs
│   ├── Welcome/ & Onboarding/       # Welcome, Intro, Community, Color, Completed modules
│   ├── Explore/, CategoryList/, UserChats/, Chat/, Profile/, CreateAvatar/, Settings/, DevSettings/, LinkProvider/
│   │   └── Interactor/ | View Model/ | View/
├── Components/                      # Reusable UI components, modals, buttons, and view modifiers
├── Services/                        # Managers, Service protocols, Firebase/AI/Local/Mock implementations, Models
├── Extensions/                      # Swift & SwiftUI helper extensions
└── Utilities/                       # Constants, Secrets loader, TextValidation, Utilities
```

---

## Getting Started

### Run Immediately (Mock Mode — No API Keys Required)
1. Open `AIChat.xcodeproj` in Xcode.
2. Select the **`AIChat - Mock`** scheme and an iOS Simulator.
3. Press **Cmd + R** — all data, auth, AI responses, and chat streams run locally via mock services.

### Run Against Dev / Production Backends
1. Add your Firebase config files under `AIChat/Resources/` (or app bundle):
   - `GoogleService-Info-Dev.plist`
   - `GoogleService-Info-Prod.plist`
2. Create `AIChat/Secrets.plist` with the following keys:
   - `GROQ_API_KEY` — API key for `GroqAITextService`
   - `MIXPANEL_TOKEN` — EU project token for `MixpanelService`
3. Select **`AIChat - Development`** (or **`AIChat - Production`**) and press **Cmd + R**.
