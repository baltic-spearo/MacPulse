import Darwin
import Foundation

struct NetworkCounters {
    let received: UInt32
    let sent: UInt32
}

struct NetworkSample {
    let uptime: TimeInterval
    let interfaces: [String: NetworkCounters]
}

struct NetworkRates {
    let download: Double
    let upload: Double
}

func readNetworkSample() -> NetworkSample? {
    var addresses: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&addresses) == 0, let addresses else { return nil }
    defer { freeifaddrs(addresses) }

    var interfaces: [String: NetworkCounters] = [:]
    var cursor: UnsafeMutablePointer<ifaddrs>? = addresses
    while let entry = cursor?.pointee {
        cursor = entry.ifa_next
        guard entry.ifa_addr?.pointee.sa_family == UInt8(AF_LINK),
              entry.ifa_flags & UInt32(IFF_UP) != 0,
              let data = entry.ifa_data else { continue }

        let name = String(cString: entry.ifa_name)
        // Count Wi-Fi and Ethernet interfaces without counting tunnel traffic twice.
        guard name.hasPrefix("en") else { continue }
        let counters = data.assumingMemoryBound(to: if_data.self).pointee
        interfaces[name] = NetworkCounters(received: counters.ifi_ibytes, sent: counters.ifi_obytes)
    }

    return NetworkSample(uptime: ProcessInfo.processInfo.systemUptime, interfaces: interfaces)
}

func networkRates(from older: NetworkSample, to newer: NetworkSample) -> NetworkRates? {
    let elapsed = newer.uptime - older.uptime
    guard elapsed > 0 else { return nil }

    var received: UInt64 = 0
    var sent: UInt64 = 0
    for (name, current) in newer.interfaces {
        guard let previous = older.interfaces[name] else { continue }
        // Darwin's interface counters wrap at the UInt32 boundary.
        received += UInt64(current.received &- previous.received)
        sent += UInt64(current.sent &- previous.sent)
    }

    return NetworkRates(download: Double(received) / elapsed, upload: Double(sent) / elapsed)
}
