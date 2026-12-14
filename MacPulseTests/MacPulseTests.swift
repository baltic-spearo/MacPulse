import Testing
@testable import MacPulse

struct MacPulseTests {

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
