# GhostScreen

A lightweight iOS SDK that provides a SwiftUI modifier to protect sensitive content from side-viewers. When a user rotates their device sideways (around the vertical axis), a privacy overlay automatically darkens the marked views.

## Requirements

- iOS 15.0+
- Swift 5.9+
- Device with gyroscope (CoreMotion)

## Installation

### Swift Package Manager

Add GhostScreen to your project via Xcode:

1. Go to **File > Add Package Dependencies...**
2. Enter the repository URL
3. Select the version rule and add the package

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/berkaymenekse/iosGhostScreen.git", from: "1.0.0")
]
```

Then add `"GhostScreen"` as a dependency of your target.

## Usage

### Basic

Apply the `.ghostScreen()` modifier to any view you want to protect:

```swift
import GhostScreen

struct BankAccountView: View {
    var body: some View {
        VStack {
            Text("Balance: $12,345.67")
                .ghostScreen()

            Text("This text is not protected")
        }
    }
}
```

### Custom Configuration

```swift
Text("Top Secret")
    .ghostScreen(
        configuration: GhostScreenConfiguration(
            activationAngle: 20,      // Start darkening at 20° from center
            fullObscureAngle: 50,     // Fully dark at 50°
            overlayColor: .black,     // Overlay color
            maxOpacity: 1.0           // Full black at maximum
        )
    )
```

### Shared Manager

When multiple views need privacy protection, use a shared manager to avoid running multiple CoreMotion instances:

```swift
struct ContentView: View {
    @StateObject private var ghostManager = GhostScreenManager()

    var body: some View {
        VStack {
            Text("Secret 1").ghostScreen()
            Text("Secret 2").ghostScreen()
            Text("Secret 3").ghostScreen()
        }
        .ghostScreenProvider(ghostManager)
        .onAppear { ghostManager.startMonitoring() }
        .onDisappear { ghostManager.stopMonitoring() }
    }
}
```

### Recalibration

If the user changes their seating position, you can reset the reference angle:

```swift
ghostManager.recalibrate()
```

## Configuration Options

| Parameter | Default | Description |
|---|---|---|
| `activationAngle` | 15° | Angle threshold before overlay starts appearing |
| `fullObscureAngle` | 45° | Angle at which overlay reaches maximum opacity |
| `overlayColor` | `.black` | Color of the privacy overlay |
| `maxOpacity` | 0.95 | Maximum opacity the overlay can reach |
| `motionUpdateInterval` | 1/30s | How frequently motion data is sampled |
| `animated` | `true` | Whether opacity changes are animated |
| `animationDuration` | 0.15s | Duration of opacity transition animations |

## How It Works

GhostScreen uses `CoreMotion` to track the device's yaw (rotation around the vertical axis). When the view appears, it records the current yaw as the reference "center" position. As the user rotates the device left or right beyond the `activationAngle`, a colored overlay fades in proportionally until it reaches `maxOpacity` at `fullObscureAngle`.

## Info.plist

Your app must include the `NSMotionUsageDescription` key in its Info.plist:

```xml
<key>NSMotionUsageDescription</key>
<string>Used to detect viewing angle for privacy protection.</string>
```

## License

MIT
