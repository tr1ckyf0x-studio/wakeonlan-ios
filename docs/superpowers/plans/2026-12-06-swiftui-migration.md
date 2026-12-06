# Awake v2: the UIKit → SwiftUI migration — plan

Design and the reasoning behind it: `docs/superpowers/specs/2026-12-06-swiftui-migration-design.md`.
Read that first; this file is only the order of work.

**The user writes the code. Claude hands over one task at a time and verifies it.** A task is sized
for a single sitting and carries criteria that can be checked without judgement. Nothing here is
done "while we're in there".

## Where the tickets are

YouTrack project **`AW`** (Awake), board **Awake Project Development**, at
`youtrack.tr1ckyf0x.dev`. This file stays authoritative: it carries each task *and* its acceptance
criteria, so the plan survives the tracker being unreachable. A ticket restates the task and holds
the one thing the file cannot — state.

- **One epic per phase**, `AW-1` … `AW-7`, plus `AW-8` for what v2 deliberately leaves out. An epic
  is a swimlane, so phases read down the board.
- The board links sprints to the `Sprints` field, which means **a swimlane only appears when the
  epic itself carries the sprint**. An epic in flight is therefore put in the current sprint; it is
  *moved* to the next one rather than accumulating, because "allow cards in multiple sprints" is off.
- The backlog is the saved search **Awake · Бэклог**: unresolved issues that are on no sprint, *plus
  their parents*, so an epic with unfinished children outside the current sprint stays visible and
  its tasks can be pulled into the next one.
  `project: AW sort by: {issue id} asc AND ((#Unresolved has: -{Board Awake Project Development}) OR Parent for: (#Unresolved has: -{Board Awake Project Development}))`
- `State` runs Open → In Progress → **To Verify** → Done. "To Verify" is the handover: the user moves
  a task there, Claude checks it against the criteria below and closes it. The saved search
  **Awake · ждёт проверки** is that queue.
- No estimates, no story points, no time tracking — those fields were removed from the project.

## How a task is verified

| Check | How |
|---|---|
| It builds | `xcodebuild -project "Wake On LAN.xcodeproj" -scheme "Wake On LAN" -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 17' CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO build` — warnings are errors |
| Lint | SwiftLint runs as a pre-build phase; error-severity breaks the build |
| No stray values | grep the diff for raw numbers and colour literals — every value comes from `SwiftUI/DesignSystem/` |
| It renders | the view's `#Preview`, through the Xcode MCP's `RenderPreview` |
| It matches | simulator screenshot with `swiftUIFlow` on, against the `3a` card |

A new file needs `.bin/xcodegen` before Xcode sees it — the project is generated.

New Russian text from the mockups goes into `Resources/Strings/Localizable.xcstrings` with an
English translation beside it; a missing key is a compile error, which is the point.

## Phase 0 — make the design safe to lose

- **0.1 Vendor the design source.** Copy the `.dc.html` files and `icons/*.svg` out of artifact
  `cd93b353-c66c-4ad4-97b1-80bcdf9a4e78` into `docs/design/`, and rewrite the "Design source (v2)"
  section of `CLAUDE.md`, which named the retired standalone project and `DesignSync`.
  *Done when:* `docs/design/` holds the files, and `CLAUDE.md` names the artifact instead.
  **Done** — `AW-9` and `AW-10`. Five files rather than four: `Awake Conflicts.dc.html` came too,
  because the design document settles its seven questions and the file itself still reads as open.

## Phase 1 — About (card `3a · О приложении`)

The cheapest screen: static, no data layer, no async. It proves the hosting seam.

- **1.1 `AboutHeaderView`** — `SwiftUI/Screens/About/AboutHeaderView.swift`. Owl, app name, tagline,
  version, taken as parameters so nothing reads `Bundle` inside. `.titleL` / `.caption` from
  `AwakeTextStyle`, text colours from `DesignSystem`, spacing from `AwakeSpacing`.
  *Done when:* builds, lints, preview renders, no raw values.
- **1.2 `AwakeMenuTile`** — `SwiftUI/Components/MenuTile/AwakeMenuTile.swift`. One menu card: icon,
  title, subtitle, a tap action. A real component under `Components/`, not a private view, because
  four of them make the menu. Values the design gives only for this component go in
  `DesignSystem/Components/AwakeMenuTileMetrics`.
  *Done when:* builds, lints, preview shows all four variants, no raw values.
- **1.3 The menu grid** — the 2×2 of tiles: «Оценить приложение», «Исходный код · github.com»,
  «Поделиться», «Поддержать разработку». Icons through SFSafeSymbols. Actions are closures passed
  in; nothing navigates yet.
  *Done when:* builds, preview matches the card's arrangement.
- **1.4 The footer** — the privacy sentence and `© 2026 tr1ckyf0x studio · MIT License`, both
  localized.
  *Done when:* builds, both languages present in the catalogue.
- **1.5 `AboutScreenView`** — composes header, grid and footer into the screen, scrollable, with the
  nav title «О программе» and the back item.
  *Done when:* preview renders the whole screen and a screenshot matches card `3a`.
- **1.6 Wire it into the real flow** — the About route's factory returns a `UIHostingController`
  around `AboutScreenView` behind its own flag, so the screen is reachable from the running UIKit
  app and not only from the component catalogue. The UIKit About screen is left in place.
  *Done when:* with the flag on, the app opens the SwiftUI About from the host list; with it off,
  the UIKit one.

## Phases 2–5 — outlined, decomposed when reached

Decomposing a screen before its predecessor is finished is waste: each one teaches what the next
needs. The order is fixed, the breakdown is not.

- **Phase 2 — Choose icon** (`3a · Иконка`). A grid over `HostIcon.allCases`. Proves a module-output
  delegate driving SwiftUI state against a real caller.
- **Phase 3 — Donate** (`3a · Поддержать`). Three of the eight existing `ProductIdentifier` tiers,
  nothing new in App Store Connect, StoreKit 1 unchanged. Proves async state, loading and failure.
- **Phase 4 — New host** (`3a · Новый хост`, minus the "ГРУППА" row). Fields as separate cards
  (K3-A), the 104 pt centred icon button (K2-A), hints under the field, the accepted outlined note
  used once at most. Proves forms, validation and the write path.
- **Phase 5 — Hosts** (`3a · Хосты`, flat, no section headers). State on a second line (K1-A), text
  only on failure (K7-C), the three-entry journal (K5-A). Includes trimming `HostStatus` from the
  six cases of card `4b` — which assume polling — to what `3a` shows. The hardest screen: Core
  Data, reordering, swipe actions, the wake action, the empty state.

## Phase 6 — remove the scaffolding

Only once the last screen is replaced: delete the UIKit modules, `WOLUIComponents/SoftUI`, the
`Legacy*` colour sets, and the hosting seam itself. The `swiftUIFlow` flag goes with them.

## Not in v2

Host groups, and host polling with its response times and the journal of replies. Both have designs
and both wait for their own branch — see the design document for why.
