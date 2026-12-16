import Foundation
import Testing
@testable import MacPulse

@Suite
struct MacPulseTests {
    
    @Suite("CPU")
        struct CPU {
            @Test func returnsZeroWhenCPUIsIdle() async  {
                let older = CPUSample(busyTicks: 100, idleTicks: 200)
                let newer = CPUSample(busyTicks: 100, idleTicks: 270)
                let usage = await cpuUsage(from: older, to: newer)
                #expect(usage == 0)
            }
            
            @Test func returnsThirtyPercentUnderPartialLoad() async  {
                let older = CPUSample(busyTicks: 100, idleTicks: 200)
                let newer = CPUSample(busyTicks: 130, idleTicks: 270)
                let usage = await cpuUsage(from: older, to: newer)
                #expect(usage == 30)
            }
            
            @Test func returnsOneHundredPercentWhenCPUIsFullyBusy() async  {
                let older = CPUSample(busyTicks: 100, idleTicks: 200)
                let newer = CPUSample(busyTicks: 130, idleTicks: 200)
                let usage = await cpuUsage(from: older, to: newer)
                #expect(usage == 100)
            }
            
            @Test func returnsNilWhenNoTicksElapsed() async  {
                let older = CPUSample(busyTicks: 100, idleTicks: 200)
                let newer = CPUSample(busyTicks: 100, idleTicks: 200)
                let usage = await cpuUsage(from: older, to: newer)
                #expect(usage == nil)
            }
        }
    
    @Suite("RAM")
        struct RAM {
            @Test func returnsHalfUsageWhenHalfOfRAMIsUsed() async {
                let sample = RAMSample(usedBytes: 12, totalBytes: 24)
                let usage = await ramUsagePercent(for: sample)
                #expect(usage == 50)
            }
            
            @Test func returnsZeroWhenNoRAMIsUsed() async {
                let sample = RAMSample(usedBytes: 0, totalBytes: 24)
                let usage = await ramUsagePercent(for: sample)
                #expect(usage == 0)
            }
            
            @Test func returnsOneHundredWhenAllRAMIsUsed() async {
                let sample = RAMSample(usedBytes: 24, totalBytes: 24)
                let usage = await ramUsagePercent(for: sample)
                #expect(usage == 100)
            }
            
            @Test func returnsNilWhenTotalRAMIsZero() async {
                let sample = RAMSample(usedBytes: 12, totalBytes: 0)
                let usage = await ramUsagePercent(for: sample)
                #expect(usage == nil)
            }
            
        }

    @Suite("Battery")
    struct Battery {
        @Test func mapsGoodConditionToNormal() {
            let health = batteryHealth(from: "Good")
            #expect(health == .normal)
        }

        @Test func mapsMissingConditionToUnavailable() {
            let health = batteryHealth(from: nil)
            #expect(health == .unavailable)
        }

        @Test func mapsServiceCondition() {
            let data = Data(#"{"SPPowerDataType":[{"_name":"spbattery_information","sppower_battery_health_info":{"sppower_battery_health":"Service Recommended"}}]}"#.utf8)
            let reading = batteryReading(fromPowerReport: data)
            #expect(reading.health == .serviceRecommended)
            #expect(reading.maximumCapacityPercent == nil)
        }

        @Test func readsMaximumCapacity() {
            let data = Data(#"{"SPPowerDataType":[{"_name":"spbattery_information","sppower_battery_health_info":{"sppower_battery_health":"Good","sppower_battery_health_maximum_capacity":"90%"}}]}"#.utf8)
            let reading = batteryReading(fromPowerReport: data)
            #expect(reading.health == .normal)
            #expect(reading.maximumCapacityPercent == 90)
        }

        @Test func detectsMissingBattery() {
            let data = Data(#"{"SPPowerDataType":[]}"#.utf8)
            let reading = batteryReading(fromPowerReport: data)
            #expect(reading.health == .noBattery)
            #expect(reading.maximumCapacityPercent == nil)
        }
    }

    @Suite("Storage")
    @MainActor
    struct Storage {
        @Test(arguments: [0, 40, 100])
        func calculatesUsedStorage(available: Int) {
            let sample = StorageSample(totalBytes: 100, availableBytes: available)
            #expect(sample.usedBytes == 100 - available)
            #expect(sample.usedFraction == Double(100 - available) / 100)
        }

        @Test func rejectsZeroCapacity() {
            let sample = StorageSample(totalBytes: 0, availableBytes: 0)
            #expect(sample.usedFraction == nil)
        }
    }

    @Suite("Network")
    @MainActor
    struct Network {
        @Test func calculatesRatesAcrossInterfaces() {
            let older = NetworkSample(uptime: 10, interfaces: [
                "en0": NetworkCounters(received: 100, sent: 20),
                "en1": NetworkCounters(received: 100, sent: 20)
            ])
            let newer = NetworkSample(uptime: 12, interfaces: [
                "en0": NetworkCounters(received: 280, sent: 60),
                "en1": NetworkCounters(received: 120, sent: 40),
                "en2": NetworkCounters(received: 5_000, sent: 5_000)
            ])

            let rates = networkRates(from: older, to: newer)
            #expect(rates?.download == 100)
            #expect(rates?.upload == 30)
        }

        @Test func handlesCounterWrap() {
            let older = NetworkSample(uptime: 10, interfaces: [
                "en0": NetworkCounters(received: UInt32.max - 4, sent: 0)
            ])
            let newer = NetworkSample(uptime: 11, interfaces: [
                "en0": NetworkCounters(received: 5, sent: 0)
            ])

            #expect(networkRates(from: older, to: newer)?.download == 10)
        }

        @Test func rejectsZeroElapsedTime() {
            let sample = NetworkSample(uptime: 10, interfaces: [:])
            #expect(networkRates(from: sample, to: sample) == nil)
        }
    }

    @Test @MainActor
    func collectsHistoryWithoutAPanel() async throws {
        let monitor = SystemMonitor()
        for _ in 0..<20 {
            if monitor.cpuHistory.count >= 2,
               monitor.ramHistory.count >= 2,
               monitor.networkHistory.count >= 2 {
                break
            }
            try await Task.sleep(for: .milliseconds(200))
        }

        #expect(monitor.cpuHistory.count >= 2)
        #expect(monitor.ramHistory.count >= 2)
        #expect(monitor.networkHistory.count >= 2)
    }
}
