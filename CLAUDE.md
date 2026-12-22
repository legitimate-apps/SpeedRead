# CLAUDE.md — SpeedRead

Durable context for Claude Code sessions. Update when architecture, conventions, or
gotchas change. Keep this concise — this file is loaded into every session.

> **Read `CORPUS.md` (repo root) first.** This file is *how to work here*; `CORPUS.md` is
> *what this project is* — the thesis, design principles, architectural invariants, and the
> operator's standing goals. Facts we've learned live in the per-project memory dir.

## This repository is public

Since 2026-11-17, under Apache 2.0 (`LICENSE`, `NOTICE`). Everything committed is world-readable, and
so are the Actions logs. Keep personal names and home paths, home-lab hostnames and addresses, other
projects and accounts, and credentials out of code, docs, commit messages and anything a CI step
prints. Tests read servers and credentials from the environment (below). Before the history went
public it was rewritten once to remove those things; every commit, author and date was kept.

## What this app is

**SpeedRead** is a SwiftUI e-reader for iPhone + Apple Watch with two reading modes:

1. **Classic reader** — paragraph-rendered, tappable words, parchment/sepia/night
   themes, font/line-spacing controls.
2. **RSVP** (Rapid Serial Visual Presentation) — one word at a time at a chosen WPM,
   with ORP (Optimal Recognition Point) alignment, scrub-to-seek, bookmarks,
   highlights.

Tapping any word in the reader opens RSVP starting at that word. Closing RSVP returns
to the reader with that word highlighted red as the new last-read position. Position
syncs phone ↔ watch over WatchConnectivity.

## Targets & toolchain

| Target | Bundle ID | Min OS |
|---|---|---|
| `SpeedRead` (iOS app, universal: iPhone/iPad/Vision) | `com.legitimateapps.SpeedRead` | iOS 17.6 |
| `SpeedReadWatch Watch App` | `com.legitimateapps.SpeedRead.watchkitapp` | watchOS 10.6 |
| `SpeedReadTests` (unit, Swift Testing) | `com.legitimateapps.SpeedReadTests` | iOS 26.2 |
| `SpeedReadIntegrationTests` (live OPDS, Swift Testing) | `com.legitimateapps.SpeedReadIntegrationTests` | iOS 26.2 |
| `SpeedReadUITests` (XCTest) | `com.legitimateapps.SpeedReadUITests` | iOS 26.2 |

- Swift 6 language mode, Swift 6.3 toolchain (uses `PBXFileSystemSynchronizedRootGroup` — files dropped into
  source dirs auto-include).
- `MARKETING_VERSION` = 1.5, `CURRENT_PROJECT_VERSION` = 16.

## Release state

**1.5 (build 16) was submitted for App Store review on 2026-12-01 (`WAITING_FOR_REVIEW`, `AFTER_APPROVAL`)** under the new App Store name **"Speed Reading: EPUB Reader"**, subtitle "RSVP for Books, PDF & OPDS" (chosen 2026-12-01 for the phrases people search). Its code is build 15's: the CWNG client round and the Share my place note. The Home Screen name is unchanged: the iOS target sets no `CFBundleDisplayName`, so it shows `CFBundleName`, "SpeedRead". The name lives on the appInfo localization with the subtitle, and `upload_asc.py --text` pushes both from `marketing/METADATA.md`. Apple now also asks `datingAndRelationships` and `sharedLocation` on the age-rating declaration (answered `false` for 1.5).

**1.4 (build 13) is live** (submitted 2026-11-08, `AFTER_APPROVAL`). It is everything below plus build 13's two changes: a file with no text (a scanned PDF) is refused with a reason instead of opening as an empty book, and a highlight or bookmark belongs to the device that made it, as CWNG v4.1.48+ decides. **1.4 (build 15) is on TestFlight only, uploaded 2026-11-08**: the CWNG client round (build 14) plus the Share my place note in the reader (build 15) (device identity so going back syncs, the Share my place note, readable server errors, series, covers on disk, streamed downloads). It goes to the App Store in the next version after 1.4 (13) is reviewed. Builds 7 to 12 brought: build 7 (chapters, server position sync, EPUB/watch fixes, highlight/note/bookmark sync with CWNG, the warm-palette restyle), build 8's live phone↔watch handoff (one shared place, "Reading on …" card, tap to take over), and build 9's RSVP long tokens (URLs centered and held longer, long words in hyphenated pieces) and bounded-passage marks (`TextEnclosures`), and build 10's visible RSVP scrub (the words around the current one slide with the finger, with a "N words ahead" caption), the Pivot Seal app icon, and the bound that stops an enormous token freezing playback, and build 11's rebuilt scrub (the line moves 1:1 with the finger, glides after a flick, stretches at either end, and ticks with haptics), and build 12's fix for the junk words iOS 27 adds to some PDFs. Apple added a required age-rating question (`socialMedia`) after 1.3; the submit 409s until it is answered on the PREPARE_FOR_SUBMISSION appInfo's declaration (answered `false`, matching no messaging or user content). **1.3 (build 5) is live: released 2026-10-03** (approved after the 2026-09-07 submission, then
held in `PENDING_DEVELOPER_RELEASE` for weeks because the version was created `MANUAL`).
**New versions are created with `releaseType: AFTER_APPROVAL`** — the operator wants an approved
build live, not parked. If one ever lands in `PENDING_DEVELOPER_RELEASE`, release it
(`POST /v1/appStoreVersionReleaseRequests`); do not wait to ask. **1.2 (build
4)** was released 2026-09-06 under Legitimate LLC (team
`3LTL47SJ8C`, ASC app `6771221242`, listed as "SpeedRead RSVP: books in a day", seller
"Legitimate Apps LLC"). Build 3 was never submitted: it was user-facing-identical to the live 1.1,
so shipping it would have burned a review cycle on a no-op.

1.3 carries three user-facing changes out of 31 commits — a book can reach 100% and read
"finished", long words scale to fit in RSVP with the ORP pivot held, and four watch/EPUB
correctness bugs. Everything else in that range is tests, lane tooling and behaviour-preserving
extraction into the Session types.

`MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` in the table above are the values IN THE TREE
(1.5 / 16), which are the uploaded ones. Bump both before the next archive.

Every build through 1.4 (11) shows junk words on iOS 27 for some PDFs (see Gotchas), and that
includes 1.3 on the App Store. 1.4 (12) has the fix and is the first build on Xcode 27 and the iOS 27
SDK (`sdkBuild` 24A430), because that's what the Studio has now; every earlier build is `sdkBuild` 23F81a.

> Before any future submission, diff the candidate build's **source** against the live build's
> source — not just the version number.

Marketing assets are re-runnable in-repo, not one-off: `marketing/compose.py` builds the App Store
gallery from `marketing/raw/` and `marketing/METADATA.md` is the single source for the listing copy,
including `whatsNew` since 1.3 — before that the one field rewritten every release was the one field
NOT covered by that guarantee. Re-read the promotional text at every release: it names the version,
needs no App Review, and therefore no gate ever catches it going stale (1.2's copy was still saying
"New in 1.2." while 1.3 was being prepared).
`marketing/upload_asc.py` pushes both. The 2026-05 gallery was composited in `/tmp` and was gone by
the time 1.2 needed it — that is why the compositor lives in the repo now. ASC screenshot wells were
probed, not read from docs: there is no `APP_IPHONE_69` and no 13" iPad; the live wells are
`APP_IPHONE_67` (1290×2796), `APP_IPAD_PRO_3GEN_129` (2048×2732), `APP_WATCH_SERIES_10` (416×496).

> **Logger subsystem note:** `WatchSyncService` uses `com.legitimateapps.SpeedRead` as
> its logger subsystem. Matches the bundle ID. Just a logger category name, not load-bearing.

## Repo layout

```
SpeedRead/
  SpeedReadApp.swift           // @main, SwiftData modelContainer, WatchSyncService activate
  ContentView.swift            // Onboarding gate → LibraryView
  Models/                      // @Model: Book, Bookmark, Highlight
  Engine/                      // RSVPEngine (@Observable @MainActor), WordTimer, ORPCalculator
  Extraction/                  // TextExtractor protocol + PDF / EPUB / RTF / TXT impls
  Services/                    // DocumentImporter, SampleBookLoader
  Connectivity/                // WatchSyncService (WCSession, both iOS+watchOS conditionally)
  Sync/                        // Library-server sync: KOSync client, position anchors, highlight/bookmark text quotes, partialMD5
  Theme/                       // Color palette, fonts, ShelfTheme, ThemeManager
  Views/                       // LibraryView, ReaderView, RSVPView, BookSpine/Bookshelf,
                               // ReaderWordFlow (custom Layout), pickers, OnboardingView
  Resources/                   // Assets, fonts
SpeedReadWatch Watch App/
  SpeedReadWatchApp.swift
  Shared/                      // WatchBook, WatchLibrary, SpineColor (mirror of iOS)
  Views/                       // WatchLibraryView, WatchBookDetailView, WatchRSVPView, WatchSettingsView
SampleBooks/                   // .epub / .pdf bundled, auto-loaded on first launch
SpeedReadTests/                // Hermetic Swift Testing unit tests (#expect)
SpeedReadIntegrationTests/     // Environment-gated live OPDS tests; explicit lane only
SpeedReadUITests/              // XCTest, including launch-arg-driven backdoors
docs/plans/                    // Live working docs — design + plan + audit + roadmap
.claude/commands/              // Project-scoped slash commands (TestFlight deploy)
```

`SpeedRead/Engine/RSVPEngine.swift` is shared by iOS and watchOS targets via Xcode
target membership (not a separate package).

## Architecture conventions

Swift 6 language mode and complete strict-concurrency checking are explicit in every target
configuration. App targets retain MainActor default isolation and approachable concurrency;
pure value calculations opt out with `nonisolated`, while tests of actor-owned state use
`@MainActor`. OPDS requests cross the network actor as Sendable configuration snapshots,
never SwiftData models, and date parsing owns its mutable formatter per call. WatchConnectivity
callbacks are nonisolated and forward Sendable values to MainActor for state changes.
**Do not remove `nonisolated` from a `WCSessionDelegate` method.** WatchConnectivity calls
them on its own queue; with MainActor default isolation they are implicitly `@MainActor`
even with no annotation in sight, and under Swift 6 the executor check is compiled into the
`@objc` thunk, so the app SIGTRAPs at launch. That is roadmap B27, and it was invisible for
the whole life of the watch app because Swift 5 does not run the check.

- **State**: SwiftUI + `@Observable` (RSVPEngine) + SwiftData `@Model`. Avoid
  `ObservableObject` for new code — `WatchSyncService` is the legacy holdout because
  WCSessionDelegate needs `NSObject`.
- **Persistence**: SwiftData container holds `Book`, `Bookmark`, `Highlight`. Tokenized
  words are persisted on `Book` (field `tokenizedWords`) — never re-tokenize per access;
  call `book.ensureTokensCached()` on appear for legacy migration.
- **Tokenization**: `Book.tokenize(_:)` is the single source of truth. RSVP and reader
  must use it (or the cached `book.words`) so word indices line up across views.
- **Position bounds**: `ReadingPositionCoordinator.clampedIndex` in
  `Engine/ReadingPositionCoordinator.swift` is the shared iOS/watchOS implementation; reader,
  RSVP, sync, watch library and crown conversions use it. Clamp both sides even for decoded
  payloads: internal callers can construct payloads directly. iOS commit operations extend
  the coordinator in `Views/ReaderSession.swift`.
- **Reader↔RSVP handoff**:
  - Reader writes `book.lastReadWordIndex` on tap, then opens RSVP.
  - RSVP `Close` button: `engine.snapshotIndexAndPause()` → save → dismiss (atomic; do
    NOT use `engine.stop()` first — it zeros currentIndex).
  - Reader's `.onChange` of dismiss re-scrolls to the new last-read word.
- **Reader scroll race**: Use `.task(id: cachedWords.count)` to scroll-to-last-read after
  layout. Do not reintroduce `DispatchQueue.main.asyncAfter` for layout timing.
- **WordFlowLayout**: custom SwiftUI `Layout` for tappable wrapping word grid. Each word
  is a `Button` with `.buttonStyle(.plain)` (NOT `onTapGesture` — breaks Voice Control).
- **Watch sync**: books try `sendMessage` → fall back to `transferFile`. Positions go by
  `updateApplicationContext` always, plus `sendMessage` (no reply) when reachable; while a device
  plays it sends a message-only heartbeat each second. There is **no offer** between phone and
  watch: places apply silently, last-write-wins on `browseDate` (CORPUS §4.4). Pure rules live in
  `Connectivity/LiveHandoffLogic.swift`; presence, yield and coalescing in `WatchSyncService`.
  Every pause must commit (the commit is the release); a yield must never commit. Library
  persists on watch as `watchlibrary.json` in the documents directory.

## @AppStorage keys (don't rename without migration)

| Key | Type | Where |
|---|---|---|
| `hasCompletedOnboarding` | Bool | ContentView |
| `selectedThemeId` | String | ThemeManager (UserDefaults) |
| `readerFontSize` | Double | ReaderView |
| `readerLineSpacing` | Double | ReaderView |
| `readerThemeMode` | String (parchment/sepia/night) | ReaderView |
| `rsvpLastWPM` | Int | RSVPView, ReaderView |
| `rsvpHasScrubbed` | Bool | RSVPView — hides the "Drag right to go back, left to go ahead" hint after the first drag |
| `positionSyncDeviceID` | String (UUID) | ServerPositionSync — this device's KOSync `device_id`; renaming it makes the server see a new device |
| `positionSyncDeclinedOffers` | [String: Double] | ServerPositionSync — book id → declined server timestamp |
| `positionSyncDismissedPlaceNotices` | [String] | ServerPositionSync — server ids whose "turn on Share my place" note the reader dismissed |
| `annotationSyncPendingDeletes` | [String: [String]] | ServerAnnotationSync — book id → this app's annotation ids deleted here, not yet deleted on the server |
| `annotationSyncForgotten` | [String: [String]] | ServerAnnotationSync — book id → other readers' annotation ids deleted here (only their reader can delete them on the server), so they are not taken back |

## Build & test commands

```bash
# Default lane: hermetic iOS unit tests with app + watch-app coverage instrumentation.
# Hermetic.xctestplan is the scheme default, so no -testPlan or -only-testing is needed.
xcodebuild test \
  -project SpeedRead.xcodeproj \
  -scheme SpeedRead \
  -destination 'platform=iOS Simulator,id=<ios-udid>' \
  -parallel-testing-enabled NO

# Live OPDS integration lane (requires all four environment variables).
SPEEDREAD_LIVE_OPDS=1 \
SPEEDREAD_TEST_OPDS_URL=... \
SPEEDREAD_TEST_OPDS_USER=... \
SPEEDREAD_TEST_OPDS_PASSWORD=... \
xcodebuild test \
  -project SpeedRead.xcodeproj \
  -scheme SpeedRead \
  -testPlan Integration \
  -destination 'platform=iOS Simulator,id=<ios-udid>' \
  -parallel-testing-enabled NO

# iOS UI lane — explicit because it is intentionally absent from the default lane.
xcodebuild test \
  -project SpeedRead.xcodeproj \
  -scheme SpeedRead \
  -testPlan UI \
  -destination 'platform=iOS Simulator,id=<ios-udid>' \
  -parallel-testing-enabled NO

# watchOS hermetic unit lane with watch-app coverage.
xcodebuild test \
  -project SpeedRead.xcodeproj \
  -scheme 'SpeedReadWatch Watch App' \
  -destination 'platform=watchOS Simulator,id=<watch-udid>' \
  -parallel-testing-enabled NO

# Run both hermetic destinations, print worst-first per-file coverage, and enforce a gate.
# CI runs exactly this line; the floor is ATTRIBUTABLE coverage, never headline.
Scripts/coverage.sh 90

# Run both UI plans. Deliberately NOT part of coverage.sh: a UI test drives the whole app
# through its host, so every view it walks past records as covered with nothing asserting.
Scripts/ui-lanes.sh
```

**CI has two hosts.** Pushes run headless on the MacBook (`mbp-build-speedread`, Xcode 26.3, iOS
26.x), which keeps them off the Studio. The MacBook can't install Xcode 27, so a green push says
nothing about iOS 27. Before a release, run the same jobs on the Studio (`speedread-mac`, Xcode 27,
iOS 27), which is also what archives the release:

```bash
ghx workflow run CI --ref main -f ios27=true
```

That run sets `SPEEDREAD_REQUIRE_IOS_MAJOR=27`. Its tests run through `anybuild` on simulators of the docked M1
MacBook Pro (Xcode 27, iOS 27.0, watchOS 26.5): since 2026-12-21 the Studio has no simulators. That Mac isn't the build
MacBook above.

`Scripts/coverage.sh` accepts `SPEEDREAD_IOS_DESTINATION` and
`SPEEDREAD_WATCH_DESTINATION` as complete xcodebuild destination strings. It also accepts
`SPEEDREAD_DERIVED_DATA_PATH` and `SPEEDREAD_CLONED_SOURCE_PACKAGES_PATH`; otherwise it uses
`dd-lease` when available. The script runs the iOS and watchOS lanes serially.

Pre-allowed in `.claude/settings.local.json`: `Bash(xcodebuild test:*)`.

### Honesty gates — cheap, no simulator, run before any build

```bash
Scripts/honesty-gates.sh    # runs all eleven, cheapest first. RUN THIS BEFORE EVERY PUSH.
```

It is the single list; CI runs the same script. Individually:

```bash
actionlint                                # workflow files parse and their contexts exist
python3 Scripts/assertion-audit.py .      # no test may be assertion-free, or end on a sleep
python3 Scripts/lane-audit.py             # every target in a plan, every plan in a lane
python3 Scripts/shared-source-audit.py    # no filename may exist in both trees as two real files
python3 Scripts/network-isolation-audit.py # no test-tree session can reach the wire un-stubbed
Scripts/executed-tests-control.sh         # the executed-test parser reports true counts
Scripts/public-log-filter-control.sh      # lane output printed to public CI logs names no physical device
python3 Scripts/attributable-coverage.py --self-test   # classifier reads code not comments; and
                                                       # holds non-shipping files out of the grade
python3 Scripts/lane-runtime.py --self-test            # a lane's OS receipt fails when it can't be read
python3 Scripts/doc-link-audit.py .       # every relative Markdown link resolves, headings included
python3 Scripts/doc-link-audit.py --self-test          # and the link gate is proven in both directions
```

**`actionlint` is the one gate CI cannot run for itself.** If `ci.yml` is unparseable GitHub
creates no run at all, so a CI step that lints the workflow never executes — CI does not fail, it
silently stops existing, and the push looks entirely normal. That happened here on 2026-09-04:
`${{ runner.temp }}` in a workflow-level `env:` block, where the `runner` context does not exist.
Three days of "green" meant "never ran". Run the gates locally before pushing.

These exist because a test can be real, correct, and still incapable of failing a build. Four
separate things have to be true, and each has broken here at least once:

```
target exists -> in a test plan -> plan invoked by a lane -> lane executes tests
                                                          -> and the test is aimed at the
                                                             copy that ships on that platform
```

A seventh thing has to be true before any of the others matter: **the workflow file has to be valid**,
or none of the gates run and their absence is invisible. That is `actionlint`, and it is why the
gates must be run locally rather than trusted to CI.

A sixth thing has to be true and is not on that line at all: the count of executed tests has to
be *real*. Both lanes decide "this lane is green" from a parser, and a parser that fails open
certifies an empty lane — so `Scripts/lib/executed-tests.awk` is the single copy of it and
`executed-tests-control.sh` asserts expected counts against fixture logs, including the exact
regex-literal bug that once made it return 1 for every input.

A ninth thing is true of the docs rather than the lanes: **a citation has to resolve**. On
2026-09-07 the roadmap's leg-28 entry ended `See [results and command receipts](...) and [all
uncovered-line dispositions](...)`, naming two files — one had been moved and renamed, the other
was never written at all. A link to nothing reads exactly like a link to something, so the entry
asserted evidence it did not have and nothing anywhere could notice. That is the same shape as an
assertion-free test: a test that cannot fail inflates coverage, a citation that cannot fail
inflates confidence, and this project's whole claim to honesty is its evidence trail.
`doc-link-audit.py` checks heading anchors too, because a link to a deleted section silently lands
the reader at the top of the file and still looks like it worked. Its self-test asserts both
directions, and it was proven against the real pre-fix tree, not only against fixtures it authored
itself.

A tenth thing is true of the OS: **a lane has to show which one it ran on.** A passing lane deletes
its result bundle, and a test that branches on `#available` passes on either side, so a run meant
to cover iOS 27 could land on an older runtime and stay green. `lane-runtime.py` prints the device
and OS from each lane's own bundle, and fails an iOS lane that was required to reach another version.

An eighth thing has to be true for a green lane to mean anything: **the tests have to be hermetic**.
A suite that can reach the network is a suite whose result depends on someone else's server, and it
fails in the direction nobody audits — green when the network happened to answer. `network-isolation-
audit.py` holds the two platform rules apart, because they are genuinely different facts: on iOS,
global `URLProtocol` registration covers `URLSession.shared` but NOT a session built from a custom
configuration, so custom sessions are centralized in the harness file; on watchOS, global
registration was observed not to intercept `URLSession.shared` at all, so the watch trees may not
use it. That audit was wired only into `Scripts/coverage.sh` until 2026-09-06 — correct, passing,
and unaffordable, since reaching it meant two simulator boots first. It is a cheap gate now.

`lane-audit.py` covers the first four; `shared-source-audit.py` covers the fifth, by refusing to
let a shared file exist as two real copies — **including byte-identical ones**, because identical
today is a copy that drifts tomorrow with nothing to notice. It audits the two TEST trees on the
same rule, and for a sharper reason: a drifted source copy renders the wrong colour, while a
drifted test copy takes an assertion out of one platform's lane and leaves that lane green. Both take exemptions only as a dict
entry carrying a written reason, and both fail on an exemption naming something that no longer
exists. `assertion-audit.py` additionally flags a test that sleeps and then asserts nothing, which
is the mechanical signature of a screenshot-capture holder wearing a test's name.

## Debug launch arguments

iOS app reads these from `ProcessInfo.processInfo.arguments` to enable scripted
verification without driving the UI:

| Flag | Effect |
|---|---|
| `-hasCompletedOnboarding YES` | Skip onboarding (set in `UserDefaults` form, two-arg) |
| `--auto-send-first-book` | Auto-fires `WatchSyncService.sendBook` on first book ~1s after launch |
| `--auto-open-first-book` | Auto-navigates into ReaderView for the first Metamorphosis (or first) book ~800ms after launch |
| `--auto-open-settings` / `--auto-open-browse` | Opens the Settings / Browse sheet ~700ms after launch |
| `--auto-open-theme-picker` | **DEBUG builds only.** Opens the shelf-theme picker ~700ms after launch |
| `--auto-open-rsvp` | **DEBUG builds only.** Inside `--auto-open-first-book`: presents RSVP ~800ms after the reader loads |
| `--auto-open-reader-sheet=settings\|chapters\|bookmarks\|highlights` | **DEBUG builds only.** Inside `--auto-open-first-book`: presents that reader sheet ~800ms after load |
| `--onboarding-page=N` | **DEBUG builds only.** Onboarding opens on page N (screenshot captures) |
| `--auto-open-servers` | **DEBUG builds only.** Inside `--auto-open-settings`: pushes the server list |
| `--auto-open-server-edit` | **DEBUG builds only.** Inside the server list: opens the new-server editor |
| `--auto-open-feed-entry` | **DEBUG builds only.** Inside `--auto-open-browse`: pushes the first book's detail page once the feed loads |
| `--seed-test-opds-server` | **DEBUG builds only.** Seeds an OPDS server from the environment (below) so Browse/Detail can be captured without driving the Settings form |
| `--reset-onboarding` | **DEBUG builds only.** Clears the persisted `hasCompletedOnboarding` so a UI test can watch onboarding *complete*. Do NOT reach for `-hasCompletedOnboarding NO` instead: the argument domain outranks the persistent one on read, so the write onboarding performs stays masked and the app never advances — the shadow that makes the test repeatable is the same thing that makes it unable to prove anything |

Use these via `xcrun simctl launch <udid> com.legitimateapps.SpeedRead --auto-send-first-book`
to drive flows without XCUITests cloning the simulator.

### Test-server credentials live in the environment, never in the repo

The OPDS seeder and the live integration suite both read their server and credentials from
environment variables. Nothing secret is committed, and nothing secret reaches a shipping
binary — the seeder is inside `#if DEBUG`, so it is compiled out of Release entirely.

| Variable | Used by |
|---|---|
| `SPEEDREAD_TEST_OPDS_URL` | seeder + live tests |
| `SPEEDREAD_TEST_OPDS_USER` | seeder + live tests |
| `SPEEDREAD_TEST_OPDS_PASSWORD` | seeder + live tests |
| `SPEEDREAD_TEST_OPDS_NAME` | seeder only (optional, display name) |
| `SPEEDREAD_LIVE_OPDS=1` | live tests only — required to enable the suite |
| `SPEEDREAD_TEST_ANNOTATION_BOOK_ID` | live annotation-sync tests only — the server's id for a copy of *The Metamorphosis* (its KOReader test plants XPointers from that EPUB) |

```bash
# Seed the debug app on a simulator (simctl needs the SIMCTL_CHILD_ prefix)
SIMCTL_CHILD_SPEEDREAD_TEST_OPDS_URL="https://example/opds/" \
SIMCTL_CHILD_SPEEDREAD_TEST_OPDS_USER="someuser" \
SIMCTL_CHILD_SPEEDREAD_TEST_OPDS_PASSWORD="secret" \
xcrun simctl launch <udid> com.legitimateapps.SpeedRead --seed-test-opds-server

# Run the live integration suite through its explicit test-plan lane
SPEEDREAD_LIVE_OPDS=1 SPEEDREAD_TEST_OPDS_URL=... \
SPEEDREAD_TEST_OPDS_USER=... SPEEDREAD_TEST_OPDS_PASSWORD=... \
xcodebuild test ... -testPlan Integration
```

The suite stays skipped unless **all** of the variables are supplied, so a partial
configuration can never silently point tests at the wrong server.

## Sample books

Loaded on first launch by `SampleBookLoader` from the app bundle:

- `TheYellowWallpaper.epub`
- `TheMetamorphosis.epub`
- `AChristmasCarol.epub`
- `AChristmasCarol.pdf`

`loadSampleBooksIfNeeded()` is idempotent (returns early if any books exist), and is
guarded by `didLoadSamples` state so it doesn't run on every `.task`.

## Format support

| Format | Extractor | Notes |
|---|---|---|
| `.pdf` | `PDFExtractor` | PDFKit |
| `.epub` | `EPUBExtractor` | Pure-Swift ZIP (Compression framework, deflate); parses container.xml → OPF → spine; HTML stripper handles common entities |
| `.txt` / `.text` | `TextFileExtractor` | UTF-8 → ISO Latin1 → MacRoman fallback. `detectTitle` rejects ALL CAPS, "CHAPTER N", "PROLOGUE", pure punctuation; recognizes "Title:" Project Gutenberg headers |
| `.rtf` | `RTFExtractor` | `NSAttributedString(documentType: .rtf)` |

`.rtfd` is **not** supported (it's a directory bundle; `Data(contentsOf:)` would fail).

## Known false positives

- **SourceKit may show "No such module 'Testing'" or "Cannot find type Book in scope"**
  in test files. These are stale-index diagnostics — builds pass. Do not "fix" by
  rearranging imports; just rebuild.
- Simulator shells occasionally crash (`system shell crashed`). Recovery:
  `xcrun simctl shutdown <udid>` then reboot.
- `xcodebuild test -scheme SpeedRead` selects `Hermetic.xctestplan` by default. The live OPDS and
  UI suites run only when `-testPlan Integration` or `-testPlan UI` is explicit.

## Gotchas

- **XCUITest clones simulators.** Tests that depend on watch pairing / WCSession will
  hit a phantom clone with no paired watch. Use the `--auto-*` launch flags instead.
- **Pairing is manual for the watch sim.** No Xcode auto-pair. Run
  `xcrun simctl pair <watch-udid> <phone-udid>` before testing connectivity, then boot
  both.
- **`engine.stop()` zeros `currentIndex`.** Use `pause()` or `snapshotIndexAndPause()`
  before reading the index for persistence.
- **End-of-book progress.** `RSVPEngine.didFinish` is a separate flag from
  `currentIndex`. `progress` returns 1.0 when finished, even though `currentIndex` sits
  at `count - 1`.
- **A hosted view outlives its test.** Any `ModelContainer` whose models reach a hosted view needs
  `.keptAliveForHostedViews()` (`SpeedReadTests/HostedModelContainers.swift`). Without it a queued
  `.task` or `.onDisappear` reads a `Book` after the container is gone, SwiftData traps, and the
  test running by then takes the blame. Whether it happens depends on machine speed: this passed on
  the Studio for months and crashed on the MacBook.
- **PDFKit changed on OS 27, whatever SDK the app was built with.** Page text can hold U+FFFC, which
  `AttachmentMarkers` removes, and a page's lines can come back in another order. `PDFDocument`'s
  writer also drops the outline, while reading one still works, so a fixture that needs an outline
  has to write its PDF by hand.
- **`ContentView` reads onboarding from `@AppStorage`**, but UI tests pass it via
  `-hasCompletedOnboarding YES` launch arg (UserDefaults shadow). Both work.

## Live docs

`docs/plans/` is the source of truth for in-flight work. Two are live:

- `2026-04-28-reader-overhaul.md` — reader redesign, tap-to-RSVP, red highlight,
  format support. Mostly shipped.
- `2026-04-28-audit-and-roadmap.md` — bug/improvement/feature backlog with IDs and
  per-round status. Update the Status column and the Changelog when items land.

Older plans (RSVP v1/v2, watch sync, reading-room redesign) are historical context.

## Style preferences

- Concise commits: `feat(area): summary`, `fix(area): summary`, `chore: summary`.
- Co-author tag: `Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>`.
- Tests use Swift Testing (`@Suite`, `@Test`, `#expect`) for new code; XCTest is
  acceptable for UI tests.
- Don't add backwards-compat shims, dead code, or "removed" comments. Delete it.
- The user prefers TDD where reasonable, clean architecture, modern Swift idioms.
- Verify UI changes by screenshot through XcodeBuildMCP — low-res / high-compression
  JPEGs (`sips -Z 600 -s formatOptions 35`) to keep tokens small.

## TestFlight deploy

Slash command lives at `.claude/commands/deploy-app-to-testflight-legitimate.md`.
ASC API key at `~/.appstoreconnect/`. Uses native `xcodebuild archive` + `altool` /
`xcrun notarytool`. `ExportOptions.plist` is at the repo root.
