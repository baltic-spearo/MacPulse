import Darwin

struct CPUSample {
    let busyTicks: UInt64
    let idleTicks: UInt64
}

func readCPUSample() -> CPUSample?{
    var loadInfo = host_cpu_load_info()
    var count = mach_msg_type_number_t(CPU_STATE_MAX)
    let host = mach_host_self()
    defer { mach_port_deallocate(mach_task_self_, host) }
    
    let result = withUnsafeMutablePointer(to: &loadInfo) { pointer in
        pointer.withMemoryRebound(to: integer_t.self, capacity: Int(CPU_STATE_MAX)) { buffer in
            host_statistics(host, host_flavor_t(HOST_CPU_LOAD_INFO), buffer, &count)
        }
    }
    
    guard result == KERN_SUCCESS else { return nil }
    let (user, system, idle, nice) = loadInfo.cpu_ticks
    return CPUSample(busyTicks: UInt64(user) + UInt64(system) + UInt64(nice), idleTicks: UInt64(idle))
}

func cpuUsage(from older: CPUSample, to newer: CPUSample) -> Double? {
    guard newer.busyTicks >= older.busyTicks,
          newer.idleTicks >= older.idleTicks else {
        return nil
    }

    let busy = Double(newer.busyTicks - older.busyTicks)
    let idle = Double(newer.idleTicks - older.idleTicks)
    let total = busy + idle

    guard total > 0 else { return nil }

    return (busy / total) * 100
}
