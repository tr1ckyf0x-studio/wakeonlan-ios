# Awake — Wake on LAN for iOS

## Overview

iPhone app that wakes computers on the local network by sending a Wake-on-LAN magic packet.
UIKit, Swift, targeting iOS 17.0+. Ships on the App Store as **Awake**.

- Bundle ID: `com.tr1ckyf0x.wake-on-lan` (Siri extension: `com.tr1ckyf0x.wake-on-lan.intent`)
- App Store ID: `1575138731`
- App Group (shared Core Data store): `group.com.tr1ckyf0x.wake-on-lan.shared`
- `TARGETED_DEVICE_FAMILY = 1` — iPhone only, portrait only

## Design source (v2)

**The design is edited in Penpot, and implementation reads it there.** Self-hosted at
<https://penpot.tr1ckyf0x.dev> (studio VPN only), file `Awake`,
`2ba55fd1-904e-8103-8009-22af18c175c0`, on three pages:

| Page | Holds |
|------|-------|
| `Экраны v2` | the five accepted screens of tour `3a` |
| `Вне v2` | `3a · Новая группа`, the `3b` host-state study, and the rejected variants `4a`, `3c` (three screens), `5a` and `5b` |
| `Дизайн-система` | eleven sections, the contrast audit among them |

Behind them is a library of 39 components and 74 tokens, in `global` plus `theme/light` and
`theme/dark`. A board id in the URL opens a single screen, so the per-screen links recorded in
epics AW-2 — AW-6 go straight to one.

**Where Penpot and the vendored markup disagree, Penpot wins.** The port deliberately followed the
code rather than the markup — natural line height instead of the CSS `1`, `Shadow.accent`, a square
menu tile, the corrected `text-tertiary` — which is also why it is not a copy. It predicts the app;
the markup records what was first drawn.

### The vendored markup, kept as the record

`docs/design/` still holds the HTML the design was drawn in, and
[`docs/design/README.md`](docs/design/README.md) lists what each file holds. It is **not** what a
screen is built from any more. It stays because eleven of the twelve screens are still unwritten and
a port cannot be checked against itself; it goes once the SwiftUI half catches up, as a task of its
own.

| What | Where |
|------|-------|
| The accepted assembly — tour `3a` is the chosen variant | `docs/design/Awake Green Combo.dc.html` |
| The design system, eight sections | `docs/design/Awake Design System.dc.html` |
| The components, lifted out of the assembly | `docs/design/Awake Components.dc.html` |
| Device and UI icons, plus the owl | `docs/design/icons/*.svg` |
| Frozen tours 1 and 2, and the seven conflicts | `docs/design/Awake iOS 26 Redesign.dc.html`, `docs/design/Awake Conflicts.dc.html` |

Screens are named by the tour-and-card label the markup carries, so grep for it:
`grep -o 'data-screen-label="[^"]*"'` lists all twelve, `3a · О приложении` among them. Cards
`4a` (the list mid-load) and `4b` (the status alphabet) assume a host poll the app does not
perform, so where they disagree with `3a`, `3a` wins.

Reading one of these files takes two tricks. Each opens with an inline
`<svg width="0" height="0">` sprite of `<symbol id="ic-…">` definitions, all on one line and a
quarter of the file — strip it with `grep -v 'svg width="0"'` or the markup is buried under path
data. And a section's number is a `<span>` on the line *above* its `<h2>`, so find a section by
its `<!-- ═══ ТИТУЛ ═══ -->` banner instead; section `08` «Контраст», the audit, is the one with
no banner.

**Read the write-ups before the source.** Every decision taken from the design is in
`docs/superpowers/specs/2026-12-06-swiftui-migration-design.md`, the order of work is in the plan
beside it, and the colours are already in
`Wake On Lan/Resources/Assets/Colors.xcassets/DesignSystem/`. All three together are a fraction
of 900 KB of mockup markup, and the design document is the only place that records what `3a` is
built *minus* — host groups, and host polling with its response times — and that the seven
questions `Awake Conflicts.dc.html` still asks out loud are settled.

**`MANIFEST.sha256` has nothing left to compare against.** It guarded the vendored copy against
drifting from Claude artifact `cd93b353-c66c-4ad4-97b1-80bcdf9a4e78`, where the design used to be
edited — and that artifact is frozen now, as is the retired standalone Claude Design project
`c668bd3e-…` that the `DesignSync` tool read before it. Neither is edited any more, neither tool
exists; nothing should reach for them. The manifest records the state the Penpot port was made
from, and that is all it is now good for.

### Where the v2 design system applies

**Only to new SwiftUI components, under `Wake On Lan/SwiftUI/`.** The existing UIKit screens keep the
neumorphic palette (`LegacyPrimary`, `LegacySecondary`, `LegacySecondaryVariant`, `Shadow/*`) and are
not restyled: they are being replaced, not updated. Never repaint a UIKit view with a
`DesignSystem/*` colour, and never give a new SwiftUI component a `Legacy*` one — the two palettes
mark which half of the migration a view belongs to, and mixing them destroys that signal.

### One library, on a 4 pt grid

A new SwiftUI component writes no raw numbers and no colour literals. Everything comes from one
library in `Wake On Lan/SwiftUI/DesignSystem/`, and **a component never has a values file of its
own**. Every scale is nested in the `DesignSystem` namespace and written out in full at the call
site — `DesignSystem.Spacing.m` — which is how colour already reads, `Color(.DesignSystem.accent)`,
where that second `DesignSystem` is the asset catalogue's own folder:

| Type | Holds |
|------|-------|
| `DesignSystem.Grid` | the 4 pt step every geometric value is a multiple of, written as `Grid.x(4)` |
| `DesignSystem.Radius` | corner radii, `s`…`xxl` — 8, 12, 16, 24, 32 |
| `DesignSystem.Spacing` | gaps and padding, `xxs`…`xxxl` — 4, 8, 12, 16, 20, 24, 32, 48 |
| `DesignSystem.IconSize` | glyph sizes, `s`…`xxl` — 12, 16, 20, 24, 52. Measured against the text beside them, so a scale of their own |
| `DesignSystem.Size` | squares and control heights, `xxs`…`xxl` — 8, 32, 40, 48, 56, 76, 104. Sparse: these are the ones the design draws |
| `DesignSystem.Stroke` | line weights — `thin` 1, `thick` 2. **Off the grid on purpose**; a weight is not a distance |
| `DesignSystem.TextStyle` | the type scale, applied as `.textStyle(.rowTitle)` — never a bare `.font`, which drops the tracking. **Not on the grid**: type has its own steps |
| `DesignSystem.Shadow` | the shadow colours of section 01 with their geometry, applied as `.shadow(.accent)` |
| `DesignSystem.Gradient` | the gradient fills, colour and geometry together, as `DesignSystem.Gradient.aboutHeader`. The unit points carry the proportions of the box the design drew on: a CSS angle is angle-true, `UnitPoint` is box-relative |
| `DesignSystem.Motion` | the pulse of section 04 |
| `Colors.xcassets/DesignSystem/` | every colour, as `Color(.DesignSystem.accent)`, translucent fills included |
| `Assets.xcassets/DesignSystem/` | the v2 artwork, as `Image(.DesignSystem.owl)`. The pre-v2 `Logo/Owl.imageset` is still what the UIKit screens use |
| `DesignSystemCatalogue` | preview-only: the whole library drawn, in both themes |

There is no short alias for the namespace. `DesignSystem.Spacing.m` is wide but says what it is,
and one `typealias` would be a second name every reader has to learn to save eleven characters.
Adding one later is a single line if the width ever grates.

Four rules follow from there, and the first two each replace a doctrine that used to say the
opposite:

1. **Scales are named by step, never by what uses them.** `Radius.m`, not `Radius.tile`;
   `IconSize.l`, not `Size.menuTileGlyph`. A library that names a component is that component's
   metrics file wearing a different hat — which is what the first attempt at this produced. The
   cost is real: a step does not say where it belongs. A semantic alias over a step earns its place
   only once a role has repeated across two or three screens; none has yet.
2. **A token's name is a label, not a licence.** If the design draws 24 for something, use
   `Radius.xl`, whatever that element is called. Matching by value is reuse. The rule that a radius
   assigned to one role may not be used for another is what forced a metrics file per component,
   and it is gone.
3. **A value the design draws, but the library lacks, is added to the library** as a step, once. It
   is never written in the view, and never in a file belonging to one component.
4. **A value the design does not draw is not a token.** A pressed state the design never specifies
   is an implementation choice: a `private let` beside the view that invented it, where it reads as
   ours rather than theirs.

A dimension that fits no step and belongs to one component is a sign that the **layout should
produce it rather than state it**. A menu tile is 124 pt of content in the mockups because CSS
needs a number there; in SwiftUI it is a glyph, a minimum gap and a title, with the grid row
equalising its siblings — and 124 appears nowhere.

### Ten colours are derived from `Accent`, and nothing checks them

Changing the accent means recomputing all ten by hand. They fall into two groups, and the second
is the expensive one:

| Asset | Relation to `Accent` |
|-------|----------------------|
| `ShadowAccent` | the same hue at 38 %. The design writes 75 %, which assumes the spread it shrinks the shadow by; without spread that renders twice as bright — see ``Shadow/accent`` |
| `ChipAccent` | the same hue at 18 % |
| `GradientAccent` | the same hue at 26 % — the first stop of the about header's wash |
| `FocusAccent` | the same hue at 14 % — the halo around a focused field |
| `NoteAccent` | the same hue at 10 % — the fill of a note |
| `NoteStrokeAccent` | the same hue at 28 % — the outline of a note |
| `StatusGlow` | the same hue, opaque on dark and transparent on light, because the design turns the glow off there |
| `AccentText` | darkened to `#49601C` for the light theme |
| `AccentEdge` | darkened to `#5E7A29` for the light theme |
| `StatusOn` | the same `#5E7A29` on light |

The first seven are plain alpha derivations and can be recomputed mechanically. The last three
were computed for contrast by the audit in section `08` of the design, where the accent itself
measures 1.41 : 1 against the light background and fails — so a new accent needs that audit run
again, not a hue swap.

Nothing catches a stale derivative: the asset catalogue has no notion of one colour depending on
another, the build stays green, and the mistake is visible only on screen, in one theme.

The design was drawn in CSS by eye and does not obey the grid on its own — 219 of its 297 radii
missed it. `Scripts/snap_design_to_grid.py` is the pass that fixed that, and it is re-runnable if
the design is exported again.

Only two things stay as literals: a structural `spacing: 0`, and the chrome of a preview catalogue,
which is not product UI.

The SwiftUI screens are built separately from the UIKit ones rather than in place, so both flows
exist side by side until the SwiftUI half is complete; the UIKit screens are deleted only then. Which
flow is shown at runtime is a decision made where the root view controller is built.

## Architecture

**VIPER** modules + **RouteComposer** for navigation, with a plugin-based app lifecycle.

- **Modules** (`Wake On Lan/Modules/`): each screen is a VIPER stack — `Factory`, `ViewController`, `View`, `Presenter`, `Interactor`, `Contract`, `Routes`. Every module directory has its own `CLAUDE.md`.
- **Frameworks** (`Wake On Lan/Frameworks/`): in-target shared code — router wrappers, UI components, resources, IAP.
- **SharedCode** (`SharedCode/`): real framework targets shared with the Siri extension — `CoreDataService`, `WakeOnLanService`, `WOLSharedProtocolsAndModels`.

### Key architectural decisions

- **Composition roots are Factories.** Every module has a `Factory` conforming to `RouteComposer.Factory` that constructs and wires the whole stack. Dependencies are resolved *inside* `build(with:)`, mostly from `.shared` singletons. The UIKit
  half has no container and is not being rewired — see "Dependency injection" below.
- **Navigation is data.** A `Route` (`Frameworks/SharedRouter/Core/Route.swift`) wraps a closure. Presenters conform to `Navigates` and call `navigate(to: router?.someRoute())`. Concrete routes live in `Wake On Lan/Routes/` as `WOLRouter` extensions, one file per destination module.
- **Modules declare what they need, not where they go.** Each module owns a `<Module>Routes` protocol; `WOLRouter` conforms to all of them (`Routes/Routes.swift`).
- **Delegate-based module output.** A module that must report back takes its caller as `Context` (see `ChooseIconFactory.Context = ChooseIconModuleOutput`).
- **Plugin-based lifecycle.** `AppDelegate` and `SceneDelegate` are thin hosts holding arrays of plugins that conform to `UIApplicationDelegate` / `UIWindowSceneDelegate`. See “App lifecycle” below.
- **Weak shared instances.** `CoreDataService`, `WakeOnLanService`, and `IAPManager` use `ProvidesWeakSharedInstanceTrait` from the `shared-frameworks` package: `.shared` returns the live instance if one exists, otherwise creates a new one held **weakly**. A service therefore lives only as long as something retains it — see “Gotchas”.
- **Programmatic UI only.** No storyboards or xibs except `LaunchScreen.storyboard`. Layout is SnapKit. The visual style is neumorphic (“soft UI”), implemented in `Frameworks/WOLUIComponents/SoftUI`.

## Directory structure

```
.
├── Wake On Lan/                     # App target sources (note: folder is "Lan", target is "Wake On LAN")
│   ├── AppDelegate.swift            # @main, process-level plugin host
│   ├── SceneDelegate.swift          # scene-level plugin host
│   ├── RootViewControllerFactory.swift  # builds HostList inside WOLNavigationController
│   ├── AppDelegatePlugins/          # DDLog, Firebase, navigation bar appearance, StoreKit observer
│   ├── SceneDelegatePlugins/        # window configuration
│   ├── Modules/                     # VIPER screens (each has its own CLAUDE.md)
│   │   ├── HostList/                # root screen: list of hosts, tap to wake
│   │   ├── AddHost/                 # AddHostForm + ChooseIcon submodules
│   │   ├── AboutScreen/             # about + menu (rate, GitHub, share, donate)
│   │   └── DonateScreen/            # in-app purchase donations
│   ├── Frameworks/                  # in-target shared code (NOT separate targets)
│   │   ├── SharedRouter/            # Route, Navigates, WOLRouter (RouteComposer wrappers)
│   │   ├── WOLUIComponents/         # SoftUI, EmptyView, SpinnerView, StateableView,
│   │   │                            #   WOLNavigationController, bottom-sheet presentation
│   │   ├── WOLResources/            # HostIcon, BundleInfoProvider
│   │   ├── SharedExtensions/        # Foundation/UIKit/CoreGraphics extensions
│   │   └── IAPManager/              # StoreKit 1 wrapper used by DonateScreen
│   ├── Resources/
│   │   ├── Strings/Localizable.xcstrings   # the ONLY localization source (en + ru)
│   │   └── Assets/                  # Assets.xcassets + Colors.xcassets
│   ├── Info.plist
│   └── Wake on LAN.entitlements     # app group, multicast, Siri, APS
├── SharedCode/                      # framework targets shared with the Intent extension
│   ├── CoreDataService/             # Host model, migrations, CRUD/move workers
│   ├── WakeOnLanService/            # magic packet builder + UDP send
│   └── WOLSharedProtocolsAndModels/ # cross-target protocols and value types
├── Intent/                          # Siri app extension (WOLIntentHandler)
├── IntentSharedSources/             # Intents.intentdefinition + its localization, built into both targets
├── SharedCodeTests/                 # unit tests over SharedCode/ (Swift Testing, no host app)
├── Configs/                         # xcconfig files — the source of truth for build settings
├── fastlane/                        # Fastfile, Matchfile, Appfile, encrypted api_key.json
├── project.yml                      # XcodeGen spec: targets, sources, dependencies
├── mise.toml                        # pinned CLI tools; mise.lock beside it holds their checksums
└── .swiftlint.yml
```

## App lifecycle

Two plugin hosts, split by what actually happens once per process versus once per UI scene.

| Host | File | Plugins | Runs |
|------|------|---------|------|
| `AppDelegate` | `Wake On Lan/AppDelegate.swift` | `DDLogAppDelegatePlugin`, `FirebaseAppDelegatePlugin`, `NavigationBarAppearanceAppDelegatePlugin`, `IAPAppDelegatePlugin` | once per process |
| `SceneDelegate` | `Wake On Lan/SceneDelegate.swift` | `WindowConfigurationSceneDelegatePlugin` | on every scene connect |

A plugin is just an object conforming to `UIApplicationDelegate` / `UIWindowSceneDelegate`; the host iterates its array and forwards the callback.

**Do not move process-level plugins into `SceneDelegate`.** `scene(_:willConnectTo:)` can run more than once in a single process (the system disconnects a background scene and reconnects it), and `FirebaseApp.configure()` traps on the second call while `DDLog.add` would duplicate every log line.

`IAPAppDelegatePlugin` does no configuration at all — it exists purely to hold `IAPManager.shared`
strongly. The instance is a weak singleton, so without a process-lifetime owner the StoreKit
transaction observer would only be registered while the Donate screen is on screen.

Adding a forwarded callback requires editing the host: it forwards only the methods it explicitly implements.

## Debug menu and the SwiftUI flow

The app is mid-rewrite: the UIKit screens and the SwiftUI ones both exist, and which set runs is a
feature flag. `RootViewControllerFactory.build()` asks `ProvidesAppFlowFlags` and returns either the
UIKit `WOLNavigationController` stack or a `UIHostingController` around `SwiftUIFlowRootView`. The
hosting controller is the seam; it goes away with the last UIKit screen.

| Piece | Where |
|-------|-------|
| The question the app asks | `Wake On Lan/FeatureFlags/ProvidesAppFlowFlags.swift` — no FoxDebug dependency, so Release answers it with `DefaultAppFlowFlags` (always UIKit) |
| The flags themselves | `Wake On Lan/Debug/AwakeFeatureFlags.swift` — `@FeatureFlagContainer` / `@FeatureToggle` from FoxFeatureToggle |
| The toggle stack | `Wake On Lan/Debug/DebugFeatureToggles.swift`, owned for the process by `DebugAppDelegatePlugin` |
| The gesture | `Wake On Lan/Debug/ShakeDetectingWindow.swift`, installed by `WindowConfigurationSceneDelegatePlugin` |

**Shake the device to open the menu** — ⌃⌘Z in the simulator. The gesture is caught at the window,
not in a view controller, precisely because the root is swapped between two flows: anything attached
to a screen would need attaching twice.

Overrides are stored in `UserDefaults` under `FoxFeatureToggle.override.<flagKey>`, so a flag
survives a relaunch. To flip one without the menu:

```bash
xcrun simctl spawn booted defaults write com.tr1ckyf0x.wake-on-lan FoxFeatureToggle.override.swiftUIFlow -string forceEnabled
```

Editing the container's plist by hand does **not** work — `cfprefsd` caches it and writes its own
copy back over yours.

**FoxDebug links into Release too.** XcodeGen has no per-configuration dependencies, so the package
is declared unconditionally and every call site is wrapped in `#if DEBUG`. The menu is unreachable
from a Release build; the framework still ships. `AwakeFeatureFlags.swiftUIFlow` is `.development`
stage, so no remote value can ever switch a user onto the unfinished rewrite.

**Resolving FoxDebug needs `git-lfs` inside Xcode's own toolchain.** From 4.0.2 the package keeps its
snapshot references in Git LFS and names the LFS server in `.lfsconfig`, because SwiftPM clones a
package from a local mirror rather than from its origin and git-lfs derives no endpoint from a path on
disk. Naming the server fixes the endpoint; it does not put git-lfs where Xcode looks for it. Without
the symlink the resolve fails with "Couldn't check out revision", and the reason only appears in
`DerivedData/<App>-*/Logs/Package/*.xcactivitylog`. **The symlink has to be redone after every Xcode
update**, since it points into the app bundle:

```bash
ln -s /opt/homebrew/bin/git-lfs "$(xcode-select -p)/usr/bin/git-lfs"
```

## Build system

### Prerequisites

```bash
make bootstrap    # mise tools + links in .bin, bundle install, XcodeGen project
```

`Wake On LAN.xcodeproj` is **generated** and must never be edited by hand — change `project.yml` and re-run `mise exec -- xcodegen`.

### Tools (via mise, pinned in `mise.toml`)

| Tool | Version | Purpose |
|------|---------|---------|
| XcodeGen | 2.49.1 | Generates `.xcodeproj` from `project.yml` |
| SwiftLint | 0.65.1 | Linting; runs as a pre-build script phase |
| xcbeautify | 3.2.1 | `xcodebuild` output formatter used by fastlane |

mise downloads the release binaries and checks them against the SHA-256 in `mise.lock`. To bump a
tool, edit `mise.toml`, run `mise lock --platform macos-arm64`, commit both files, and run
`make bootstrap` again: the links in `.bin` name a version. The CI image carries the usual versions,
and one it lacks is downloaded in the job in about a second.

**Never link `xcodegen` into `.bin`.** The release archive keeps `SettingPresets` beside the binary,
and through a symlink XcodeGen does not find them. It prints `No "iOS" settings found`, exits with 0
and writes a project without its default build settings, the `CLANG_WARN_*` block among them.
`swiftlint` and `xcbeautify` are single files, so their links are safe. They exist so that the build
phase and fastlane do not depend on `mise` being on `PATH`.

### Build settings (`Configs/`)

Every build setting lives in an xcconfig; `project.yml` describes targets, sources and dependencies
and carries almost no settings.

`Base.xcconfig` is attached **once, at project level** (the top-level `configFiles:` key) and covers
every target — Swift 6, warnings-as-errors, team, versions, iPhone-only. The rest are attached per
target:

```
Base.xcconfig                          # project level, applies to every target
App.xcconfig                           # app target: bundle id, entitlements, string-symbol generation
├── AppDebug.xcconfig                  # development identity + profile
└── AppRelease.xcconfig                # distribution identity + profile, dSYM, dead stripping
Intent.xcconfig                        # Siri extension
├── IntentDebug.xcconfig
└── IntentRelease.xcconfig
Framework.xcconfig                     # shared by the SharedCode/ frameworks
├── CoreDataService.xcconfig           # each one only adds its bundle identifier
├── WakeOnLanService.xcconfig
└── WOLSharedProtocolsAndModels.xcconfig
SharedCodeTests.xcconfig               # the test bundle
```

The chain used to run `Base` → `App`/`Intent`/`Framework` through `#include`, on the belief that a
project-level attachment would lose to XcodeGen's presets. It does not — see below. Collapsing it was
verified by diffing `-showBuildSettings` for all six targets in both configurations before and after:
7345 lines, identical.

**XcodeGen omits every preset the attached xcconfig already declares.** It parses the file, follows
its `#include` chain, and then writes only the presets the file left undefined. This holds at target
level and at project level alike, so a setting kept in `Configs/` wins because the file declares it,
not because of where the file is attached. Measured against XcodeGen 2.46.0, the pin at the time:
declaring `TARGETED_DEVICE_FAMILY` in an xcconfig leaves the key out of `project.pbxproj` entirely
and resolves to the declared value; deleting the line makes XcodeGen write `"1,2"` back. The same
holds for `SWIFT_VERSION` and `IPHONEOS_DEPLOYMENT_TARGET` from a *project*-level file, and the
deployment target does not fall through to the SDK when `options.deploymentTarget` is absent, as
long as an xcconfig supplies it.

The four-file `#include` chain is therefore convention rather than necessity: attaching
`Base.xcconfig` once through a project-level `configFiles:` key would behave identically. Only
`options.deploymentTarget` still lives in `project.yml`, and only because nothing has moved it yet.

The one exception runs the other way. `INFOPLIST_FILE` is **not** a preset — XcodeGen detects the
plist from the target's sources and writes the setting into the target's own build settings, which do
outrank the target's xcconfig. The lines in `App.xcconfig` and `Intent.xcconfig` are inert.

> This paragraph replaces one that claimed the exact opposite: that a project-level xcconfig loses to
> the presets, that `TARGETED_DEVICE_FAMILY` had to stay in `project.yml`, and that the deployment
> target would fall through to the SDK. All three were wrong, and being wrong in that direction is
> the expensive kind — it tells you to avoid something that works. Settle a precedence question by
> regenerating and grepping `project.pbxproj`, never by reading prose, this paragraph included.

### Xcode's project-setting recommendations

Xcode's "Validate Project Settings" dialog edits `Wake On LAN.xcodeproj`, which is generated — its
changes vanish at the next `xcodegen` run. The recommendations are therefore accepted in `Configs/`
instead, and the dialog itself should always be dismissed with Cancel.

| Setting | Where | Note |
|---------|-------|------|
| `ENABLE_USER_SCRIPT_SANDBOXING` | `Base.xcconfig` = YES, `App.xcconfig` = NO | The app target is the only one with script phases, and both need what the sandbox denies |
| `ENABLE_MODULE_VERIFIER` (+ `MODULE_VERIFIER_SUPPORTED_LANGUAGES`, `..._LANGUAGE_STANDARDS`) | `Framework.xcconfig` | The three `SharedCode/` frameworks each emit a `-Swift.h` and a modulemap, so there is a real module to verify. The task shows up as `VerifyModule` in the build log |
| `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` | `Base.xcconfig` = YES | Adds `Color`/`UIColor`/`Image` accessors on top of the default `ColorResource` symbols |
| `STRING_CATALOG_GENERATE_SYMBOLS` | `Base.xcconfig` = YES | Was on the app target alone; the validation asks for it project-wide, and `Intent` has its own catalog |

Two of these have teeth:

**Script sandboxing cannot be switched on for the app target.** `Swiftlint` lints the whole tree
against `.swiftlint.yml` at the repository root; sandboxed, it reports the config as
"you don't have permission to view it" and then fails with "No lintable files found". `Crashlytics`
walks `DerivedData` for dSYMs and uploads them, so it needs filesystem breadth *and* the network.
Declaring the tree as `inputFiles` would mean enumerating every Swift file and would still leave the
upload blocked.

**An asset may not be named after a member of `SwiftUI.Color`, `UIColor` or `Image`.** With the
symbol extensions on, the generator refuses to shadow the system member and writes `#warning` in its
place — which `SWIFT_TREAT_WARNINGS_AS_ERRORS` turns into a build failure. This is why the
neumorphic colours are `LegacyPrimary` / `LegacySecondary` / `LegacySecondaryVariant`: `Primary` and
`Secondary` collided with `Color.primary` and `Color.secondary`. The `Legacy` prefix also makes the
whole pre-v2 palette one grep when it is finally deleted.

### Targets

| Target | Type | Notes |
|--------|------|-------|
| `Wake On LAN` | application | The app. Sources: `Wake On Lan/` + `IntentSharedSources` |
| `Intent` | app-extension | Siri intent handler |
| `CoreDataService` | framework | Host storage, shared with `Intent` |
| `WakeOnLanService` | framework | Magic packet + UDP, shared with `Intent` |
| `WOLSharedProtocolsAndModels` | framework | Cross-target protocols/models |

### Build configurations and schemes

- Configurations: `Debug`, `Release`
- Shared schemes: `Wake On LAN`, `Intent` (generated from the `scheme:` key on those targets).
  The frameworks have no shared scheme; `xcodebuild` autocreates one per target on demand.

```bash
xcodebuild -project "Wake On LAN.xcodeproj" -scheme "Wake On LAN" \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

> Building with `CODE_SIGNING_ALLOWED=NO` produces a binary **without entitlements**, so the App Group
> is unavailable and `CoreDataService.init()` hits `fatalError("Persistent container URL is unavailable")`
> at launch. To actually run the app, build with ad-hoc signing (`CODE_SIGN_IDENTITY="-"`).

## Dependencies (SPM, pinned in `project.yml`)

| Package | Version | Purpose |
|---------|---------|---------|
| CocoaLumberjack | 3.10.0 | Logging (`DDLogInfo` / `DDLogError` / `DDLogWarn`) |
| firebase-ios-sdk | 13.3.0 | `FirebaseCore` + `FirebaseCrashlytics` |
| RouteComposer | 2.22.3 | Navigation engine behind `WOLRouter` |
| SFSafeSymbols | 7.0.0 | Compile-time-checked SF Symbols |
| Factory | 3.7.1 | DI container for the SwiftUI half (`FactoryKit`) |
| FoxDebug | 4.0.2 | Debug menu and feature flags (`FoxDebugMenu`, `FoxFeatureToggle`, `FoxFeatureToggleUI`) |
| SnapKit | 6.0.0 | Auto Layout DSL |
| shared-frameworks | 3.0.0 | `PersistenceCore`, `SharedProtocolsAndModels`, `SharedMacros` |

### Dependency injection

Two mechanisms, split the same way the design system is: **Factory for the SwiftUI half, nothing new
for the UIKit half.** The UIKit screens build their dependencies inside each VIPER `Factory` and are
being deleted rather than rewired.

Everything the SwiftUI half resolves is registered in one file,
`Wake On Lan/SwiftUI/DI/Container+Registrations.swift`, as computed `Factory<T>` properties on
`Container`, and consumed with `@Injected(\.key)`. A preview or a test overrides one with
`Container.shared.key.register { … }`. The shape follows `numia-ios`, which is where this pattern
is already in use.

**`Factory` means two different types in this target.** `RouteComposer.Factory` is what every VIPER
module's entry point conforms to; `FactoryKit.Factory` is the container's registration type. They
only collide in a file that imports both, which today is no file at all — the registrations file
imports `FactoryKit` alone, and the VIPER factories import `RouteComposer` alone. Keep it that way,
or spell the module out.

**Register the value, not the provider, when the provider is expensive.** `bundleInfo` is a
`Factory<BundleInfo>` rather than a `Factory<ProvidesBundleInfo>` because
`BundleInfoProvider.fetchBundleInfo()` reads and decodes `Info.plist` on every call and traps when
it cannot; a view that held the provider would pay that on every render.

**The weak singletons do not fit the container yet.** `CoreDataService`, `WakeOnLanService` and
`IAPManager` are held in a `static weak var` and die when their last owner does (see "Gotchas").
Factory's `.singleton` holds strongly, so registering them would quietly change their lifetime.
That has to be settled when a SwiftUI screen first needs Core Data, not before.

## Code generation

### Resources

**Nothing generates resource accessors into this repository.** The Xcode toolchain emits them into
`DerivedSources` on every build, and they are compiled straight into the app target. There is no
SwiftGen, no checked-in generated file, and no `make` step to remember.

| Source | Emitted by | Use it as |
|--------|-----------|-----------|
| `Resources/Assets/{Assets,Colors}.xcassets` | `actool` (`GeneratedAssetSymbols.swift`) | `UIColor(resource: .legacyPrimary)`, `Color(.DesignSystem.accent)`, `UIImage(resource: .owl)` |
| `Resources/Strings/Localizable.xcstrings` | `xcstringstool` (`GeneratedStringSymbols_Localizable.swift`) | `String(localized: .hostListScreenTitle)` |
| `InfoPlist.xcstrings` | the system reads it from the bundle | not referenced from code |
| `IntentSharedSources/Intents.xcstrings` | `xcstringstool` | translations for `Base.lproj/Intents.intentdefinition` |

Asset symbols are on by Xcode's default; the `Color`/`UIColor`/`Image` extensions on top of them are
not, and come from `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`. String symbols
need `STRING_CATALOG_GENERATE_SYMBOLS`. Both settings live in `Configs/Base.xcconfig`, at project
level, which is where Xcode's "Validate Project Settings" asks for them — the string one because the
`Intent` target has a catalog of its own. Both generators are gated `@available(iOS 11.0, *)` and
`@available(iOS 16, *)` respectively, so the iOS 17.0 deployment target needs no guards, and both
emit `Sendable`/`nonisolated` types.

Symbols are flat for `Localizable.xcstrings` (`.hostListScreenTitle`) and namespaced by table for
the others: `.InfoPlist.nslocalNetworkUsageDescription`, `.Intents.awEh3N`. The `Intents` ones carry
the intent editor's opaque IDs, which is why they read like noise — nothing calls them, they exist
because the catalog is compiled into both targets.

Symbol names are flattened from the key: `AddHost.Form.Field.MacAddress.Failure.InvalidMACAddress`
becomes `.addHostFormFieldMacAddressFailureInvalidMACAddress`. Long, but a missing or renamed key is a
**compile error**, and the symbols are regenerated on every build rather than whenever someone
remembers to run a tool.

**The price of that is Xcode's stale marking, and it cannot be bought back.** The generated
`GeneratedStringSymbols_Localizable.swift` spells out every key as a literal and compiles into the
target, so with `SWIFT_EMIT_LOC_STRINGS` on, extraction finds every key *in the generator* and none
in the code that uses them — measured on 2026-12-08 with a probe build: 44 keys from the generated
file, 0 each from `AboutMenuItem.swift`, `AboutScreenPresenter.swift` and `TileGrid.swift`. Every
key is therefore `manual`, and changing that would do nothing. `Scripts/find_unused_strings.py`
replaces the lost half: it matches each key to its generated symbol, greps the tracked sources, and
treats `Intents.xcstrings` separately because those ids live in the intent definition rather than in
Swift. `make check_strings` runs it, and it is the first step of `ios-checks.yml`. The alternative —
literals in the code, extraction on, symbols off — returns stale marking and costs the compile error
for a mistyped key, which is the more expensive of the two to lose.

**Extraction also writes.** `SWIFT_EMIT_LOC_STRINGS` does not only mark keys stale: when Xcode
builds, a bare `Text("something")` anywhere in the target is synced into `Localizable.xcstrings` as
a new key with no value in any language. Text that is not user-facing — a label in the design-system
catalogue, a preview caption — therefore says `Text(verbatim:)`, which extraction ignores. On
2026-12-22 a `Text("aboutHeader")` in `DesignSystemCatalogue.swift` put an empty `aboutHeader` key
into the shipping catalogue, three days after the commit that introduced it, the first time the
project was built from the IDE rather than `xcodebuild`.

That key passed `make check_strings`, and the reason is worth knowing: the script derives each key's
generated symbol and greps the tracked sources for that text, so a key whose symbol matches *any*
Swift identifier reads as used. `aboutHeader` matched `DesignSystem.Gradient.aboutHeader`. The
script answers "is this key's name mentioned anywhere", not "does anything localize this key", and
it cannot be trusted against a key named after something the code already contains.

**And when it writes, it rewrites everything.** The sync is not a per-build reformat — measured on
2026-12-22, a build with nothing to sync leaves the catalogues untouched. But a build that *does*
have something to sync writes the whole file in Xcode's own form: two-space indent, `" : "` between
key and value, every object's keys in case-insensitive alphabetical order, non-ASCII literal, and
no trailing newline. One added key therefore arrives as a 981-line diff, with the real change buried
in it.

The catalogues are therefore kept in Xcode's form at all times, by
`Scripts/normalise_string_catalogues.py`, so that the next sync shows only what actually changed.
`make normalise_strings` rewrites them; `make check_strings` and `ios-checks.yml` fail if any has
drifted. **Never write a catalogue with `json.dump` and leave it** — that is what put the repository
out of step to begin with. The script's rules were derived from the build that rewrote
`Localizable.xcstrings`, and reproduce both that output and the Xcode-written `InfoPlist.xcstrings`
byte for byte.

Both catalogs hold every language in one file — edit them in Xcode's String Catalog editor, which
tracks per-language translation state. `InfoPlist.xcstrings` carries the permission prompts
(`NSLocalNetworkUsageDescription`); the system reads it straight from the bundle, so nothing in code
refers to it. `STRING_CATALOG_GENERATE_SYMBOLS` still emits a symbol file for it — one unused
`LocalizedStringResource`, stripped from Release by `DEAD_CODE_STRIPPING`.

The intent definition keeps base internationalization: `IntentSharedSources/Base.lproj/Intents.intentdefinition`
holds the English text and the opaque string IDs Xcode's intent editor generates (`rD7LLc`, `lgpdSx`,
…), and `Intents.xcstrings` carries the translations keyed by those IDs. Only the `.strings` half
became a catalog — the definition itself must stay in `Base.lproj`.

**Do not add `.lproj` folders.** The only ones left in the repository are `Wake On Lan/Base.lproj`
(LaunchScreen) and `IntentSharedSources/Base.lproj` (the intent definition). The `en.lproj`/`ru.lproj`
folders that appear *in the built bundle* are produced by `xcstringstool` from the catalogs.

> The project used to run SwiftGen for both. It was dropped because Xcode now does the same job
> better: SwiftGen 6.6.3 is its last release (March 2024) and **cannot read `.xcstrings` at all** — fed
> one, it writes an empty file and exits 0 — so keeping it would have frozen the project on legacy
> `.strings` forever. Its generated `ColorAsset` was also a mutable class whose `static let` constants
> Swift 6 rejects outright.

## Signing and CI/CD

### Code signing — fastlane match

Certificates and profiles live in the private `tr1ckyf0x-studio/match-certificates` repo. Profile
names are `Wake On Lan <Type>` and `Wake On Lan Siri Intent <Type>`, referenced from `project.yml`
as `PROVISIONING_PROFILE_SPECIFIER`. `CODE_SIGN_STYLE = Manual`.

```bash
make sync_development_certificates                      # read-only, for local development
bundle exec fastlane ios sync_release_certificates      # read-only, used by CI
bundle exec fastlane ios generate_development_certificates   # creates/renews in the portal
bundle exec fastlane ios generate_release_certificates       # creates/renews in the portal
```

The `generate_*` lanes need the App Store Connect API key, which is stored encrypted with
**git-secret** as `fastlane/api_key.json.secret`; run `git secret reveal` first.

### GitHub Actions

| Workflow | Trigger | What it does |
|----------|---------|--------------|
| `ios-checks.yml` | push to `development`, any pull request | bootstrap → `fastlane ios test` → `fastlane ios verify_release` (no signing, no secrets) |
| `build-ios-beta.yml` | push of a `x.y.z` tag | bootstrap → GPG import + `git secret reveal` → temporary keychain → `sync_release_certificates` → `beta` → TestFlight |

**Only a tag ships to TestFlight.** Pushing to `development` just verifies that the project builds.

**Both build lanes pass `-skipMacroValidation`, and they have to.** A macro plugin is trusted once
per machine: Xcode shows a button and records the answer in
`~/Library/org.swift.swiftpm/security/macros.json`. The runner is a single-use VM with no such file
and no one to press anything, so without the flag the Release build stops at *"Macro FoxDebugMacros
from package FoxDebug must be enabled before it can be used"* — which is what broke the first CI run
after `SharedMacros` arrived. Two packages here ship macros: FoxDebug and shared-frameworks.

The failure appears only in the lanes that build the app. `fastlane ios test` keeps working without
the flag, because `SharedCodeTests` depends on none of the packages that carry a macro.

Both run on a self-hosted runner labelled `macos-vm` and `xcode-27.2`: a **single-use virtual machine**,
created for each job and destroyed after it (see `github-runner-macos`). The second label names the
Xcode in the image, so when the image moves the jobs queue until the label is changed in both workflows.

Required repository secrets (release workflow only): `GPG_PRIVATE_KEY`, `MATCH_PASSWORD`,
`KEYCHAIN_PASSWORD`, `CI_SSH_PRIVATE_KEY` (clones `match-certificates`; the machine has no key of its own).

### Dependency updates

`.github/dependabot.yml` covers **gems and GitHub Actions only**, each as one grouped pull
request: weekly for `bundler`, monthly for `github-actions`. The grouping is not about noise — it
mirrors the one-logical-change-per-commit rule below. `bundle update` lands as a single commit, so
it should arrive as a single pull request rather than one per transitive gem.

**Dependabot cannot see the SPM pins, and no configuration fixes that.** It needs a committed
manifest or lock file per ecosystem, and this project commits neither: there is no `Package.swift`,
and `.gitignore` excludes `*.xcodeproj` — which is where `Package.resolved` lives — as well as
`Package.resolved` by name. The versions in `project.yml` are XcodeGen `exactVersion:` keys, which
is XcodeGen's schema and not an SPM manifest. **Bumping an SPM package is a manual job**: edit
`project.yml`, regenerate, build, then update the dependency table above. That table is the part
that rots — five of its rows were stale at once, firebase by a whole major version, because
nothing watches them.

Dependabot's own commit subjects (`Bump x from 1.0 to 1.1`) are present tense and do not match the
convention below, so reword when merging. The grouped pull request makes that one reword rather
than a dozen.

### Release flow

1. Branch `release/<version>` off `development`.
2. Bump `MARKETING_VERSION` in `Configs/Base.xcconfig` and add a `## <version>` section to `CHANGELOG.md`; commit as `version <x.y.z>`.
3. Signed tag: `git tag -s <x.y.z> -m ""` (tag messages are empty by convention).
4. Push the tag — this is what triggers the TestFlight build.
5. Merge the tag back into `development` (`git merge --cleanup=strip <x.y.z>`), delete the release branch.

`CURRENT_PROJECT_VERSION` is not maintained by hand. The `beta` lane reads the latest TestFlight
build number, adds one, and hands it to `build_app` as an `xcargs` setting override; both
`Info.plist` files carry `$(CURRENT_PROJECT_VERSION)` and expand it at build time, so the app and
the extension cannot disagree. It used to go through fastlane's `increment_build_number`, which
wraps `agvtool` — a tool that rewrote both *tracked* `Info.plist` files mid-run, cannot read Xcode
27.2's JSON project format at all, and fails silently when it cannot. See `BACKLOG.md`.

## Testing

One target: **`SharedCodeTests`** (`SharedCodeTests/`, Swift Testing), covering the `SharedCode/`
frameworks. It has **no host application** — nothing in it touches UIKit, the App Group container or
the keychain, so it needs no signing and no app launch. Its own scheme runs it, and CI runs
`fastlane ios test` before the build.

```bash
xcodebuild test -project "Wake On LAN.xcodeproj" -scheme SharedCodeTests \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

The suite is marked `.serialized`, and that is load-bearing rather than cautious — see the Core Data
gotchas below. Its scheme also passes `-com.apple.CoreData.ConcurrencyDebug 1`, which turns a context
touched from the wrong queue into a trap at the offending call instead of memory corruption that
surfaces later somewhere unrelated. It found two violations the first time it was switched on.

`fastlane ios test` additionally fails when fewer than `MINIMUM_TEST_COUNT` tests actually ran, so a
filter that silently selects nothing cannot pass as green.

`fastlane ios verify_release` builds the app in **Release** without signing and runs
`Scripts/verify_release_bundle.sh` over the result. The script asserts what compiles cleanly but
ships broken: the intent definition and the extension are in the bundle, both languages produced
`.strings` files and the Russian one is not empty, the version keys expanded rather than staying
`$(...)`, and the app and the extension agree on `CFBundleVersion`. Each check stands for a
regression that actually happened. The Crashlytics phase honours `SKIP_CRASHLYTICS_UPLOAD=1`, which
the lane sets so a build that never ships does not push dSYMs; the variable is fail-safe on purpose,
since unset means upload.

Nothing covers the app target yet. Most services are reachable through protocols
(`WakeOnLanServiceProtocol`, `CoreDataServiceProtocol`, `ManagesIAP`, `UDPService`,
`BuildsMagicPacket`), so seams exist; the VIPER `Factory` types are the parts that hard-code
`.shared` singletons, and `HostListInteractor` holds `WakeOnLanService` as a concrete type rather
than the protocol. No mocks are generated — hand-written fakes are enough at this size.

## Code conventions

### General

- **Comments and documentation in English.** Use `///` for public/internal API.
- **A doc comment is one line** — what the thing is. A second paragraph is earned only by a trap: a
  silent default (`LazyVGrid` leaves columns 8 pt apart whatever its own `spacing:` says), an order
  the compiler does not enforce, an API that traps at runtime. Reasoning, rejected alternatives and
  measurements go to `docs/superpowers/specs/`, which is read as prose; in a source file they bury
  the code the reader came for. Most properties need no comment at all — the name and the type are
  the comment — and a diagnostic the compiler already emits is never one. The rule comes from the
  SwiftUI tree reaching 28 % comment lines, several files above 50 %.
- Programmatic UI, SnapKit for layout, no Interface Builder.
- File header comments are the Xcode default block (`//  <name>.swift` / `//  Wake on LAN` / author / copyright).
- `// MARK: -` sections in a consistent order: `Properties`, `Init`, `Lifecycle`, `Private`, then protocol conformances in extensions.
- Protocol conformance goes in a dedicated `extension`, one per protocol, preceded by `// MARK: - <Protocol>`.

### Naming

| Entity | Convention | Example |
|--------|-----------|---------|
| Capability protocols | Verb phrase | `ProvidesBundleInfo`, `ManagesIAP`, `TracksHostListCache`, `Navigates` |
| VIPER contracts | `<Module>ViewInput/Output`, `<Module>InteractorInput/Output` | `HostListViewOutput` |
| Module entry point | `<Module>Factory` | `AddHostFactory` |
| Module routing contract | `<Module>Routes` | `DonateScreenRoutes` |
| Module output delegate | `<Module>ModuleOutput` | `ChooseIconModuleOutput` |
| Extensions | `Type+Feature.swift` | `UIImage+SFSymbol.swift`, `String+Extensions.swift` |
| Route implementations | `Routes+<Destination>.swift` | `Routes+AddHost.swift` |

### SF Symbols

Use **SFSafeSymbols** directly — raw symbol strings are rejected by a custom SwiftLint rule.

```swift
UIImage(systemSymbol: .plus, withConfiguration: UIImage.SymbolConfiguration(weight: .semibold))
```

`UIImage(systemSymbol:withConfiguration:)` takes a `UIImage.Configuration`, so a symbol
configuration has to be spelled out — `.init(weight:)` does not infer.

The one project-specific type is `HostIcon` (`Frameworks/WOLResources/SFSymbol/HostIcon.swift`): the
curated set of device icons a user can pick. It is a domain list, not a wrapper — it drives the icon
picker through `allCases` and guards persistence, since `SFSymbol` has thousands of members and
`SFSymbol(rawValue:)` would accept anything.

> `HostIcon.systemName` (i.e. `symbol.rawValue`) is persisted in `Host.iconName`. Removing a case or
> repointing it at a different symbol orphans the icon of every host already saved with it.
> `HostIcon(systemName:)` is the reverse lookup and returns `nil` for unknown names.

### Concurrency

**Swift 6 language mode with strict concurrency**, configured in `Configs/`:

| Setting | Scope | Effect |
|---------|-------|--------|
| `SWIFT_VERSION = 6.0` | all targets (`Base.xcconfig`) | Swift 6 language mode; data-race safety is enforced |
| `SWIFT_APPROACHABLE_CONCURRENCY = YES` | all targets | `InferIsolatedConformances`, `NonisolatedNonsendingByDefault` |
| `SWIFT_TREAT_WARNINGS_AS_ERRORS = YES` | all targets | the build stays diagnostic-free |

**No target sets `SWIFT_DEFAULT_ACTOR_ISOLATION`.** Isolation is written out at each declaration
instead. The app target used to default to `MainActor`, which read well but collided head-on with
Apple's own code generation: the `Intents.intentdefinition` compiler emits a `WOLIntent.swift` whose
overrides of nonisolated `NSObject` initialisers cannot be main-actor isolated, the file is
regenerated on every build so it cannot be annotated, and `INTENTS_CODEGEN_LANGUAGE` offers no way to
turn generation off. Since the app target has to compile that definition — that is what puts the
action in the Shortcuts app — the default isolation had to go.

What carries `@MainActor` today:

- every VIPER contract protocol (`*ViewInput/Output`, `*InteractorInput/Output`, `*ModuleOutput`) and
  the concrete presenters, interactors, factories and table/collection managers behind them
- `StateableView` / `DisplaysStateView`, and `ProvidesCollectionViewCell` / `ProvidesTableViewCell` —
  they are handed live views, so they can only ever run on the main actor
- every `Appearance` descriptor, because its stored properties read asset colours and images
- the generated `Asset` namespaces (see "Code generation")

UIKit subclasses need nothing: `UIView` and `UIViewController` are already main-actor isolated, so
views, cells and view controllers inherit it.

What must **stay** unisolated. No target sets a default, so these are already nonisolated and carry
no keyword; what they carry is a note saying not to give them an actor later:

- error types (`UDPError`, `MagicPacketError`) — `LocalizedError` is nonisolated and errors must be
  readable from any isolation
- the migration stages and `CoreDataHostFormatter` — Core Data drives them on its own queue, and an
  actor here compiles clean and traps in `_dispatch_assert_queue_fail` at runtime
- `PaymentManager` and `ProductsRequest` — StoreKit delivers its callbacks on its own queue, and
  isolating them to the main actor makes Swift insert a check that traps (`_dispatch_assert_queue_fail`)
  on the first answer. `NSLock` is what makes them safe instead.
- diffable data source identifiers (`HostListSectionItem`, `HostListCellViewModel`) — the API
  requires `Sendable` identifiers with a nonisolated `Hashable`
- `OneShotContinuation` in `NWUDPService` — reached from `NWConnection`'s own queue

**Managed objects never cross an isolation boundary.** Anything leaving a Core Data context queue is
a value: `HostSnapshot` for the magic packet, `HostFormValues` for writes, and `NSManagedObjectID`
for identifying a row (`PerformsCRUDOperation.update/delete`). This is not stylistic — passing a
`Host` into an `async` function traps under `-com.apple.CoreData.ConcurrencyDebug 1`.

### Linting

`.swiftlint.yml` follows the same policy as the other tr1ckyf0x-studio projects: default rules stay
on, exceptions are listed in `disabled_rules`, extras in `opt_in_rules`. SwiftLint runs as a
pre-build script, so **error-severity violations break the build**; warnings do not.

`no_extension_access_modifier` is disabled on purpose — this codebase uses `public extension Foo { … }`
throughout, and rewriting it would require adding `public` to every member by hand.

## Gotchas

- **Weak singletons.** `CoreDataService.shared`, `WakeOnLanService.shared`, and `IAPManager.shared`
  are stored in a `static weak var`. When the last strong reference dies the instance is deallocated
  and the next `.shared` builds a fresh one. For `IAPManager` this means its
  `SKPaymentTransactionObserver` registration exists only while the Donate screen is on screen.
- **`fatalError` at launch without entitlements.** `CoreDataService.init()` traps when the App Group
  container URL is unavailable — the usual cause is a build made with `CODE_SIGNING_ALLOWED=NO`.
- **Folder/target name mismatch.** The directory is `Wake On Lan`, the target and project are
  `Wake On LAN`. Paths in `project.yml` must match the directory exactly or Xcode warns about
  case-mismatched paths.
- **Error handling is thin.** Most `catch` blocks log through CocoaLumberjack and stop there; several
  modules have no error state at all. Do not assume a failure surfaces in the UI.
- **Module `CLAUDE.md` files must stay excluded from the app target.** `project.yml` globs the whole
  `Wake On Lan` directory, so without the `**/CLAUDE.md` exclude they are copied into the bundle as
  resources and collide with "Multiple commands produce …/CLAUDE.md".
- **Nothing is main-actor by default.** Every declaration that must run on the main actor says so.
  A new presenter, interactor or `Appearance` struct needs `@MainActor` written on it; a UIKit
  subclass does not, because UIKit already provides it.
- **The store is migrated by `NSStagedMigrationManager`, not by Core Data's automatic pass.**
  Automatic lightweight migration is single-hop: a store at v1 got an inferred v1→v4 mapping that
  matched attributes by name, so every host lost its address (`ipAddressData` at v1 versus
  `destination` from v2 on) and the list lost its ordering. `HostMigrationStages` walks v1→v2→v3→v4
  with three custom stages and runs before the app's container opens the file. Adding a model version
  means adding a stage and a test, and taking its `versionChecksum` from
  `HostsDataModel.momd/VersionInfo.plist` — **not** the entity version hash, which is a different
  value.
- **A migration stage must never bind `Host`.** Core Data binds a subclass's `@NSManaged` accessors
  to whichever loaded model claims it first, process-wide. The migration holds four versions open at
  once, all naming `CoreDataService.Host`; leaving them bound left `Host.entity()` pointing at a model
  that no longer existed and the app died in `Managed.entityName` on the *next* launch, long after the
  migration itself had succeeded. Every model the migration touches is therefore a *copy* with its
  entities re-pointed at plain `NSManagedObject` — a copy because a compiled model is immutable, and
  detaching does not change the checksum. The same hazard is why `SharedCodeTests` is `.serialized`.
- **One model reference per version, shared by both stages that touch it.** Handing Core Data two
  distinct model objects for the same version — one as a stage's `nextModel`, another as the next
  stage's `currentModel` — corrupts its migrator's heap and traps inside `saveMetadata:`.
- **A failed migration is not a safe no-op.** `HostStoreMigrator` leaves the store at its original
  version, but `PersistenceCore` builds a bare `NSPersistentStoreDescription`, so the container that
  opens next still has `shouldMigrateStoreAutomatically` and `shouldInferMappingModelAutomatically`
  at `true` and performs the lossy inferred migration anyway. Swallowing the error therefore trades a
  visible failure for silent data loss. Recorded in `BACKLOG.md`; the fix is a product decision, not
  a code cleanup.
- **A migration stage must never touch `container.viewContext`.** Core Data runs the stage handlers
  on its own migration thread, so a main-queue context is the wrong one — and it fails silently, far
  from the cause. Rows read through it are registered in a context whose queue is the main queue, so
  their `_forgetObject:` cleanup is scheduled there; the migration then finishes and releases the
  model, and the main queue drains afterwards into a freed entity — `SIGSEGV` in
  `_PFObjectIDFastHash64`, attributed to whatever ran next. It reproduced as roughly one crashed
  test in three, each time a *different* test. `eachHost` therefore uses its own
  `newBackgroundContext()` inside `performAndWait`, and resets it in a `defer` so the registry is
  emptied while the model is still alive. Anything else the stages reach for must follow the same
  rule.
- **An xcconfig beats an XcodeGen preset, but not an auto-detected setting.** XcodeGen skips any
  preset the attached xcconfig declares, at target *and* project level, so `TARGETED_DEVICE_FAMILY`,
  `SDKROOT` and the framework `DYLIB_*`/`SKIP_INSTALL` block are all safe to keep in `Configs/`.
  What is not safe is `INFOPLIST_FILE`: XcodeGen derives it from the target's sources and writes it
  into the target's own settings, which outrank the xcconfig. Verify by regenerating and grepping
  `project.pbxproj` — the prose here was wrong once already. See "Build settings".
- **`Intents.intentdefinition` must stay in *both* targets.** `IntentSharedSources` is a source of
  the app **and** of `Intent`. The extension needs the generated `WOLIntent` class to handle the
  request; the app needs the compiled definition in its own bundle, because that is what the
  Shortcuts app reads to offer the action. Dropping it from the app target still builds, still ships,
  and still handles Siri — the action simply disappears from Shortcuts, which no test catches.
- **`public` on module types is vestigial.** Factories, view controllers, and routes are `public`
  because modules used to be separate targets (removed in `314b733`). They are all in the app target now.

## Git workflow

- **Trunk-based, since 2026-12-26.** `development` is the trunk. A task gets a short branch
  `feature/AW-<n>` off it, merges straight back (`git merge --no-ff`, `Merged feature/AW-<n> into
  development`) and the branch is deleted. No long-lived branch like the former `feature/v2`.
- **Every merge leaves the trunk shippable.** An unfinished SwiftUI screen stays behind a
  `.development` flag, so Release keeps showing the UIKit one. Code both halves share has no flag:
  a change to `HostIcon`, for one, reaches users with the next release.
- Release branches: `release/<version>`. Hotfixes: `hotfix/<version>`.
- Commit subjects: one line, English, past tense, sentences separated by periods
  (`Fixed magic packet send`, `Updated dependencies. Migrated to SPM`).
- Commits and tags are GPG-signed.
- Push to `development` runs the build check; pushing a `x.y.z` tag ships to TestFlight.
