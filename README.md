# Multi-Calc

Multi-Calc for iPhone and iPad requires iOS 15 or later. Open the shared **Multi-Calc** scheme in current Xcode and choose an iOS Simulator.

## Build and test

With an iOS Simulator booted:

```sh
xcodebuild -project Multi-Calc.xcodeproj -scheme Multi-Calc \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO test
```

Add `-only-testing:Multi-CalcUITests` to run just the UI tests. Use your simulator's name and add its `OS` version to the destination if multiple runtimes have that device.

## Install a simulator build

Extract the simulator build ZIP, then run these commands from the extracted directory with the desired simulator booted:

```sh
xcrun simctl install booted Multi-Calc.app
xcrun simctl launch booted Multi-Calcrfc1034identifier
```

The simulator build cannot install on a physical device. For TestFlight, confirm the existing App Store Connect app's bundle identifier and select its Apple Developer team in Xcode before archiving and uploading.
