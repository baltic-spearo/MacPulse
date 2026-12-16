 import Foundation

struct StorageSample {
    let totalBytes: Int
    let availableBytes: Int

    var usedBytes: Int? {
        guard totalBytes > 0, (0...totalBytes).contains(availableBytes) else { return nil }
        return totalBytes - availableBytes
    }

    var usedFraction: Double? {
        guard let usedBytes else { return nil }
        return Double(usedBytes) / Double(totalBytes)
    }
}

func readStorageSample() -> StorageSample? {
    let startupDisk = URL(fileURLWithPath: "/", isDirectory: true)
    guard let values = try? startupDisk.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey]),
          let total = values.volumeTotalCapacity,
          let available = values.volumeAvailableCapacity else {
        return nil
    }
    let sample = StorageSample(totalBytes: total, availableBytes: available)
    return sample.usedBytes == nil ? nil : sample
}
