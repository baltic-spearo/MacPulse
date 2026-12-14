import SwiftUI
import Charts

struct ContentView: View {
    @State private var cpuUsagePercent: Double? = nil
    @State private var cpuHistory: [Double] = []
    @State private var samplingTask: Task<Void, Never>?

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
                VStack(alignment: .leading, spacing: 2) {
                    Label("CPU", systemImage: "cpu")
                    Text("\(ProcessInfo.processInfo.processorCount) Cores")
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
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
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
        }
        .frame(width: 260)
        .padding()
        .onAppear {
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
