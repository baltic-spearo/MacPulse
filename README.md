# MacPulse

![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-007AFF?style=for-the-badge&logo=swift&logoColor=white)
![Swift Charts](https://img.shields.io/badge/Swift%20Charts-5856D6?style=for-the-badge)
![macOS 27+](https://img.shields.io/badge/macOS-27%2B-000000?style=for-the-badge&logo=apple&logoColor=white)
![Xcode](https://img.shields.io/badge/Xcode-147EFB?style=for-the-badge&logo=xcode&logoColor=white)

MacPulse is a native macOS menu bar app for checking system activity at a glance. Click the monitor icon to see live CPU, RAM, battery health, storage, and network information in one compact panel.

![MacPulse dashboard with CPU, RAM, battery health, storage, and network cards](docs/images/macpulse-dashboard.png)

## Features

| Metric | What you see |
| --- | --- |
| **CPU** | System-wide usage, logical core count, and a blue history graph |
| **RAM** | Estimated memory used, installed memory, usage percentage, and a purple history graph |
| **Battery Health** | Maximum capacity, battery condition, and a colour-coded icon |
| **Storage** | Used and total space on the startup disk, with a percentage and progress bar |
| **Network** | Wi-Fi and Ethernet download and upload speeds, with a green activity graph |

MacPulse samples CPU, RAM, and network activity about once per second and keeps the latest 30 readings for each graph, even while the panel is closed. It runs without a Dock icon and includes optional **Launch at Login** and **Quit MacPulse** controls.

## Install

**Requires macOS 27 or later.**

1. Download the MacPulse ZIP from [GitHub Releases](https://github.com/baltic-spearo/MacPulse/releases).
2. Unzip it and move `MacPulse.app` to **Applications**.
3. Open MacPulse and click the monitor icon in the menu bar.

The first release is tagged `v1.0.0`. Each release tag identifies the source commit for that version.

## Technology stack

| Technology | Role |
| --- | --- |
| **Swift** | Sampling, calculations, and app logic |
| **SwiftUI** | Menu bar panel, metric cards, and controls |
| **Swift Charts** | CPU, RAM, and network history graphs |
| **Darwin** | CPU, memory, and network interface counters |
| **Foundation** | Storage readings, battery report parsing, and value formatting |
| **Service Management** | Optional launch at login |
| **Swift Testing** | Automated tests for calculations, parsing, and background sampling |

## Build from source

You’ll need Xcode with the macOS 27 SDK.

```bash
git clone https://github.com/baltic-spearo/MacPulse.git
cd MacPulse
open MacPulse.xcodeproj
```

In Xcode, select the **MacPulse** scheme and **My Mac** as the run destination. Press **⌘R** to build and run.

## Tests

Press **⌘U** in Xcode to run the **19 Swift Testing tests**. The suite covers CPU and RAM calculations, battery health parsing, storage usage, network rates, and history collection while the panel is closed.

## Author

Created by [@baltic-spearo](https://github.com/baltic-spearo).
