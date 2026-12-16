import Foundation

nonisolated enum BatteryHealth: Equatable {
    case normal
    case serviceRecommended
    case noBattery
    case unavailable

    var title: String {
        switch self {
        case .normal: "Normal"
        case .serviceRecommended: "Service Recommended"
        case .noBattery: "No battery"
        case .unavailable: "Unavailable"
        }
    }
}

nonisolated struct BatteryReading: Sendable {
    let health: BatteryHealth
    let maximumCapacityPercent: Int?

    static let unavailable = BatteryReading(health: .unavailable, maximumCapacityPercent: nil)
}

nonisolated func batteryHealth(from condition: String?) -> BatteryHealth {
    switch condition?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "good", "normal":
        return .normal
    case "service recommended", "service battery", "replace soon", "replace now", "fair", "poor":
        return .serviceRecommended
    default:
        return .unavailable
    }
}

nonisolated func batteryReading(fromPowerReport data: Data) -> BatteryReading {
    guard let report = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
          let power = report["SPPowerDataType"] as? [[String: Any]] else {
        return .unavailable
    }

    guard let battery = power.first(where: { $0["_name"] as? String == "spbattery_information" }) else {
        return BatteryReading(health: .noBattery, maximumCapacityPercent: nil)
    }

    let healthInfo = battery["sppower_battery_health_info"] as? [String: Any]
    let health = batteryHealth(from: healthInfo?["sppower_battery_health"] as? String)
    let capacity = healthInfo?["sppower_battery_health_maximum_capacity"] as? String
    let percent = capacity.flatMap { value -> Int? in
        guard value.hasSuffix("%"),
              let number = Int(value.dropLast()),
              (0...100).contains(number) else { return nil }
        return number
    }
    return BatteryReading(health: health, maximumCapacityPercent: percent)
}

nonisolated func readBatteryHealth() -> BatteryReading {
    let process = Process()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
    process.arguments = ["-timeout", "5", "SPPowerDataType", "-json"]
    process.environment = ["LANG": "C", "LC_ALL": "C"]
    process.standardOutput = output
    process.standardError = FileHandle.nullDevice

    do {
        try process.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { return .unavailable }
        return batteryReading(fromPowerReport: data)
    } catch {
        return .unavailable
    }
}
