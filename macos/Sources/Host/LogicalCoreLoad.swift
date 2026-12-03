import Darwin

struct LogicalCoreLoad {
    struct Ticks {
        let user, system, idle, nice: UInt32

        func fraction(since old: Self) -> Double? {
            guard user >= old.user, system >= old.system, nice >= old.nice, idle >= old.idle else {
                return nil
            }
            let busy = UInt64(user - old.user) + UInt64(system - old.system) + UInt64(nice - old.nice)
            let total = busy + UInt64(idle - old.idle)
            return total > 0 ? Double(busy) / Double(total) : nil
        }
    }

    let cores: [Ticks]

    func fractions(since last: Self?) -> [Double?] {
        guard let last, last.cores.count == cores.count else {
            return Array(repeating: nil, count: cores.count)
        }
        return zip(cores, last.cores).map { $0.fraction(since: $1) }
    }

    static func read() -> Self? {
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }
        var cpuCount: natural_t = 0
        var buffer: processor_info_array_t?
        var wordCount: mach_msg_type_number_t = 0
        guard host_processor_info(host, PROCESSOR_CPU_LOAD_INFO, &cpuCount, &buffer, &wordCount) == KERN_SUCCESS,
              let buffer else { return nil }
        defer {
            let bytes = Int(wordCount) * MemoryLayout<integer_t>.stride
            vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: buffer)), vm_size_t(bytes))
        }
        let states = Int(CPU_STATE_MAX)
        guard cpuCount > 0, Int(wordCount) == Int(cpuCount) * states else { return nil }
        let cores = (0..<Int(cpuCount)).map { index in
            let ticks = buffer.advanced(by: index * states)
            return Ticks(user: UInt32(bitPattern: ticks[Int(CPU_STATE_USER)]),
                         system: UInt32(bitPattern: ticks[Int(CPU_STATE_SYSTEM)]),
                         idle: UInt32(bitPattern: ticks[Int(CPU_STATE_IDLE)]),
                         nice: UInt32(bitPattern: ticks[Int(CPU_STATE_NICE)]))
        }
        return Self(cores: cores)
    }
}
