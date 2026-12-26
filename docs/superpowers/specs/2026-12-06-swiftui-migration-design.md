# Awake v2: redesign and the UIKit → SwiftUI migration — design

- **Date:** 2026-12-06
- **Branch:** `development`, trunk-based since 2026-12-26; `feature/v2` before that
- **Status:** proposed, awaiting approval

## Intent

Awake is a UIKit/VIPER app. The v2 design replaces every screen, and the implementation
replaces UIKit with SwiftUI. This document fixes *how* that happens, not what the screens
look like — the design itself is settled and lives elsewhere (see Design source).

One constraint outranks every other and explains most of the decisions below: **the work is
done in short sessions by one person, and a stretch with nothing visible to show is how the
previous attempt stopped.** `feature/v2` already holds a token layer, two components and a
working feature-flag seam; its last commit is 2026-11-01, five weeks before this document.
Nothing about that work was wrong. What failed was the shape of the remaining path: a
component library with no screen behind it gives no feedback, and without feedback the work
gets put down.

The plan is therefore optimised for **resumability and visible progress**, not for the
shortest total path. Where the two conflict, resumability wins, and that is a deliberate
trade, not an oversight.

## Goals

1. Every screen of design variant `3a` rebuilt in SwiftUI: Hosts, New host, Icon, About,
   Donate.
2. The app builds, passes tests and is shippable **at every commit** — never "broken until
   the branch lands".
3. Each unit of work is small enough to finish in one sitting and carries acceptance
   criteria that can be checked mechanically, so progress is a fact rather than a feeling.
4. The UIKit screens and their neumorphic `SoftUI` layer are deleted when, and only when,
   the last SwiftUI screen replaces them.
5. Every task merges straight into `development`, behind a flag until its screen is finished.

## Non-goals

- **Host groups.** The design's "Новая группа" screen is out of v2 — see Decisions.
- Restyling the existing UIKit screens. They are replaced, not updated; `CLAUDE.md` already
  forbids giving a UIKit view a `DesignSystem/*` colour.
- Changing the data layer, the VIPER interactors, `CoreDataService`, `WakeOnLanService`, or
  the Siri intent. The migration is a presentation-layer change.
- iPad, landscape, or any widening of `TARGETED_DEVICE_FAMILY`.
- Replacing RouteComposer as the navigation engine while both flows coexist.

## Anti-goals

Things that would make this a failure even if the code worked:

- A branch that cannot be merged because it is half-finished.
- A stretch of more than roughly one session in which nothing changes visibly in the app.
- A step that cannot be undone without data loss — the reason groups are deferred.
- A component library that grows ahead of the screens that need it.
- Two palettes mixed in one view, which destroys the signal of which half of the migration
  a view belongs to.

## Constraints

Inherited from the project, not chosen here:

| Constraint | Source |
|---|---|
| Swift 6 language mode, warnings-as-errors, no default actor isolation | `Configs/Base.xcconfig` |
| New SwiftUI components take **every** value from the token layer — no raw numbers, no colour literals | `CLAUDE.md`, "Take every value from the token layer" |
| `DesignSystem/*` colours only in SwiftUI; `Legacy*` only in UIKit | `CLAUDE.md` |
| SF Symbols through SFSafeSymbols; raw symbol strings fail a SwiftLint rule | `.swiftlint.yml` |
| Strings through `Localizable.xcstrings` symbols; a missing key is a compile error | `Configs/App.xcconfig` |
| The project file is generated; edit `project.yml`, never the `.xcodeproj` | `CLAUDE.md` |
| Release always runs the UIKit flow — `DefaultAppFlowFlags` has no FoxDebug dependency | `FeatureFlags/ProvidesAppFlowFlags.swift` |
| Interface language of the mockups is Russian; the app ships en + ru | design `CLAUDE.md` |

## Design source

The design moved out of standalone Claude Design and now lives as a Claude artifact,
`cd93b353-c66c-4ad4-97b1-80bcdf9a4e78`. Its own `project/CLAUDE.md` is the index.

- **`Awake Green Combo.dc.html` — the accepted assembly.** Twelve screens tagged
  `data-screen-label`. Tour **`3a` is the chosen variant**: it is the only tour covering
  every screen, and the accepted note style from tour 5 (`5a`, accent outline over a 10 %
  fill, at most one per screen) was carried into it.
- `Awake Design System.dc.html` — eight sections including the contrast audit.
- `Awake Components.dc.html` — components lifted out of the assembly.
- `Awake iOS 26 Redesign.dc.html` — tours 1 and 2, **frozen, never edited**.

The palette that survived the contrast audit is already in the repository under the same
names (`accent`, `onAccent`, `accentText`, `accEdge`, `statusOn`, `statusQuiet`, `warning`,
`warningText`, the three text tiers). The design and the code have not drifted.

Each `.dc.html` opens with an inline `<svg width="0" height="0">` sprite of icon definitions;
strip it before reading or the markup is buried under path data.

**Done on 2026-12-06, the same day this was written.** Phase 0 landed: all five `.dc.html` files
and the icons are in `docs/design/`, hashed in `MANIFEST.sha256`, and `CLAUDE.md` points there
instead of at the retired standalone project `c668bd3e-…` and its `DesignSync` tool. The artifact
is no longer a single point of failure; it is where the design is edited, and the copy is what the
repository builds against.

## Approaches considered

**A. Screen by screen, in ascending order of risk.** Each screen is built in SwiftUI beside
its UIKit original, behind the flag, and finished before the next one starts. Components are
extracted as a screen needs them.
*Trades:* a component used by two screens is sometimes revised when the second arrives.
*Gains:* every task ends with something that can be looked at; work abandoned at any point
leaves a working app with some new screens.

**B. The component library first, screens afterwards.** Build the full component set from the
design cards with a preview catalogue, then assemble screens quickly and uniformly.
*Trades:* weeks with nothing visible in the app.
*Gains:* each component designed once, in full knowledge of every use.

**C. One screen end to end, then the library, then the rest.** A compromise that front-loads
one visible win and then reverts to B's shape — and so inherits B's silent stretch, only
later, when the novelty has worn off.

**Chosen: A.** Not for purity. B is the approach that already ran on this branch and stopped:
two components exist and no screen does. B's benefit is recovered almost entirely for free,
because `CLAUDE.md` already requires every SwiftUI component to live in `SwiftUI/Components/`
and to take its values from tokens — so the library accumulates as a by-product of shipping
screens, instead of as a prerequisite for them.

Rejected outright: restyling the UIKit screens in place, which the project's own palette rule
forbids.

## Decisions

### Groups are deferred out of v2

The design's "Новая группа" screen needs a new Core Data entity, a relationship on `Host`, a
`v4 → v5` migration stage and a test. `CLAUDE.md` devotes four gotchas and a dedicated section
to this area, including "a failed migration is not a safe no-op". It is also a new feature
rather than a redesign, and it makes `HostList` — already the hardest screen — harder.

Deferring it preserves the property the whole plan rests on: every step leaves a working app.
A data-model step does not have that property. The design for the screen keeps, and groups get
their own branch later.

### Screen order

`AboutScreen` → `ChooseIcon` → `DonateScreen` → `AddHostForm` → `HostList`.

Each position earns its place by the seam it proves, cheapest first:

| Order | Screen | What it proves | Why not earlier or later |
|---|---|---|---|
| 1 | About | the hosting seam, navigation out, the first screens of the design | static menu, no data layer — the cheapest possible first visible win |
| 2 | Choose icon | a module-output delegate driving SwiftUI state | pure presentation over `HostIcon.allCases`, but introduces the callback seam |
| 3 | Donate | async state, loading and failure | StoreKit is awkward but the layout is simple |
| 4 | New host | forms, validation, the write path through `HostFormValues` | needs the icon picker from step 2 |
| 5 | Hosts | Core Data, reordering, swipe actions, the wake action, empty state | the root screen and the only one touching every subsystem |

### Components are built on first use, not ahead of it

When a screen needs a component, it is built as a real component under
`Wake On Lan/SwiftUI/Components/`, taking every value from the library — never inline in the
screen, and never ahead of a screen that needs it.

### The library is one grid, and a component has no values file

Decided on 2026-12-07, when the About menu tile would have been the second component to need
its own metrics file.

The rule it replaced said that a radius assigned to one role may not be used for another, even
at the same value — "a chip and a tile differ by one point, and only the role says which is
which". It followed from that that almost every component needed a file of its own, and that
the question "what radii does this app have?" had no answer.

So the geometry sits on a **4 pt grid** instead: radii, spacing and box dimensions are all
multiples of 4, written as `Grid.x(n)` so an off-grid value cannot be added without noticing.
Snapping collapses the pairs the old rule had to keep apart — 6 and 9 are both 8, 12 and 13 are
both 12, 22 and 24 are both 24 — and a token's name becomes a label rather than a licence.
There is no `DesignSystem/Components/` folder.

Three kinds of value stay off the grid, each for its own reason: stroke weights, because 1 pt
against 2 pt is how the design distinguishes two states; type sizes, because the scale steps in
1 and 2 pt around what iOS itself uses; and opacities and durations, which are not lengths.

The design did not obey the grid either — 219 of its 297 radii missed it — so it was snapped
too, in one pass, by `Scripts/snap_design_to_grid.py`. Ties round to the even multiple, which
keeps the design's own ranges together: a card's 14–18 padding lands on 16 from both ends.

### Scales are named by step, and a component's dimension is produced, not declared

Decided on 2026-12-07, the same day and one round later than the rule above.

Dropping the per-component metrics files was only half the job: the values moved into the shared
files under the same names — `Size.menuTileChip`, `Size.menuTileGlyph`, `TextStyle.buttonCompact`.
A library that names a component is that component's metrics file wearing a different hat, and it
cannot be universal while it does.

So every geometric scale is named by step: `Radius.s`…`xxl`, `Spacing.xxs`…`xxxl`, `IconSize.s`…
`l`, `Size.xs`…`l`, `Stroke.thin` / `thick`. Fourteen names collapsed to nine steps. Glyph sizes
got a scale of their own because an icon is measured against the text beside it, not against the
layout around it.

The cost is that a step says nothing about where it belongs, and picking a neighbouring one gets
easier. The usual remedy is semantic aliases over the scale — but four names for one 16 pt step is
what made the first attempt unreadable, so an alias has to earn its place by a role repeating
across two or three screens.

The last per-component value, a menu tile's 124 pt of content, is not in the library at all. It
exists in the mockups because CSS needs a number to keep four tiles level; in SwiftUI the tile is
a glyph, a minimum gap and a title, and the grid row equalises its siblings. A dimension that fits
no step and belongs to one component is a sign that the layout should produce it rather than state
it. The trade is deliberate: the height now follows the title's length, so a row of one-line
titles would come out shorter than the mockup draws it.

### The scales live in a `DesignSystem` namespace

Decided on 2026-12-07. Dropping the `Awake` prefix left the scales holding names as general as
`Size`, `Stroke` and `TextStyle` in the module's own namespace, where the next thing that wants
one of those words would collide. Nesting them under `DesignSystem` gives the library one entry
point and makes geometry read the way colour already does: `DesignSystem.Radius.xl` beside
`Color(.DesignSystem.accent)`.

It costs width at every call site — `DesignSystem.Spacing.m` where `Spacing.m` used to do. No
alias was added: the longest line in the SwiftUI sources came out at 118 characters, `line_length`
is disabled in this project anyway, and a `DS` shorthand would be a new name to learn for eleven
characters saved.

### Tracking only widens, never tightens

The design writes negative tracking on its plain text, −0.8 at 30 pt down to −0.2 at 16. Those
numbers were authored against a browser, which renders the system typeface without the optical
adjustment iOS makes for it, so re-applying them on iOS tightens text the platform has already
tightened. They are gone from both the scale and the mockups. The positive tracking on
uppercase micro-labels and monospaced addresses stays: that is a deliberate look, and nothing
applies it for us.

### A value the platform cannot express is corrected in the design, not worked around in code

Decided on 2026-12-07, when the About menu tile turned out to ask for type the token layer could
not carry.

CSS line height and SwiftUI leading are not the same thing. CSS sets the height of the line box,
above and below the text, and can make it tighter than the font asks for. SwiftUI has
`lineSpacing`, which only ever *adds* space between lines. The floor is therefore the system
font's own line box, about 1.178 × size, and a design that writes `15px/1.25` is asking for
1.08 pt that the app has no native way to produce — measured, not guessed.

The rule: **a design value the platform cannot express natively is changed in the design**, so
that the mockup draws what ships. It is not reproduced in code by deriving the platform's number
and compensating for it. Where the mockup means "the font's own leading", it says `normal`.

`AwakeTextStyle` keeps its line heights, because above the floor they are real typography and
`lineSpacing` is the native API for them — Apple's own text styles lead body text the same way
(17/22, 13/18). What the rule forbids is carrying that machinery into component metrics to
recover a point. Three of the scale's own ratios — `titleL` 1.15, `fieldValue` and
`fieldValueMono` 1.1 — sit below the floor and are clamped to zero at runtime, so the scale
currently claims leading it does not apply; correcting them in the design and then in the token
file is its own task.

### A colour the audit cleared on a flat card can still fail under a wash

Decided on 2026-12-19, when the about header's gradient was measured against the text sitting over
it.

Section `08` of the design audits each text colour against the surface behind it, and set the dark
tertiary at `#808287` — 4.62 : 1 on `Surface`, just over the 4.5 : 1 it targets. The header then
lays a 26 % accent wash across that same card, and under the version line the wash still carries
8 % alpha. Measured against the real assets, resolved in the dark trait collection: **3.91 : 1,
below AA**. The light theme keeps 5.07 : 1, because there the wash is lighter than the card it
covers, so the failure exists in one theme only.

`TextTertiary` on dark is therefore `#8A8D92` rather than the design's `#808287`: 4.51 : 1 under
the wash, 5.33 : 1 on the flat card, 5.88 : 1 on `Background`. One asset, no layout change, and the
three levels of text survive — tertiary still sits 1.43 : 1 below secondary, which is where it was.
The alternatives were giving the version line `textSecondary`, which collapses the hierarchy into
two levels, and shipping the known failure.

The general point, and why this is a decision rather than a repair: **an audit that pairs a text
colour with one background says nothing about that colour under something translucent laid over
it.** Every later overlay — a wash, a scrim, a pressed state — reopens the question for each text
colour beneath it, and neither the asset catalogue nor the build will mention it. The arithmetic is
cheap; remembering to do it is the hard part.

### A menu of tiles is a component; its layout is `LazyVGrid`

The 2×2 of the about screen is `TileGrid`, in `SwiftUI/Components/TileGrid/`: generic over
`Item: Identifiable` and over the cell view, taking a column count, a gap and a `@ViewBuilder`
that draws one item. The count and the gap are
parameters rather than constants, because how many tiles stand side by side and how far apart they
sit both belong to the screen. The screen's four actions are the cases of an `AboutMenuItem` enum in
`Screens/About/`, and `allCases` is the array the grid draws.

**The action does not live in the tile's configuration.** A stored closure makes that configuration
incomparable — no `Equatable`, no `Hashable`, no cheap `Identifiable` — so `ForEach` needs a
synthetic `id`; and a projection from item to configuration throws away the one thing a tap has to
report, which item it was. The grid therefore carries items and hands each back to the cell builder,
where identity is still in hand and the screen can close over it. `MenuTile` stays a view that only
draws, and the enum is what the screen will hand a presenter or an `@Observable` model later.

**The design draws exactly two grids in all twelve cards, and the component is shaped for both.**
This one, `1fr 1fr` with a 12 pt gap around four tiles, and the icon picker's `repeat(5, 1fr)` with
8 pt around 13 square cells and a selection state. Three things differed, not one: the column count,
the gap, and the cell. All three are parameters — which is why the type is `TileGrid<Item, Cell>`
rather than `MenuTileGrid`, in a folder of its own rather than beside the tile. Nothing of the
picker leaks in: a square cell is an `aspectRatio` on the cell itself, and the selection is the
screen's own state, captured by the closure that builds it. So the parameter list is the whole of
what the two grids need, not a first instalment.

**Generalising at one call site, rather than waiting for the second, was a deliberate trade.** What
the two grids share is real but small: N equal columns with one gap value written to both axes.
Against that, a component extracted
from two screens that both render is checked, while one extracted from a real screen and a drawn one
is only reasoned about — the picker may still want something this signature cannot express, and
changing it then costs a signature and two call sites. The trade was taken because the second caller
is drawn in the design rather than imagined, and because the refactor was compiler-driven while
there was still a single call site. An earlier version of this section claimed the picker *could
not* use the grid at all; that was too strong, and it is the kind of wrong that forecloses a
decision instead of recording it.

**The button belongs to the caller, and that is a decision rather than an omission.** `isPressed`
is handed to a `ButtonStyle` and to nothing else, so whoever builds the `Button` owns the feedback.
The grid built it at first, which fixed one press style for every cell in it. A style set *outside*
the grid does reach the buttons inside — measured with a probe: a bare `Button` under an outer
`.buttonStyle` renders with it, while the grid's own cells ignore it, because the nearer style to a
button wins. Passing the style in as a parameter would have answered that, at the price of a third
generic parameter and still one style per grid; handing the whole `Button` to the caller answers it
and shrinks the grid to what it actually is, a layout.

The cost is real and falls on the screens: the press covering the whole tile, and the single
VoiceOver stop that comes with wrapping the cell rather than its text, are now theirs to get right,
and nothing checks either. The grid's preview wraps its cells in buttons for that reason — it is
the only written record of how the component is meant to be used. `TileButtonStyle` sits beside the
other two styles, because `pressedOpacity` is private to that file.

**Four facts about `LazyVGrid`, measured rather than assumed.** Through `ImageRenderer` at 361 pt —
393 minus the screen's margins — over cells shaped like the tile, sampling each cell's painted
vertical extent so that text punching holes in the fill cannot skew the number:

| Claim | Measurement |
|-------|-------------|
| it breaks items into rows itself | four cells render 158 + 12 + 158 = 328 pt, with no chunking code |
| a row equalises, if the cell will take the height | the probe's inert cells measured 158/139, and `.frame(maxHeight: .infinity)` made them 158/158. `MenuTile` ends in a greedy `Spacer`, so it fills the row by itself and needs no modifier — rendered on an iPhone 18 Pro, both cells of each row measure the same |
| a row does not stretch into slack | in a 700 pt box the same two rows still measure 328 pt |
| `spacing:` is the row gap only | columns default to 8 pt apart, so the design's 12 must also go in `GridItem(spacing:)` |

The last is the trap: `LazyVGrid(spacing: 12)` on its own renders 12 pt vertically and 8 pt
horizontally, which reads as correct and measures wrong. The third retires a workaround — the
`.fixedSize(horizontal: false, vertical: true)` that a bare `HStack` needs to stop a greedy cell
propagating its appetite upward is unnecessary here, because the grid bounds the cell to its row.

Columns are two explicit `GridItem(.flexible(), spacing:)` entries rather than one
`.adaptive(minimum:)`, which produces two columns at this width as well. The app is iPhone-only and
portrait-only and the design draws `1fr 1fr`; a layout that reflows at other widths would claim a
behaviour the design never specifies.

### The shape of a task

Every task in the plan satisfies all of:

1. One commit, finishable in a single sitting.
2. The app builds and `SharedCodeTests` passes afterwards.
3. It names acceptance criteria that can be checked without judgement — a build, a test, a
   preview that renders, a screenshot that matches a card, a measured animation period.
4. It changes one thing. "Build the component" and "use it on the screen" are two tasks when
   either is big enough to stand alone.

### Where things live

| What | Where | Why |
|---|---|---|
| This document | `docs/superpowers/specs/` | it describes code, so it should drift visibly in a diff |
| The ordered plan and its phases | `docs/superpowers/plans/` | the project's existing format, versioned with the branch |
| Individual tasks and their state | YouTrack | the working queue, reachable from anywhere over the home VPN |

The plan file is authoritative and complete: it carries each task **and** its acceptance
criteria, so the plan survives the tracker being unreachable — which it was for most of the
day this document was written. A ticket restates the task so it can be worked from the queue
and holds the one thing the file cannot: state. Where they disagree, the file wins.

### Verification

The author of a task is the user; verification is Claude's and runs per task:

- `xcodebuild` build of the app and `xcodebuild test` of `SharedCodeTests`
- SwiftUI previews rendered through the Xcode MCP's `RenderPreview`
- Screenshots from the iOS Simulator with the `swiftUIFlow` flag on, compared against the
  `3a` card
- Animations measured from video, never from stills — stills cannot distinguish a running
  animation from a frozen one (procedure in the user's global `CLAUDE.md`)
- SwiftLint runs as a pre-build phase, so violations surface in the build

### Merging back

Settled on 2026-12-26: there is no long-lived branch to merge back. Each task branches off
`development` and returns to it when done, so the rewrite never becomes something that cannot
land. `feature/v2` was merged for the last time that day.

### Resolved on 2026-12-06, after the builder check

**No host polling, and no response times.** The design's §04 and card `4a` describe an active poll
("опрос 5/20", response times, "не ответил за 60 с"). Nothing in the app performs one — the already
committed indicator spec says so outright — and adding it means a network service, a timer whose
lifetime crosses backgrounding, a local-network permission and its own tests. That is the single
riskiest body of code in v2 and it does not fit "one task, one sitting". So a row reports **what the
app did** ("Пакет отправлен · 09:41"), never what the host answered. The wake window is a plain
countdown with no network behind it. Polling becomes its own feature after v2, next to groups.

**The seven conflicts in `Awake Conflicts.dc.html`, settled.** That file asks for one choice per
pair and is otherwise unresolved; leaving it open means building components that are later thrown
away, which is exactly what "the library accumulates as a by-product" cannot survive.

| | Chosen | Why |
|---|---|---|
| K1 | **A** — state on a second line | "Включается… ещё 47 с" does not fit a right-aligned pill |
| K2 | **A** — 104 pt icon, centred | tour `3a` is the chosen assembly; B belongs to `3c` |
| K3 | **A** — separate field cards | same |
| K5 | **A** — three journal entries, no action | B links to a screen the design does not contain |
| K6 | **under the field** as the rule | the outlined note is already accepted as the exception, one per screen |
| K7 | **C** — text only | without polling we cannot claim a host "не ответил", only that the packet did not go |

K4 is moot: it is about creating a group.

A consequence worth stating: the committed `HostStatus` carries six cases taken from card `4b`,
which assumes polling. Under these decisions it collapses to what `3a` shows. Trimming it is a task
in the plan, not a silent edit.

**The list and the form, with groups deferred.** `3a` groups the list into sections with counts
("ДОМ · 3") and gives the form a "ГРУППА" row of chips. Both are group features. The target for
steps 4 and 5 is therefore **"`3a` minus groups"**: a flat list with no section headers, and a form
with no group row. Saying "matches card `3a`" for those two screens would be unmeetable, so the
acceptance criteria name the subtraction explicitly.

**Donate uses the products that already exist.** `ProductIdentifier` has eight tiers; the card shows
three. Three of the eight are chosen and nothing new is created in App Store Connect — creating
products is work outside the repository and would stall step 3, which sits early enough to stop the
whole run. StoreKit 1 stays: replacing it is a service change, and the non-goals rule those out.

**No app-target test bundle in v2.** The project has one test target and no host application, so a
SwiftUI screen's mechanical checks are the build, SwiftLint, a rendered preview and a screenshot
compared against the card. That is honest rather than ideal, and it is accepted because adding a
test target is tooling work with nothing visible behind it — the shape of work this plan exists to
avoid. Logic worth unit-testing goes to `SharedCode/`, where a test target already exists.

**Every finished screen is reachable from the real flow, not only from the catalogue.** `3a`'s
Hosts screen is built last, so screens 1–4 would otherwise live only inside `SwiftUIFlowRootView`'s
component catalogue and never be used. Instead each screen, once done, replaces its UIKit
counterpart in the running app behind its own flag — the route's factory returns a
`UIHostingController`. This is the point of the strangler-fig seam: a finished screen that nobody
can reach is not visible progress, and visible progress is what this plan is for. The catalogue
stays as a development tool.

## Left to the builder

- The decomposition of each screen into individual tasks, which belongs in the plan.
- The internal structure of each SwiftUI screen: whether a presenter becomes an `@Observable`
  model or the view talks to the interactor directly, decided per screen on its own merits.
- Whether a given value earns a shared token or an `Awake<Component>Metrics` entry.
- The disposition of the `SoftUI` layer and `WOLUIComponents` once the last UIKit screen goes.
