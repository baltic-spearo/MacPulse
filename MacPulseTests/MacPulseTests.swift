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
}
