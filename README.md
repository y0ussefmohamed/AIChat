# AIChat

A production-style iOS SwiftUI application where users create custom AI avatars and have real-time AI-powered conversations with them.

Built with **Swift 6**, **SwiftUI (`@Observable`)**, **SwiftData**, **Firebase**, **Mixpanel (EU)**, **Groq / Prexzy AI**, and a custom Swift Package router (**[JoeRouting](https://github.com/y0ussefmohamed/JoeRouting)**).

> **Branch:** `RIBs` — **Lazy RIBs + Lazy `DependencyContainer`**

### Architecture Evolution Branches

This repository tracks the architectural evolution of the same app across three branches:

| Branch | Architecture | Highlights |
|---|---|---|
| `MVVM` | **MVVM + Interactor Facade** | `@Observable` ViewModels, `CoreInteractor` protocol facade, native SwiftUI `NavigationStack` / `.sheet` routing |
| `VIPER` | **VIPER + Custom Routing** | 4-folder screen modules (`Interactor`, `Router`, `Presenter`, `View`), `CoreBuilder`, `CoreRouter`, custom `JoeRouting` SPM package |
| **`RIBs`** *(current)* | **Lazy RIBs + Lazy DI** | Isolated `RootRIB`, `CoreRIB`, and `OnboardingRIB` trees, `Builder` protocol (DIP), `GlobalRouter` (ISP), lazy RIB factories, lazy `DependencyContainer` |

---

## Features

- **Custom AI Avatar Creation**: Choose character traits, action, and setting, generate custom avatar artwork via `PrexzyAIImageService`, and persist avatars to Firestore + Firebase Storage.
- **Real-Time AI Chat**: Stream live conversations via `FirebaseChatService` with AI text replies powered by `GroqAITextService`, typing indicators, seen status, chat reporting, and chat deletion.
- **Explore & Discovery**: Featured carousel, category browsing (`CategoryListView`), popular avatars, and SwiftData-backed recent avatars (`SwiftDataLocalAvatarPersistence`).
- **A/B-Tested Onboarding**: Welcome flow with Sign-In sheet, Intro, A/B-tested Community preview (`OnboardingCommunityView`), Profile Color picker, and Setup Completed flow.
- **Authentication & Account Linking**: Anonymous sign-in on launch with seamless upgrades via Sign in with Apple and Email/Password (`LinkProviderView`), plus account deletion and sign-out cleanup.
- **Analytics, Crash Reporting & Push**: Multi-sink `LogManager` dispatching to Mixpanel (EU Data Residency), Firebase Analytics, Crashlytics, and Console; local push notifications (`PushManager`); and an in-app `DevSettingsView` for live A/B test overrides.

---

## Architecture (`RIBs`)

The app is structured around **three isolated RIBs** (`Router`, `Interactor`, `Builder`) under `AIChat/Core/Root/RIBs/`, combined with **per-screen segregated protocols** (ISP) and **lazy instantiation** at both the RIB and Dependency Injection layers.

### 1. High-Level RIBs Tree

`RootRIB` owns `AppView` and switches between `loggedInRIB` and `loggedOutRIB` via `AppState.showTabBar`. Neither `CoreRIB` nor `OnboardingRIB` knows about the other; both depend only on abstractions (`Builder`, `GlobalRouter`) and synchronize through shared `@Observable` reference-type managers in `DependencyContainer`.

```mermaid
flowchart LR
    Deps["Dependencies\n(Lazy DependencyContainer)"]
    App["AIChatApp / AppDelegate"]

    subgraph RootRIB["RootRIB"]
        RB[("RootBuilder\n: Builder")]
        RI[("RootInteractor\nAuth, User, Log, AppState")]
        RR[("RootRouter\n: GlobalRouter")]
    end

    subgraph CoreRIB["CoreRIB (Lazy: loggedInRIB)"]
        CB[("CoreBuilder\n: Builder")]
        CI[("CoreInteractor\nAll Core Managers")]
        CR[("CoreRouter\n: GlobalRouter")]
    end

    subgraph OnboardingRIB["OnboardingRIB (Lazy: loggedOutRIB)"]
        OB[("OnboardingBuilder\n: Builder")]
        OI[("OnboardingInteractor\nAuth, User, Log, ABTest, AppState")]
        OR[("OnboardingRouter\n: GlobalRouter")]
    end

    GR[("GlobalRouter\ndismissScreen, dismissModal,\nshowAlert, showDialog, dismissAlert")]
    JR{"JoeRouting\nGlobalRouterView / RouterView"}

    Deps --> App
    App --> RB
    RB --> RI
    RB -. "() -> any Builder\n(showTabBar == true)" .-> CB
    RB -. "() -> any Builder\n(showTabBar == false)" .-> OB

    CB --> CI
    CB --> CR
    OB --> OI
    OB --> OR

    RR --> GR
    CR --> GR
    OR --> GR
    GR --> JR

    classDef deps fill:#EF4444,stroke:#B91C1C,color:#FFFFFF
    classDef builder fill:#BAE6FD,stroke:#0284C7,color:#0C4A6E
    classDef interactor fill:#FEF08A,stroke:#CA8A04,color:#713F12
    classDef router fill:#E9D5FF,stroke:#9333EA,color:#581C87
    classDef routing fill:#4C1D95,stroke:#2E1065,color:#FFFFFF

    class Deps,App deps
    class RB,CB,OB builder
    class RI,CI,OI interactor
    class RR,CR,OR,GR router
    class JR routing
```

### 2. Detailed Layer Architecture (`CoreRIB` & Shared Data Layer)

Representative screens are shown below (`Explore`, `Chat`, `Profile`, `Settings`) to keep the diagram readable; all other Core screens (`CategoryList`, `UserChats`, `CreateAvatar`, `DevSettings`, `About`, `LinkProvider`) and Onboarding screens (`Welcome`, `OnboardingIntro`, `OnboardingCommunity`, `OnboardingColor`, `OnboardingCompleted`, `LinkProvider`) follow the exact same pattern through their respective RIB.

```mermaid
flowchart LR
    %% Composition & DI
    Deps["Dependencies\n(Lazy DependencyContainer)"]
    RB[("RootBuilder")]
    CB[("CoreBuilder")]

    Deps --> RB
    RB -. "lazy () -> any Builder" .-> CB

    %% Views (Representative Sample)
    V1{"ExploreView"}
    V2{"ChatView"}
    V3{"ProfileView"}
    V4{"SettingsView"}

    CB --> V1
    CB --> V2
    CB --> V3
    CB --> V4

    %% UI Components
    subgraph UIComponents["UI Components"]
        direction TB
        C1["HeroCellView / CarouselView / CategoryCellView"]
        C2["ChatBubbleView / RecentsCellView / CustomListCellView"]
        C3["CustomModalView / ProfileModalView / AnyAppAlert"]
        C4["AsyncCallToActionButton / ImageLoaderView / TypingIndicatorView"]
    end

    V4 --- UIComponents

    %% Presenters
    P1["ExplorePresenter"]
    P2["ChatPresenter"]
    P3["ProfilePresenter"]
    P4["SettingsPresenter"]

    V1 <--> P1
    V2 <--> P2
    V3 <--> P3
    V4 <--> P4

    %% Screen Router Protocols (ISP)
    R1{{"ExploreRouter"}}
    R2{{"ChatRouter"}}
    R3{{"ProfileRouter"}}
    R4{{"SettingsRouter"}}

    P1 --> R1
    P2 --> R2
    P3 --> R3
    P4 --> R4

    %% Concrete RIB Router & GlobalRouter & JoeRouting
    CR[("CoreRouter")]
    GR[("GlobalRouter")]
    RV{"GlobalRouterView\n(JoeRouting RouterView)"}

    R1 --> CR
    R2 --> CR
    R3 --> CR
    R4 --> CR
    CR --> GR
    GR --> RV

    %% Screen Interactor Protocols (ISP)
    I1{{"ExploreInteractor"}}
    I2{{"ChatInteractor"}}
    I3{{"ProfileInteractor"}}
    I4{{"SettingsInteractor"}}

    P1 --> I1
    P2 --> I2
    P3 --> I3
    P4 --> I4

    %% Concrete RIB Interactor
    CI[("CoreInteractor")]

    I1 --> CI
    I2 --> CI
    I3 --> CI
    I4 --> CI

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
    classDef ribRouter fill:#E9D5FF,stroke:#9333EA,color:#581C87
    classDef routerView fill:#4C1D95,stroke:#2E1065,color:#FFFFFF
    classDef screenInteractor fill:#FACC15,stroke:#CA8A04,color:#422006
    classDef ribInteractor fill:#FEF08A,stroke:#CA8A04,color:#713F12
    classDef manager fill:#FB923C,stroke:#EA580C,color:#431407
    classDef service fill:#FED7AA,stroke:#EA580C,color:#7C2D12
    classDef model fill:#F3E8FF,stroke:#A855F7,color:#581C87
    classDef uiComp fill:#DBEAFE,stroke:#3B82F6,color:#1E3A8A

    class Deps deps
    class RB,CB builder
    class V1,V2,V3,V4 view
    class P1,P2,P3,P4 presenter
    class R1,R2,R3,R4 screenRouter
    class CR,GR ribRouter
    class RV routerView
    class I1,I2,I3,I4 screenInteractor
    class CI ribInteractor
    class M_Auth,M_User,M_Avatar,M_Chat,M_AI,M_Log,M_AB,M_Push,M_State manager
    class S_Auth,S_UserR,S_UserL,S_AvR,S_AvL,S_ImgUp,S_Chat,S_AIText,S_AIImg,S_Log,S_AB,S_Push,S_State service
    class Mod_Auth,Mod_User,Mod_Av,Mod_Chat,Mod_Log,Mod_AB,Mod_Push model
    class C1,C2,C3,C4 uiComp
```

### Key Architectural Principles

- **Lazy RIBs**: `RootBuilder` accepts `loggedInRIB: () -> any Builder` and `loggedOutRIB: () -> any Builder`, and `AppViewBuilder` stores `@ViewBuilder` closures (`() -> TabbarView` / `() -> OnboardingView`). Neither `Core` nor `Onboarding` is instantiated until `showTabBar` selects that branch.
- **Lazy `DependencyContainer`**: `Dependencies.init` registers non-launch-critical managers via deferred factory closures (`factories: [String: () -> Any]`). Each manager and its underlying services (e.g., `AvatarManager` + SwiftData `ModelContainer`) are instantiated and cached only on the first `resolve(_:)` call, while `LogManager` initializes eagerly at launch for Mixpanel/Crashlytics/Analytics.
- **Interface Segregation Principle (ISP)**: Every screen declares minimal `*Interactor` and `*Router` protocols exposing only what its Presenter uses. Concrete RIB types (`RootInteractor`, `CoreInteractor`, `OnboardingInteractor`, `CoreRouter`, `OnboardingRouter`) conform via empty extensions. Shared screens like `LinkProvider` simply conform both `Core` and `Onboarding`.
- **Isolated Custom Routing (`JoeRouting`)**: `import JoeRouting` is strictly confined to `AIChat/Core/Root/RIBs/`. Views contain zero `NavigationStack`, `.sheet`, `.fullScreenCover`, `.alert`, `.confirmationDialog`, or `@Environment(\.dismiss)` modifiers.
- **Per-Screen 4-Folder Module Layout**: Every feature under `AIChat/Core/<Feature>/` separates `Interactor/`, `Router/`, `Presenter/`, and `View/`.

---

## Managers & Services Reference

| Manager | Used By RIB(s) | Production / Dev Service(s) | Mock Service(s) | Domain Model(s) |
|---|---|---|---|---|
| `AuthManager` | Root, Onboarding, Core | `FirebaseAuthServices` | `MockAuthService` | `UserAuthInfo` |
| `UserManager` | Root, Onboarding, Core | `FirebaseUserService`, `FileManagerUserPersistence` | `MockUserService`, `MockUserPersistence` | `UserModel` |
| `LogManager` | Root, Onboarding, Core | `MixpanelService` (EU), `FirebaseAnalyticsService`, `FirebaseCrashlyticsService`, `ConsoleService` | `ConsoleService` | `LoggableEvent`, `LogType` |
| `AppState` | Root, Onboarding, Core | `@UserDefault` (`showTabBar`) | In-memory `AppState(showTabBar:)` | `Bool` |
| `ABTestManager` | Onboarding, Core | `FirebaseABTestService` (Prod), `LocalABTestService` (Dev) | `MockABTestService` | `ActiveABTests`, `CategoryRowTestOption` |
| `AIManager` | Core *(lazy)* | `GroqAITextService`, `PrexzyAIImageService` | `MockAITextService`, `MockAIImageService` | `String`, `UIImage` |
| `AvatarManager` | Core *(lazy)* | `FirebaseAvatarService`, `SwiftDataLocalAvatarPersistence`, `FirebaseImageUploadService` | `MockAvatarService`, `MockLocalAvatarPersistence` | `Avatar`, `AvatarEntity`, `CharacterOption` |
| `ChatManager` | Core *(lazy)* | `FirebaseChatService` | `MockChatService` | `Chat`, `ChatMessage`, `ChatReport` |
| `PushManager` | Core *(lazy)* | `LocalPushNotificationService` | `LocalPushNotificationService` | `PushNotificationRequest` |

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
│   ├── AIChatApp.swift              # Composition root wiring RootBuilder with lazy Core & Onboarding RIBs
│   ├── Dependencies.swift           # BuildConfiguration, lazy DependencyContainer, DevPreview
│   └── UITesting/                   # Deterministic UI test fixtures & mock service overrides
├── Core/
│   ├── Root/
│   │   └── RIBs/
│   │       ├── GlobalRouter.swift   # Shared routing protocol + GlobalRouterView (JoeRouting wrapper)
│   │       ├── RootRIB/             # RootBuilder (+ Builder protocol), RootInteractor, RootRouter
│   │       ├── CoreRIB/             # CoreBuilder, CoreInteractor, CoreRouter
│   │       └── OnboardingRIB/       # OnboardingBuilder, OnboardingInteractor, OnboardingRouter
│   ├── AppView/                     # Root view switching TabBar vs Onboarding via AppViewBuilder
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
