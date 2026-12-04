# Glucose

A macOS menu bar app that shows the latest Dexcom Share reading and a chart of
recent readings. See `README.md` for building, installing and setup.

## The user

- Joakim lives in the Nordics and uses a Dexcom CGM with Dexcom Share outside
  the US (`shareous1.dexcom.com`).
- Default to the Outside US region and mmol/L.

## Structure

- AppKit owns the menu bar: `StatusBarController` creates the `NSStatusItem`
  and shows SwiftUI views in a `PopoverPanel`. Settings open in an AppKit window
  (`SettingsWindowController`).
- The chart uses Swift Charts. The deployment target is macOS 14.
- `DexcomShareClient` talks to Dexcom Share. On `SessionIdNotFound`,
  `SessionNotValid` or HTTP 500 it signs in again once and retries.
- `GlucoseStore` polls once a minute. When the latest reading is old enough
  that a new one is due, it polls every 15 seconds.

## Xcode project

- The project uses filesystem-synchronized groups (`objectVersion = 77`). New
  files under `Glucose/` are part of the target without editing
  `project.pbxproj`.
- `Info.plist` is excluded from the target in a
  `PBXFileSystemSynchronizedBuildFileExceptionSet`.
- `make build` builds into `./build`. `make run` builds, quits the running copy
  and opens the new one.

## Out of scope

- Alerts and sounds.
- A mg/dL display or a units toggle.
- Other data sources, such as LibreLinkUp or Nightscout.
- Signing for distribution.
