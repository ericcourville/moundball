# Kucholtz MLB App — iOS

A native SwiftUI port of the original React "ballpark pot tracker" component.
Same logic (ante, pot, turn order, innings, season leaderboard, activity
history) — rebuilt with SwiftUI views and an `ObservableObject` view model
instead of React state/hooks.

## Project layout

```
KucholtzMLBApp-iOS/
├── project.yml                     # XcodeGen spec — generates the .xcodeproj
├── Sources/KucholtzMLBApp/
│   ├── App.swift                   # @main app entry point
│   ├── ContentView.swift           # All SwiftUI views
│   ├── GameViewModel.swift         # Game logic (ported from the React component)
│   └── Models.swift                # HistoryEntry / SeasonStat structs
└── .github/workflows/ios-build.yml # CI build
```

The `.xcodeproj` itself is **not** committed — it's generated fresh each time
by [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml`. This
keeps the repo clean and avoids merge conflicts in Xcode's project file.

## Setting this up in a new GitHub repo

1. Create a new **empty** repository on GitHub (no README/license/gitignore).
2. From this folder:
   ```bash
   git init
   git add .
   git commit -m "Initial iOS port of Kucholtz MLB App"
   git branch -M main
   git remote add origin https://github.com/<your-username>/<your-repo>.git
   git push -u origin main
   ```
3. Go to the repo's **Actions** tab — the `iOS Build` workflow will run
   automatically on the push and on every future push/PR to `main`. You can
   also trigger it manually via **Run workflow**.
4. When it finishes, open the workflow run and download the
   `KucholtzMLBApp-Simulator-Build` artifact from the **Artifacts** section
   to grab the built `.app` bundle.

## What the workflow does (and doesn't) do

- Builds the app **unsigned, for the iOS Simulator** (`CODE_SIGNING_ALLOWED=NO`).
  This is enough to verify the project compiles cleanly on every push — no
  Apple Developer account or certificates needed.
- It does **not** produce a signed `.ipa` for a real device or TestFlight.
  That requires:
  - An active Apple Developer Program membership
  - A signing certificate + provisioning profile
  - Those added as encrypted GitHub Actions secrets, plus an extra
    `xcodebuild archive` + `exportArchive` step

  If/when you want that, let me know and I can add a signed-archive job to
  the workflow — it's a straightforward addition once you have the Apple
  Developer credentials.

## Working on it locally in Xcode

```bash
brew install xcodegen
cd KucholtzMLBApp-iOS
xcodegen generate
open KucholtzMLBApp.xcodeproj
```

Then just build/run onto the Simulator (or your own device, with your own
Apple ID signing) as normal.
