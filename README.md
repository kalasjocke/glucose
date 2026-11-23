# Glucose

A macOS menu bar app that shows your latest Dexcom reading in mmol/L. Click it
to see a chart of the last 1 to 24 hours.

<img src="docs/screenshot.png" width="390" alt="The Glucose popover with a 3-hour chart and the latest reading of 7.3 mmol/L">

It reads from Dexcom Share, the same service the Dexcom follow app uses, so
Share must be turned on in the Dexcom app.

## Requirements

- macOS 14 or later
- Xcode 16 or later
- A Dexcom Share account

## Build and run

```sh
make run
```

This builds into `./build`, quits any running copy and opens the new build. You
can also open `Glucose.xcodeproj` in Xcode and press Run. The app has no Dock
icon.

## Install

To keep Glucose running and start it at login:

```sh
make install
```

The project signs with the development team `BWHF2V8Q88`. To build it with
your own Apple ID, sign in under Xcode, Settings, Accounts and set
`DEVELOPMENT_TEAM` in `Glucose.xcodeproj` to your team ID. A free Personal Team
works. The build creates the Apple Development certificate if it's missing.
macOS ties the Keychain item to the team ID, so it asks for the password once
instead of after every rebuild.

`make install` builds a Release copy, installs it to
`~/Applications/Glucose.app` and starts it with the launchd agent
`~/Library/LaunchAgents/local.glucose.plist`. It quits any copy started with
`make run`. Run it again to update. `make uninstall` stops the agent and
removes the app.

## Setup

1. Click the menu bar item and choose **Open Settings…**
2. Pick your region (Outside US or United States) and enter your Dexcom Share
   username and password.
3. Click **Save & Connect**.

The app polls for new readings every minute. It stores the credentials in the
macOS Keychain under the service `se.kalasjocke.glucose.dexcom`. To remove
them:

```sh
security delete-generic-password -s se.kalasjocke.glucose.dexcom
```
