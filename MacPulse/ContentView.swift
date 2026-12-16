import SwiftUI
import Charts

struct ContentView: View {
    @State private var cpuUsagePercent: Double? = nil
    @State private var ramPercent: Double? = nil
    @State private var cpuHistory: [Double] = []
    @State private var ramHistory: [Double] = []
    @State private var samplingTask: Task<Void, Never>?
    @State private var ramSample: RAMSample?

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

                if let cpuUsagePercent {
                    Text("\(Int(cpuUsagePercent.rounded()))%")
                        .monospacedDigit()
                } else {
                    Text("...")
                        .foregroundStyle(.secondary)
                }
                
                Chart(cpuHistory.indices, id: \.self) { index in
                    AreaMark(
                        x: .value("Sample", index),
                        yStart: .value("Baseline", 0.0),
                        yEnd: .value("CPU usage", cpuHistory[index])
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
                        y: .value("CPU usage", cpuHistory[index])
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

                    if let ramSample {
                        let bytesPerGiB = 1_073_741_824.0
                        let used = Double(ramSample.usedBytes) / bytesPerGiB
                        let total = Double(ramSample.totalBytes) / bytesPerGiB

                        Text("\(used, specifier: "%.1f") of \(total, specifier: "%.0f") GB")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()

                if let ramPercent {
                    Text("\(Int(ramPercent.rounded()))%")
                } else {
                    Text("—")
                }
                
                Chart(ramHistory.indices, id: \.self) { index in
                    AreaMark(
                        x: .value("Sample", index),
                        yStart: .value("Baseline", 0.0),
                        yEnd: .value("RAM usage", ramHistory[index])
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
                        y: .value("RAM usage", ramHistory[index])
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
        }
        .frame(width: 260)
        .padding()
        .onAppear {
            ramSample = readRAMSample()
            if let sample = ramSample {
                ramPercent = ramUsagePercent(for: sample)
            }
            samplingTask?.cancel()
            cpuUsagePercent = nil

            samplingTask = Task {
                var older = readCPUSample()

                while !Task.isCancelled {
                    do {
                        try await Task.sleep(for: .seconds(1))
                    } catch {
                        return
                    }

                    guard !Task.isCancelled else { return }

                    let newer = readCPUSample()

                    if let older, let newer {
                        cpuUsagePercent = cpuUsage(from: older, to: newer)
                    } else {
                        cpuUsagePercent = nil
                    }
                    
                    if let cpuUsagePercent {
                        cpuHistory.append(cpuUsagePercent)

                        if cpuHistory.count > 30 {
                            cpuHistory.removeFirst()
                        }

                    }
                    
                    ramSample = readRAMSample()

                    if let sample = ramSample {
                        ramPercent = ramUsagePercent(for: sample)
                    } else {
                        ramPercent = nil
                    }

                    if let ramPercent {
                        ramHistory.append(ramPercent)

                        if ramHistory.count > 30 {
                            ramHistory.removeFirst()
                        }
                    }

                    older = newer
                }
            }
        }
        .onDisappear {
            samplingTask?.cancel()
            samplingTask = nil
        }
    }
}

#Preview {
    ContentView()
}
