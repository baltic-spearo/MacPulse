import Darwin
import Foundation

struct RAMSample {
    let usedBytes: UInt64
    let totalBytes: UInt64
}

func readRAMSample() -> RAMSample? {
    var memoryInfo = vm_statistics64_data_t()
    
    let host = mach_host_self()
    defer { mach_port_deallocate(mach_task_self_, host) }
    
    let wordCount = MemoryLayout<vm_statistics64_data_t>.stride
    / MemoryLayout<integer_t>.stride
    var count = mach_msg_type_number_t(wordCount)
    
    let result = withUnsafeMutablePointer(to: &memoryInfo) { pointer in
        pointer.withMemoryRebound(to: integer_t.self, capacity: wordCount) { buffer in
            host_statistics64(host, host_flavor_t(HOST_VM_INFO64), buffer, &count)
        }
    }
    
    guard result == KERN_SUCCESS else { return nil }
    
    var pageSize: vm_size_t = 0
    guard host_page_size(host, &pageSize) == KERN_SUCCESS else { return nil }
    
    let internalPages = Int64(memoryInfo.internal_page_count)
    let purgeablePages = Int64(memoryInfo.purgeable_count)
    let usedPages = max(0, internalPages - purgeablePages)
    + Int64(memoryInfo.wire_count)
    + Int64(memoryInfo.compressor_page_count)
    
    let usedBytes = UInt64(usedPages) * UInt64(pageSize)
    return RAMSample(usedBytes: usedBytes,totalBytes: ProcessInfo.processInfo.physicalMemory)
}


func ramUsagePercent(for sample: RAMSample) -> Double? {
    guard sample.totalBytes > 0 else { return nil }
    
    return (Double(sample.usedBytes) / Double(sample.totalBytes)) * 100
}
