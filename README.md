# MacPulse

MacPulse is a lightweight macOS menu bar app for checking system performance at a glance. Click the monitor icon to see live CPU and RAM usage in a compact panel built with SwiftUI and Swift Charts.

## 📊 Features

- **CPU** — See overall usage, the logical core count, and a blue history graph.
- **RAM** — See estimated used memory, total installed memory, usage percentage, and a purple history graph.
- Both readings refresh about once per second while the panel is open. Sampling stops when it closes, and each graph keeps up to 30 readings.

## 🛠️ Run locally

You’ll need macOS 27 or later and Xcode with the macOS 27 SDK.

1. Clone the repository and open `MacPulse.xcodeproj` in Xcode.
2. Select the **MacPulse** scheme and **My Mac** as the run destination.
3. Press **⌘R**, then click the monitor icon in the macOS menu bar.

## 🧪 Tests

Press **⌘U** in Xcode to run the eight Swift Testing unit tests. They cover idle, partial, and full CPU load, an interval with no elapsed CPU ticks, and RAM usage at zero, half, full, and zero installed capacity.

## 🗺️ Roadmap

- 🔋 Battery health
- 💾 Storage usage
- 🌐 Network activity
- ⚙️ Launch at login and background monitoring
- 📦 GitHub Releases
