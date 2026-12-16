import SwiftUI
import Charts
import ServiceManagement

struct ContentView: View {
    let monitor: SystemMonitor

    @State private var batteryReading: BatteryReading = .unavailable
    @State private var batteryTask: Task<Void, Never>?
    @State private var storageSample: StorageSample?
    @State private var loginStatus: SMAppService.Status = .notRegistered
    @State private var loginError: String?

    private var batteryIconColor: Color {
        switch batteryReading.health {
        case .normal: .green
        case .serviceRecommended: .orange
        case .noBattery, .unavailable: .secondary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "display")
                    .font(.title2)
                    .foregroundStyle(.blue)

                VStack(alignment: .leading, spacing: 2) {
                    Text("MacPulse")
                        .font(.headline)

                    Text("System Monitor")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }

            HStack {
                Image(systemName: "cpu")
                    .font(.system(size: 24))
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text("CPU")

                    Text("\(ProcessInfo.processInfo.processorCount) cores")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()

                if let cpuUsagePercent = monitor.cpuUsagePercent {
                    Text("\(Int(cpuUsagePercent.rounded()))%")
                        .monospacedDigit()
                } else {
                    Text("...")
                        .foregroundStyle(.secondary)
                }
                
                Chart(monitor.cpuHistory.indices, id: \.self) { index in
                    AreaMark(
                        x: .value("Sample", index),
                        yStart: .value("Baseline", 0.0),
                        yEnd: .value("CPU usage", monitor.cpuHistory[index])
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.15, green: 0.47, blue: 0.88).opacity(0.55),
                                Color(red: 0.15, green: 0.47, blue: 0.88).opacity(0.22)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("Sample", index),
                        y: .value("CPU usage", monitor.cpuHistory[index])
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Color(red: 0.20, green: 0.65, blue: 1.0))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                }
                .chartYScale(domain: 0...100)
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(width: 80, height: 28)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                
            }
            .padding(12)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            .clipShape(RoundedRectangle(cornerRadius: 4))
            HStack {
                
                Image(systemName: "memorychip")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    
                    Text("RAM")

                    if let ramSample = monitor.ramSample {
                        let bytesPerGiB = 1_073_741_824.0
                        let used = Double(ramSample.usedBytes) / bytesPerGiB
                        let total = Double(ramSample.totalBytes) / bytesPerGiB

                        Text("\(used, specifier: "%.1f") of \(total, specifier: "%.0f") GB")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()

                if let ramPercent = monitor.ramPercent {
                    Text("\(Int(ramPercent.rounded()))%")
                } else {
                    Text("—")
                }
                
                Chart(monitor.ramHistory.indices, id: \.self) { index in
                    AreaMark(
                        x: .value("Sample", index),
                        yStart: .value("Baseline", 0.0),
                        yEnd: .value("RAM usage", monitor.ramHistory[index])
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.62, green: 0.24, blue: 0.85).opacity(0.55),
                                Color(red: 0.62, green: 0.24, blue: 0.85).opacity(0.15)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("Sample", index),
                        y: .value("RAM usage", monitor.ramHistory[index])
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Color(red: 0.78, green: 0.39, blue: 0.96))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                }
                .chartYScale(domain: 0...100)
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(width: 80, height: 28)
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            .padding(12)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            HStack {
                Image(systemName: "battery.100")
                    .foregroundStyle(batteryIconColor)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Battery Health")
                    Text(batteryReading.health.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let percent = batteryReading.maximumCapacityPercent {
                    Text("\(percent)%")
                        .monospacedDigit()
                        .accessibilityLabel("Maximum capacity: \(percent) percent")
                }
            }
            .padding(12)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

            HStack {
                Image(systemName: "internaldrive")
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Storage")
                    if let storageSample, let used = storageSample.usedBytes {
                        let usedLabel = ByteCountFormatter.string(fromByteCount: Int64(used), countStyle: .file)
                        let totalLabel = ByteCountFormatter.string(fromByteCount: Int64(storageSample.totalBytes), countStyle: .file)
                        Text("\(usedLabel) of \(totalLabel)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Unavailable")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if let fraction = storageSample?.usedFraction {
                    Text(fraction, format: .percent.precision(.fractionLength(0)))
                        .monospacedDigit()
                    ProgressView(value: fraction)
                        .frame(width: 64)
                        .accessibilityLabel("Storage used")
                }
            }
            .padding(12)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

            networkCard
            Divider()
            menuControls
        }
        .frame(width: 290)
        .padding()
        .onAppear {
            loginStatus = SMAppService.mainApp.status
            storageSample = readStorageSample()
            batteryTask?.cancel()
            batteryTask = Task {
                let reading = await Task.detached { readBatteryHealth() }.value
                guard !Task.isCancelled else { return }
                batteryReading = reading
            }
        }
        .onDisappear {
            batteryTask?.cancel()
            batteryTask = nil
        }
    }

    private var menuControls: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Toggle("Launch at Login", isOn: Binding(
                    get: { loginStatus == .enabled || loginStatus == .requiresApproval },
                    set: { updateLaunchAtLogin($0) }
                ))
                .toggleStyle(.switch)
                .fixedSize()

                Spacer()

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Label("Quit MacPulse", systemImage: "power")
                }
                .buttonStyle(.borderless)
            }

            if loginStatus == .requiresApproval {
                Button("Approve in Login Items") {
                    SMAppService.openSystemSettingsLoginItems()
                }
                .buttonStyle(.borderless)
                .foregroundStyle(Color.accentColor)
            }

            if let loginError {
                Text(loginError)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.caption)
        .controlSize(.small)
    }

    private func updateLaunchAtLogin(_ enabled: Bool) {
        let service = SMAppService.mainApp
        loginError = nil
        defer { loginStatus = service.status }

        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            loginError = "Couldn’t update Launch at Login."
        }
    }

    private var networkCard: some View {
        HStack(spacing: 10) {
            Image(systemName: "network")
                .font(.system(size: 20))
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 4) {
                Text("Network")
                    .font(.headline)
                if let networkUsage = monitor.networkUsage {
                    HStack(spacing: 10) {
                        networkRateLabel(networkUsage.download, direction: "Download", icon: "arrow.down", color: .blue)
                        networkRateLabel(networkUsage.upload, direction: "Upload", icon: "arrow.up", color: .purple)
                    }
                } else {
                    Text("—")
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)

            Chart(monitor.networkHistory.indices, id: \.self) { index in
                AreaMark(x: .value("Sample", index), y: .value("Bytes per second", monitor.networkHistory[index]))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.green.opacity(0.45), .green.opacity(0.15)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                LineMark(x: .value("Sample", index), y: .value("Bytes per second", monitor.networkHistory[index]))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(.green)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            }
            .chartYScale(domain: 0...max(monitor.networkHistory.max() ?? 0, 1_000))
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(width: 92, height: 28)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .accessibilityLabel("Recent combined network activity")
        }
        .padding(12)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }

    private func networkRateLabel(_ bytesPerSecond: Double, direction: String, icon: String, color: Color) -> some View {
        let rate = ByteCountFormatter.string(fromByteCount: Int64(bytesPerSecond.rounded()), countStyle: .decimal) + "/s"

        return Label {
            Text(rate)
                .foregroundStyle(.secondary)
        } icon: {
            Image(systemName: icon)
                .foregroundStyle(color)
        }
        .font(.caption)
        .monospacedDigit()
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityLabel("\(direction) \(rate)")
    }
}

#Preview {
    ContentView(monitor: SystemMonitor())
}
