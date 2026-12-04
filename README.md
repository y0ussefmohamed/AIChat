# AIChat

A production-style iOS SwiftUI application where users create custom AI avatars and have real-time AI-powered conversations with them.

Built with **Swift 6**, **SwiftUI (`@Observable`)**, **SwiftData**, **Firebase**, **Mixpanel (EU)**, **Groq / Prexzy AI**, and a custom Swift Package router (**[JoeRouting](https://github.com/y0ussefmohamed/JoeRouting)**).

> **Branch:** `VIPER` — **VIPER + Custom `JoeRouting` Package**

### Architecture Evolution Branches

This repository tracks the architectural evolution of the same app across three branches:

| Branch | Architecture | Highlights |
|---|---|---|
| `MVVM` | **MVVM + Interactor Facade** | `@Observable` ViewModels, `CoreInteractor` protocol facade, native SwiftUI `NavigationStack` / `.sheet` routing |
| **`VIPER`** *(current)* | **VIPER + Custom Routing** | 4-folder screen modules (`Interactor`, `Router`, `Presenter`, `View`), `CoreBuilder`, `CoreRouter`, `CoreInteractor`, custom `JoeRouting` `1.0.1` SPM package |
| `RIBs` | **Lazy RIBs + Lazy DI** | Isolated `RootRIB`, `CoreRIB`, and `OnboardingRIB` trees, `Builder` protocol (DIP), `GlobalRouter` (ISP), lazy RIB factories, lazy `DependencyContainer` |

---

## Features

- **Custom AI Avatar Creation**: Choose character traits, action, and setting, generate custom avatar artwork via `PrexzyAIImageService`, and persist avatars to Firestore + Firebase Storage.
- **Real-Time AI Chat**: Stream live conversations via `FirebaseChatService` with AI text replies powered by `GroqAITextService`, typing indicators, seen status, chat reporting, and chat deletion.
- **Explore & Discovery**: Featured carousel, category browsing (`CategoryListView`), popular avatars, and SwiftData-backed recent avatars (`SwiftDataLocalAvatarPersistence`).
- **A/B-Tested Onboarding**: Welcome flow with Sign-In sheet, Intro, A/B-tested Community preview (`OnboardingCommunityView`), Profile Color picker, and Setup Completed flow.
- **Authentication & Account Linking**: Anonymous sign-in on launch with seamless upgrades via Sign in with Apple and Email/Password (`LinkProviderView`), plus account deletion and sign-out cleanup.
- **Analytics, Crash Reporting & Push**: Multi-sink `LogManager` dispatching to Mixpanel (EU Data Residency), Firebase Analytics, Crashlytics, and Console; local push notifications (`PushManager`); `AboutView`; and an in-app `DevSettingsView` for live A/B test overrides.

---

## Architecture (`VIPER`)

Every screen is split into a 4-folder VIPER module (`Interactor/`, `Router/`, `Presenter/`, `View/`). Views are pure SwiftUI UI with zero navigation modifiers (`NavigationStack`, `.sheet`, `.fullScreenCover`, `.alert`, `.confirmationDialog`), while `CoreBuilder`, `CoreRouter`, and `CoreInteractor` compose screens, execute navigation through **`JoeRouting`**, and bridge Presenters to Managers via segregated protocols (ISP).

Representative screens (`Explore`, `Chat`, `Profile`, `Settings`, `Welcome`) are shown below to keep the diagram readable; all other screens (`CategoryList`, `UserChats`, `CreateAvatar`, `DevSettings`, `About`, `LinkProvider`, `OnboardingIntro`, `OnboardingCommunity`, `OnboardingColor`, `OnboardingCompleted`) follow the exact same pattern.

```mermaid
flowchart LR
    %% Composition & DI
    Deps["Dependencies\n(DependencyContainer)"]
    CB[("CoreBuilder")]

    Deps --> CB

    %% Views (Representative Sample)
    V1{"ExploreView"}
    V2{"ChatView"}
    V3{"ProfileView"}
    V4{"SettingsView"}
    V5{"WelcomeView"}

    CB --> V1
    CB --> V2
    CB --> V3
    CB --> V4
    CB --> V5

    %% UI Components
    subgraph UIComponents["UI Components"]
        direction TB
        C1["HeroCellView / CarouselView / CategoryCellView"]
        C2["ChatBubbleView / RecentsCellView / CustomListCellView"]
        C3["CustomModalView / ProfileModalView / AnyAppAlert"]
        C4["AsyncCallToActionButton / ImageLoaderView / TypingIndicatorView"]
    end

    V5 --- UIComponents

    %% Presenters
    P1["ExplorePresenter"]
    P2["ChatPresenter"]
    P3["ProfilePresenter"]
    P4["SettingsPresenter"]
    P5["WelcomePresenter"]

    V1 <--> P1
    V2 <--> P2
    V3 <--> P3
    V4 <--> P4
    V5 <--> P5

    %% Screen Router Protocols (ISP)
    R1{{"ExploreRouter"}}
    R2{{"ChatRouter"}}
    R3{{"ProfileRouter"}}
    R4{{"SettingsRouter"}}
    R5{{"WelcomeRouter"}}

    P1 --> R1
    P2 --> R2
    P3 --> R3
    P4 --> R4
    P5 --> R5

    %% CoreRouter & JoeRouting RouterView
    CR[("CoreRouter")]
    RV{"CoreRouterView\n(JoeRouting RouterView)"}

    R1 --> CR
    R2 --> CR
    R3 --> CR
    R4 --> CR
    R5 --> CR
    CR --> RV

    %% Screen Interactor Protocols (ISP)
    I1{{"ExploreInteractor"}}
    I2{{"ChatInteractor"}}
    I3{{"ProfileInteractor"}}
    I4{{"SettingsInteractor"}}
    I5{{"WelcomeInteractor"}}

    P1 --> I1
    P2 --> I2
    P3 --> I3
    P4 --> I4
    P5 --> I5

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
    classDef builder fill:#BAE6FD,stroke:#0284C7,color:#0C4A6E
    classDef view fill:#3B82F6,stroke:#1D4ED8,color:#FFFFFF
    classDef presenter fill:#22C55E,stroke:#15803D,color:#FFFFFF
    classDef screenRouter fill:#9333EA,stroke:#6B21A8,color:#FFFFFF
    classDef coreRouter fill:#E9D5FF,stroke:#9333EA,color:#581C87
    classDef routerView fill:#4C1D95,stroke:#2E1065,color:#FFFFFF
    classDef screenInteractor fill:#FACC15,stroke:#CA8A04,color:#422006
    classDef coreInteractor fill:#FEF08A,stroke:#CA8A04,color:#713F12
    classDef manager fill:#FB923C,stroke:#EA580C,color:#431407
    classDef service fill:#FED7AA,stroke:#EA580C,color:#7C2D12
    classDef model fill:#F3E8FF,stroke:#A855F7,color:#581C87
    classDef uiComp fill:#DBEAFE,stroke:#3B82F6,color:#1E3A8A

    class Deps deps
    class CB builder
    class V1,V2,V3,V4,V5 view
    class P1,P2,P3,P4,P5 presenter
    class R1,R2,R3,R4,R5 screenRouter
    class CR coreRouter
    class RV routerView
    class I1,I2,I3,I4,I5 screenInteractor
    class CI coreInteractor
    class M_Auth,M_User,M_Avatar,M_Chat,M_AI,M_Log,M_AB,M_Push,M_State manager
    class S_Auth,S_UserR,S_UserL,S_AvR,S_AvL,S_ImgUp,S_Chat,S_AIText,S_AIImg,S_Log,S_AB,S_Push,S_State service
    class Mod_Auth,Mod_User,Mod_Av,Mod_Chat,Mod_Log,Mod_AB,Mod_Push model
    class C1,C2,C3,C4 uiComp
```

### Key Architectural Principles

- **Central Assembly (`CoreBuilder`)**: Constructs every screen, wires its `@Observable` Presenter with `CoreInteractor` and `CoreRouter`, and wraps root stacks (`WelcomeView`, `ExploreView`, `UserChatsView`, `ProfileView`) in `CoreRouterView`.
- **Protocol-Oriented Facades (ISP)**: Every screen defines minimal `*Interactor` and `*Router` protocols listing only the methods that Presenter uses; `CoreInteractor` and `CoreRouter` conform via empty extensions so Presenters stay decoupled from managers and navigation details.
- **Custom Routing Isolation (`JoeRouting`)**: `import JoeRouting` exists **only** in `CoreBuilder.swift` and `CoreRouter.swift`. Views hold only visual/animation state and have zero routing modifiers or `@Environment(DependencyContainer.self)` lookups.
- **Per-Screen 4-Folder Module Layout**: Every screen under `AIChat/Core/<Feature>/` separates `Interactor/`, `Router/`, `Presenter/`, and `View/`.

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
  - **[JoeRouting](https://github.com/y0ussefmohamed/JoeRouting)** (`1.0.1`) — Custom SwiftUI routing package (push, sheet, fullScreenCover, modals, queued alerts & confirmation dialogs, `onDismiss` callbacks)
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
│   ├── AIChatApp.swift              # Composition root creating CoreBuilder(interactor: CoreInteractor(...))
│   ├── Dependencies.swift           # BuildConfiguration, DependencyContainer, DevPreview
│   └── UITesting/                   # Deterministic UI test fixtures & mock service overrides
├── Core/
│   ├── Root/
│   │   ├── CoreBuilder.swift        # Builds all views, wires Presenters, wraps root stacks in CoreRouterView
│   │   ├── CoreInteractor.swift     # Protocol-oriented facade resolving all 9 managers
│   │   └── CoreRouter.swift         # Central router + CoreRouterView wrapping JoeRouting
│   ├── AppView/                     # Root view switching TabBar vs Welcome via AppViewBuilder
│   ├── TabBar/                      # TabBarView hosting Explore, Chats, and Profile stacks
│   ├── Welcome/ & Onboarding/       # Welcome, Intro, Community, Color, Completed modules
│   ├── Explore/, CategoryList/, UserChats/, Chat/, Profile/, CreateAvatar/, Settings/, DevSettings/, About/, LinkProvider/
│   │   └── Interactor/ | Router/ | Presenter/ | View/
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
