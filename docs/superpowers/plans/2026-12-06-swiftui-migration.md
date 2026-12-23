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
- **Order is carried as `depends on` links.** Each phase epic depends on the one before it; `AW-7`
  depends on all five screen epics, because the scaffolding goes only when the last screen is
  replaced; `AW-17` and `AW-18` under `AW-8` depend on `AW-6`, since both are host-list features. Inside a
  phase, only the real dependencies are linked — a task with no link is one that can be started
  now, and that is the point of linking at all.
- **A task names its neighbours by issue ID, never by phase number.** `1.2` is a heading, not an
  address: it does not link, and it cannot be searched for. A description that points at another
  task writes `AW-12`.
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

A new file needs `mise exec -- xcodegen` before Xcode sees it — the project is generated.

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
- **1.2a `AwakeTextSpec`** — before 1.2. The tile's title is 600 / 15 / 1.25 and section 02 has no
  15 pt, so the scale cannot carry it and must not be made to: the rule is that a component's own
  values stay out of the token files. But a bare `.font(.system(size:weight:))`, the way
  `AwakeButtonMetrics` applies its 13 pt, drops the line height — and at 15 semibold the design's
  ratio adds 1.08 pt of leading between the two lines a tile title wraps to (measured against the
  font's own 17.67). The conversion already exists as `AwakeTextStyle.Metrics.lineSpacing`, private
  to that file. Lift it out as an internal `AwakeTextSpec` and add a `textStyle(_ spec:)` overload,
  so a metrics file can declare type the design draws for one component only.
  *Done when:* the scale's preview is unchanged and both overloads exist.
- **1.2 `MenuTile`** — `SwiftUI/Components/MenuTile/MenuTile.swift`. One menu card: icon, title,
  subtitle, in one of three fills. A real component under `Components/`, not a private view, because
  four of them make the menu. It only draws — no tap — and it has no values file of its own.
  *Done when:* builds, lints, preview shows all four variants, no raw values.
- **1.3 `TileGrid`** — `SwiftUI/Components/TileGrid/TileGrid.swift`, the 2×2 of tiles:
  «Оценить приложение», «Исходный код · github.com», «Поделиться», «Поддержать разработку». Icons
  through SFSafeSymbols. `LazyVGrid` over `columnCount` `GridItem(.flexible(), spacing:)`, with
  `AboutMenuItem` in `Screens/About/` naming the four actions and carrying their configurations.
  Generic over the cell as well as over the item, so the icon picker of phase 2 is a second caller
  rather than a second grid. The grid lays out and no more: the screen wraps each cell in a `Button`
  and styles it with `TileButtonStyle`, which lives in `Components/Buttons/ButtonStyles.swift`
  beside the other two. Nothing navigates yet.
  *Done when:* builds, preview matches the card's arrangement, a tile dims under a finger.
  VoiceOver is checked at 1.5, not here: a static preview render cannot show focus order, and until
  the screen exists there is nothing to run an accessibility inspector against.
- **1.4 The footer** — the privacy sentence and `© 2026 tr1ckyf0x studio · MIT License`, both
  localized.
  *Done when:* builds, both languages present in the catalogue.
- **1.5 `AboutScreenView`** — composes header, grid and footer into the screen, scrollable, with the
  nav title «О программе» and the back item.
  *Done when:* preview renders the whole screen, a screenshot matches card `3a`, and VoiceOver
  walks header, four tiles and footer — one stop per tile, the icon not announced.
- **1.6 Wire it into the real flow** — the About route's factory returns a `UIHostingController`
  around `AboutScreenView` behind its own flag, so the screen is reachable from the running UIKit
  app and not only from the component catalogue. The UIKit About screen is left in place.
  *Done when:* with the flag on, the app opens the SwiftUI About from the host list; with it off,
  the UIKit one.

**The numbering is not the order.** 1.1, 1.2a and 1.4 depend on nothing — three independent
starting points, not a sequence. 1.2 needs 1.2a, 1.3 needs 1.2 because it composes the tile, 1.5
needs 1.1, 1.3 and 1.4, and 1.6 needs 1.5. Nothing else in the phase blocks anything.

**The nav bar stays inside 1.5 for now.** Every screen in the design has one, so lifting
`AwakeNavBar` out immediately is tempting. One instance does not show what varies, though: «Новый
хост» has «Отмена» on the left and an action on the right, «Хосты» has nothing on the left and «+»
on the right. A component extracted from a single example guesses the axis of variation and usually
guesses wrong. The second nav bar arrives in phase 2; that is when it is lifted out. A nav bar
copied there is a ticket to extract, not a decision.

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

## Deferred — trim the doc comments already written

Everything under `SwiftUI/` written before 2026-12-08 is over-documented: 282 `///` lines against
some 970 of code, with `DesignSystem.swift`, `HostStatus.swift` and `Spacing.swift` at or above
1 : 1. `TileGrid` was cut from 39 lines to 8 and sets the measure — one line saying what the thing
is, a second paragraph only where a trap would otherwise bite, and the reasoning moved to the design
document. One pass, one commit, no code touched; a build and the catalogue renders verify it.

## Not in v2

Host groups, and host polling with its response times and the journal of replies. Both have designs
and both wait for their own branch — see the design document for why.

### One host for the LAN and the VPN — `AW-23`

`WakeOnLanService` sends to exactly one address, so a machine woken both at home and over a VPN has
to be entered twice. Its own IP works through the VPN but not at home, where a sleeping machine does
not answer ARP and the packet never leaves the phone. The broadcast address works at home, but a
router does not normally forward it out of a VPN.

Send the same packet concurrently to the host's `destination` **and** to `255.255.255.255`. This is a
Composite inside `WakeOnLanService`: `UDPService` still knows one address per call, and neither the
form nor the data model changes. It depends on nothing in v2 and can be started at any time.

- An empty `destination`, or one that is already `255.255.255.255`, sends once.
- Both sends are awaited, and the first success does not cancel the other. A send to a sleeping
  machine's IP can report success although ARP fails afterwards, so success is not delivery.
- It throws only when every send failed. Without Wi-Fi the broadcast may have nowhere to go, and that
  is not an error worth showing.

*Done when:* `SharedCodeTests` covers, with a fake `UDPService`, two destinations, the single send
without a duplicate, one failure of two not throwing, and two failures throwing. On an iPhone, a
sleeping machine stored by its IP wakes over home Wi-Fi with no VPN and over LTE through WireGuard,
from the app and from Shortcuts alike.

The router still needs a static ARP entry for the machine's IP on the VPN path; the app cannot fix
that. Dropping the broadcast advice from the host field's hint is a separate commit.
