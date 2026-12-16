import Foundation
import Observation

@MainActor
@Observable
final class SystemMonitor {
    private(set) var cpuUsagePercent: Double?
    private(set) var cpuHistory: [Double] = []
    private(set) var ramSample: RAMSample?
    private(set) var ramPercent: Double?
    private(set) var ramHistory: [Double] = []
    private(set) var networkUsage: NetworkRates?
    private(set) var networkHistory: [Double] = []

    @ObservationIgnored private var previousCPU: CPUSample?
    @ObservationIgnored private var previousNetwork: NetworkSample?

    init() {
        sample()

        Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(1), tolerance: .milliseconds(100))
                } catch {
                    return
                }

                guard !Task.isCancelled, let self else { return }
                self.sample()
            }
        }
    }

    private func sample() {
        let currentCPU = readCPUSample()
        if let previousCPU, let currentCPU {
            cpuUsagePercent = cpuUsage(from: previousCPU, to: currentCPU)
        } else {
            cpuUsagePercent = nil
        }
        previousCPU = currentCPU
        Self.append(cpuUsagePercent, to: &cpuHistory)

        let currentRAM = readRAMSample()
        ramSample = currentRAM
        ramPercent = currentRAM.flatMap(ramUsagePercent(for:))
        Self.append(ramPercent, to: &ramHistory)

        let currentNetwork = readNetworkSample()
        if let previousNetwork, let currentNetwork {
            networkUsage = networkRates(from: previousNetwork, to: currentNetwork)
        } else {
            networkUsage = nil
        }
        previousNetwork = currentNetwork
        let combinedRate = networkUsage.map { $0.download + $0.upload }
        Self.append(combinedRate, to: &networkHistory)
    }

    private static func append(_ value: Double?, to history: inout [Double]) {
        guard let value else { return }
        history.append(value)
        if history.count > 30 {
            history.removeFirst()
        }
    }
}
